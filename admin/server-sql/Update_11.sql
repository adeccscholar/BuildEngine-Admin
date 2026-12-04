-- Update_11: Include previous StackBuilder coordinates in change events.
-- Apply once after Update_10.sql on existing BuildEngine databases.
-- The semantic state hash still uses the CURRENT observation only.
BEGIN;
SET LOCAL ROLE buildengine_user;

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

      -- Never announce the first catalog/stack scan. In a subsequent scan
      -- only NEW CRITICAL findings or semantic changes of existing CRITICAL
      -- findings are emailed; noncritical changes stay monitored silently.
      IF b_baseline OR str_previous IS NOT DISTINCT FROM str_hash OR
         (str_subject NOT LIKE 'stack:%' AND str_severity<>'critical') THEN
         CONTINUE;
      END IF;
      str_event_kind:=CASE
         WHEN str_subject LIKE 'stack:%' THEN 'dependency-change'
         WHEN str_previous IS NULL THEN 'cve-new'
         ELSE 'cve-reclassified' END;
      INSERT INTO buildengine.notification_event(
         event_kind,subject_key,state_sha256,severity,payload)
      VALUES(str_event_kind,str_subject,str_hash,str_severity,
         CASE WHEN str_subject LIKE 'stack:%' AND js_previous IS NOT NULL
            THEN (the_item->'state') || jsonb_build_object(
               'previousSelectedVersions',
                  COALESCE(js_previous->'selectedVersions','[]'::jsonb),
               'previousClosure',
                  COALESCE(js_previous->'closure','[]'::jsonb),
               'previousAvailableVersions',
                  COALESCE(js_previous->'availableVersions','[]'::jsonb))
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

COMMIT;
