-- BuildEngine Update_9: source-level monitoring and no-history recipient enrollment.
-- Apply after Update_8.sql to an existing BuildEngine database as buildengine_user.
-- All existing CVEs/StackBuilder selections are SILENT on their first complete
-- observation. Do not initialize recipients by replaying the event table.
BEGIN;
SET LOCAL ROLE buildengine_user;

CREATE TABLE IF NOT EXISTS buildengine.notification_monitor_scope (
   scope_kind text NOT NULL CHECK (scope_kind IN ('catalog-active','stackbuilder')),
   scope_key text NOT NULL CHECK (length(scope_key) BETWEEN 1 AND 512),
   initialized_at timestamptz NOT NULL DEFAULT clock_timestamp(),
   last_checked_at timestamptz NOT NULL DEFAULT clock_timestamp(),
   PRIMARY KEY(scope_kind,scope_key),
   CHECK (scope_kind <> 'catalog-active' OR scope_key='all')
);

CREATE TABLE IF NOT EXISTS buildengine.notification_monitor_observation (
   scope_kind text NOT NULL,
   scope_key text NOT NULL,
   subject_key text NOT NULL CHECK (length(subject_key) BETWEEN 1 AND 1024),
   state_sha256 char(64) NOT NULL CHECK (state_sha256 ~ '^[0-9a-f]{64}$'),
   semantic_state jsonb NOT NULL CHECK (jsonb_typeof(semantic_state)='object'),
   first_seen_at timestamptz NOT NULL DEFAULT clock_timestamp(),
   last_seen_at timestamptz NOT NULL DEFAULT clock_timestamp(),
   last_changed_at timestamptz NOT NULL DEFAULT clock_timestamp(),
   PRIMARY KEY(scope_kind,scope_key,subject_key),
   FOREIGN KEY(scope_kind,scope_key)
      REFERENCES buildengine.notification_monitor_scope(scope_kind,scope_key)
);

ALTER TABLE buildengine.notification_subscription
   ADD COLUMN IF NOT EXISTS created_at timestamptz NOT NULL DEFAULT clock_timestamp();

CREATE INDEX IF NOT EXISTS ix_notification_subscription_created
   ON buildengine.notification_subscription(recipient_id,created_at)
   WHERE enabled;

-- One atomic observation batch is essential: a partial/unavailable security
-- scan must never be treated as a collection of resolved CVEs.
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
      SELECT state_sha256 INTO str_previous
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
      VALUES(str_event_kind,str_subject,str_hash,str_severity,the_item->'state')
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

-- Recipients never cause source event replay. Enrollment time is a hard lower
-- bound, even for the global owner, and one recipient/event is unique.
CREATE OR REPLACE FUNCTION buildengine.collect_notification_recipients()
RETURNS bigint
LANGUAGE sql SECURITY INVOKER
SET search_path=pg_catalog,buildengine
AS $collect$
   WITH inserted AS (
      INSERT INTO buildengine.notification_recipient_event(recipient_id,event_id)
      SELECT DISTINCT s.recipient_id,e.event_id
      FROM buildengine.notification_event AS e
      JOIN buildengine.notification_event_scope AS x ON x.event_id=e.event_id
      JOIN buildengine.notification_subscription AS s
         ON s.scope_kind=x.scope_kind AND s.scope_key=x.scope_key
      JOIN buildengine.notification_recipient AS r
         ON r.recipient_id=s.recipient_id
      WHERE s.enabled AND r.enabled
         AND e.detected_at>=s.created_at
      ON CONFLICT(recipient_id,event_id) DO NOTHING
      RETURNING 1
   ) SELECT count(*)::bigint FROM inserted;
$collect$;

REVOKE ALL ON buildengine.notification_monitor_scope,
   buildengine.notification_monitor_observation FROM PUBLIC;
GRANT SELECT ON buildengine.notification_monitor_scope,
   buildengine.notification_monitor_observation TO buildengine_reader;
REVOKE ALL ON FUNCTION buildengine.observe_notification_scope(text,text,jsonb),
   buildengine.collect_notification_recipients() FROM PUBLIC;
GRANT EXECUTE ON FUNCTION buildengine.observe_notification_scope(text,text,jsonb),
   buildengine.collect_notification_recipients() TO buildengine_user;

COMMIT;
