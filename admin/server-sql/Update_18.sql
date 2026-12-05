-- BuildEngine Update_18: per-StackBuilder aggregate of newly published
-- alternative library versions. Requires the corrected Update_17 comparator.
-- No observation, recipient, digest, or delivery history is reset.
BEGIN;
SET LOCAL ROLE buildengine_user;

DO $check$
BEGIN
   IF NOT EXISTS(SELECT 1 FROM buildengine.schema_migration
      WHERE migration_no=17) THEN
      RAISE EXCEPTION 'Update_18 requires recorded Update_17';
   END IF;
   IF to_regprocedure('buildengine.stack_coordinates_changed(jsonb,jsonb)')
      IS NULL THEN
      RAISE EXCEPTION 'Update_18 requires StackBuilder coordinate comparator';
   END IF;
   IF position('criticalTransition' IN COALESCE(pg_get_functiondef(
      to_regprocedure('buildengine.observe_notification_scope(text,text,jsonb)')),''))=0 THEN
      RAISE EXCEPTION 'Update_18 requires Update_16 critical transition logic';
   END IF;
END;
$check$;

-- Preserve all recorded event history. Previous deployments may contain
-- additional historical event kinds that do not fit the updated vocabulary.
-- Installing a validated CHECK directly raises 23514 for those existing rows.
-- A NOT VALID constraint protects all future writes without rewriting history.
-- If no historical violations exist, validate it immediately.
ALTER TABLE buildengine.notification_event
   DROP CONSTRAINT IF EXISTS notification_event_event_kind_check;
ALTER TABLE buildengine.notification_event
   ADD CONSTRAINT notification_event_event_kind_check
   CHECK (event_kind IN (
      'cve-new','cve-reclassified','cve-resolved','library-version',
      'dependency-change','stack-release','stack-versions-available'))
   NOT VALID;

DO $check$
DECLARE
   iUnexpected bigint;
   strKinds text;
BEGIN
   SELECT count(*),string_agg(DISTINCT event_kind,', ' ORDER BY event_kind)
      INTO iUnexpected,strKinds
   FROM buildengine.notification_event
   WHERE event_kind NOT IN (
      'cve-new','cve-reclassified','cve-resolved','library-version',
      'dependency-change','stack-release','stack-versions-available');
   IF iUnexpected=0 THEN
      ALTER TABLE buildengine.notification_event
         VALIDATE CONSTRAINT notification_event_event_kind_check;
   ELSE
      RAISE WARNING 'Update_18: % historical notification events have '
         'unrecognized kinds (%). Preserved unchanged; new writes validated. '
         'Inspect SELECT event_kind,count(*) FROM buildengine.notification_event '
         'GROUP BY event_kind ORDER BY event_kind',
         iUnexpected,strKinds;
   END IF;
END;
$check$;

CREATE OR REPLACE FUNCTION buildengine.observe_notification_scope(
   str_kind text,str_key text,js_items jsonb)
RETURNS bigint
LANGUAGE plpgsql SECURITY INVOKER
SET search_path=pg_catalog,buildengine
AS $observe$
DECLARE
   b_baseline boolean;
   the_item jsonb;
   str_subject text;
   str_hash char(64);
   str_severity text;
   str_event_kind text;
   str_previous char(64);
   js_previous jsonb;
   js_new_published jsonb:='[]'::jsonb;
   b_coordinates boolean:=false;
   str_event_hash char(64);
   i_event bigint;
   i_changes bigint:=0;
BEGIN
   IF str_kind NOT IN ('catalog-active','stackbuilder')
      OR (str_kind='catalog-active' AND str_key<>'all')
      OR length(str_key) NOT BETWEEN 1 AND 512
      OR jsonb_typeof(js_items)<>'array'
      OR jsonb_array_length(js_items)>20000 THEN
      RAISE EXCEPTION 'Invalid notification monitoring batch';
   END IF;

   -- Advisory lock serializes independent server processes monitoring
   -- the same database/scope (including simultaneous service instances).
   PERFORM pg_advisory_xact_lock(
      hashtextextended('buildengine-monitor:'||str_kind||':'||str_key,0));
   SELECT NOT EXISTS(
      SELECT 1 FROM buildengine.notification_monitor_scope
       WHERE scope_kind=str_kind AND scope_key=str_key)
      INTO b_baseline;
   INSERT INTO buildengine.notification_monitor_scope(scope_kind,scope_key)
      VALUES(str_kind,str_key)
      ON CONFLICT(scope_kind,scope_key) DO NOTHING;

   FOR the_item IN SELECT value FROM jsonb_array_elements(js_items) LOOP
      str_subject:=the_item->>'subject';
      str_severity:=COALESCE(the_item->>'severity','info');
      IF length(str_subject) NOT BETWEEN 1 AND 1024
         OR str_severity NOT IN ('info','low','medium','high','critical')
         OR jsonb_typeof(the_item->'state')<>'object' THEN
         RAISE EXCEPTION 'Invalid notification observation';
      END IF;
      str_hash:=encode(sha256(convert_to((the_item->'state')::text,'UTF8')),'hex');
      b_coordinates:=false;
      js_new_published:='[]'::jsonb;
      SELECT state_sha256,semantic_state INTO str_previous,js_previous
      FROM buildengine.notification_monitor_observation
      WHERE scope_kind=str_kind AND scope_key=str_key AND subject_key=str_subject;

      INSERT INTO buildengine.notification_monitor_observation
         (scope_kind,scope_key,subject_key,state_sha256,semantic_state)
      VALUES(str_kind,str_key,str_subject,str_hash,the_item->'state')
      ON CONFLICT(scope_kind,scope_key,subject_key) DO UPDATE SET
         last_seen_at=clock_timestamp(),
         last_changed_at=CASE WHEN
            buildengine.notification_monitor_observation.state_sha256
            IS DISTINCT FROM EXCLUDED.state_sha256
            THEN clock_timestamp()
            ELSE buildengine.notification_monitor_observation.last_changed_at END,
         state_sha256=EXCLUDED.state_sha256,
         semantic_state=EXCLUDED.semantic_state;

      -- The first complete observation is silent. New CVEs are announced,
      -- while an existing CVE emits an event only when its criticality changes.
      IF b_baseline OR str_previous IS NOT DISTINCT FROM str_hash THEN
         CONTINUE;
      END IF;
      IF str_subject NOT LIKE 'stack:%' AND str_previous IS NOT NULL AND
         (COALESCE(js_previous->>'severity','info')='critical') =
         (str_severity='critical') THEN
         CONTINUE;
      END IF;
      -- A BuildEngine publication may make new versions available without
      -- changing the saved StackBuilder selection or its resolved closure.
      -- One StackBuilder batch produces at most ONE aggregated event. Older
      -- snapshots without publishedVersions initialize silently (no retroactive
      -- replay when Update_18 is first installed).
      IF str_subject LIKE 'stack:%' THEN
         IF js_previous IS NULL THEN
            b_coordinates:=true; -- preserve an existing new-stack event
         ELSE
            b_coordinates:=buildengine.stack_coordinates_changed(
               js_previous,the_item->'state');
            IF js_previous ? 'publishedVersions' THEN
               SELECT COALESCE(jsonb_agg(jsonb_build_object(
                     'library',cur.value->>'library',
                     'version',cur.value->>'version')
                     ORDER BY cur.value->>'library',cur.value->>'version'),
                  '[]'::jsonb)
                 INTO js_new_published
               FROM jsonb_array_elements(COALESCE(
                  the_item->'state'->'publishedVersions','[]'::jsonb))
                  AS cur(value)
               WHERE NOT EXISTS(
                  SELECT 1 FROM jsonb_array_elements(COALESCE(
                     js_previous->'publishedVersions','[]'::jsonb))
                     AS old(value)
                  WHERE old.value->>'library'=cur.value->>'library'
                     AND old.value->>'version'=cur.value->>'version')
                  -- A newly edited StackBuilder project is not itself a
                  -- BuildEngine publication. The library must have been
                  -- referenced by the previous project observation, and
                  -- the candidate must not have been previously selected.
                  AND EXISTS(
                     SELECT 1 FROM jsonb_array_elements(COALESCE(
                        js_previous->'monitoredVersions',
                        js_previous->'closure','[]'::jsonb)) AS old(value)
                     WHERE old.value->>'library'=cur.value->>'library')
                  AND NOT EXISTS(
                     SELECT 1 FROM jsonb_array_elements(COALESCE(
                        js_previous->'monitoredVersions',
                        js_previous->'closure','[]'::jsonb)) AS old(value)
                     WHERE old.value->>'library'=cur.value->>'library'
                        AND old.value->>'version'=cur.value->>'version');
            END IF;
            IF NOT b_coordinates AND js_new_published='[]'::jsonb THEN
               CONTINUE; -- no actual version or dependency change
            END IF;
         END IF;
      END IF;
      str_event_kind:=CASE
         WHEN str_subject LIKE 'stack:%' AND b_coordinates
            THEN 'dependency-change'
         WHEN str_subject LIKE 'stack:%' THEN 'stack-versions-available'
         WHEN str_previous IS NULL THEN 'cve-new'
         ELSE 'cve-reclassified' END;
      -- Hash a version-availability event by the stable version delta, not
      -- the full snapshot with archive/status/check timestamps.
      str_event_hash:=CASE WHEN str_event_kind='stack-versions-available'
         THEN encode(sha256(convert_to(jsonb_build_object(
            'stack',str_subject,'newPublishedVersions',js_new_published
            )::text,'UTF8')),'hex')
         ELSE str_hash END;
      INSERT INTO buildengine.notification_event(
         event_kind,subject_key,state_sha256,severity,payload)
      VALUES(str_event_kind,str_subject,str_event_hash,str_severity,
         CASE WHEN str_subject LIKE 'stack:%' AND js_previous IS NOT NULL
            THEN (the_item->'state') || jsonb_build_object(
               'previousSelectedVersions',
                  COALESCE(js_previous->'selectedVersions','[]'::jsonb),
               'previousClosure',
                  COALESCE(js_previous->'closure','[]'::jsonb),
               'previousAvailableVersions',
                  COALESCE(js_previous->'availableVersions','[]'::jsonb),
               'previousPublishedVersions',
                  COALESCE(js_previous->'publishedVersions','[]'::jsonb),
               'newPublishedVersions',js_new_published)
            WHEN str_subject NOT LIKE 'stack:%' AND
                 js_previous IS NOT NULL THEN
               (the_item->'state') || jsonb_build_object(
                  'previousSeverity',COALESCE(js_previous->>'severity','info'),
                  'previousState',js_previous,
                  'criticalTransition',CASE
                     WHEN str_severity='critical' THEN 'entered-critical'
                     ELSE 'left-critical' END)
            ELSE the_item->'state' END)
      ON CONFLICT(event_kind,subject_key,state_sha256) DO UPDATE
         SET detected_at=buildengine.notification_event.detected_at
      RETURNING event_id INTO i_event;
      INSERT INTO buildengine.notification_event_scope(event_id,scope_kind,scope_key)
         VALUES(i_event,str_kind,str_key)
         ON CONFLICT DO NOTHING;
      i_changes:=i_changes+1;
   END LOOP;
   UPDATE buildengine.notification_monitor_scope
      SET last_checked_at=clock_timestamp()
      WHERE scope_kind=str_kind AND scope_key=str_key;
   RETURN i_changes;
END;
$observe$;

REVOKE ALL ON FUNCTION
   buildengine.observe_notification_scope(text,text,jsonb) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION
   buildengine.observe_notification_scope(text,text,jsonb) TO buildengine_user;

INSERT INTO buildengine.schema_migration(migration_no,migration_name,evidence)
VALUES(18,'Update_18.sql',
   'Aggregate newly published BuildEngine versions by StackBuilder project')
ON CONFLICT(migration_no) DO NOTHING;

CREATE OR REPLACE VIEW buildengine.v_schema_migration_status AS
WITH detected AS (
   SELECT
      to_regprocedure('buildengine.observe_notification_scope(text,text,jsonb)') IS NOT NULL AS u9,
      to_regprocedure('buildengine.sync_notification_subscriptions(text,text,jsonb)') IS NOT NULL
         AND to_regprocedure('buildengine.claim_notification_digest()') IS NOT NULL AS u10,
      position('previousClosure' IN COALESCE(pg_get_functiondef(
         to_regprocedure('buildengine.observe_notification_scope(text,text,jsonb)')),''))>0 AS u11
)
SELECT s.migration_no,
   'Update_'||s.migration_no||'.sql' AS migration_name,
   CASE WHEN m.migration_no IS NOT NULL THEN 'RECORDED'
        WHEN s.migration_no=9 AND d.u9 THEN 'DETECTED_NOT_RECORDED'
        WHEN s.migration_no=10 AND d.u10 THEN 'DETECTED_NOT_RECORDED'
        WHEN s.migration_no=11 AND d.u11 THEN 'DETECTED_NOT_RECORDED'
        WHEN s.migration_no=12 AND
           d.u10 AND position('24 hours' IN lower(COALESCE(pg_get_functiondef(
             to_regprocedure('buildengine.prepare_notification_digests(integer)')),'')))=0
           THEN 'POSSIBLY_APPLIED_UNVERIFIED'
        ELSE 'UNKNOWN' END AS status,
   m.applied_at,m.applied_by,m.evidence
FROM generate_series(1,18) AS s(migration_no)
CROSS JOIN detected AS d
LEFT JOIN buildengine.schema_migration AS m ON m.migration_no=s.migration_no
ORDER BY s.migration_no;
COMMIT;
