-- BuildEngine Update_14: urgent StackBuilder phase events and manual reports.
-- Requires audited Update_13 and the prior notification migrations.
-- Ordinary events still use aggregationMinutes; StackBuilder transitions
-- trigger a digest of ALL pending events for the same recipient.
BEGIN;
SET LOCAL ROLE buildengine_user;

ALTER TABLE buildengine.notification_event
   DROP CONSTRAINT IF EXISTS notification_event_event_kind_check;
ALTER TABLE buildengine.notification_event
   ADD CONSTRAINT notification_event_event_kind_check CHECK(event_kind IN
      ('cve-new','cve-reclassified','cve-resolved','library-version',
       'dependency-change','stack-release','stack-definition',
       'stack-published','stack-failed','manual-report'));


CREATE OR REPLACE FUNCTION buildengine.prepare_notification_digests(
   i_aggregation_minutes integer DEFAULT 60)
RETURNS bigint
LANGUAGE plpgsql SECURITY INVOKER
SET search_path=pg_catalog,buildengine
AS $prepare$
DECLARE
   the_recipient record;
   arr_events bigint[];
   the_snapshot jsonb;
   i_digest bigint;
   the_oldest timestamptz;
   i_prepared bigint:=0;
BEGIN
   IF i_aggregation_minutes NOT BETWEEN 5 AND 1440 THEN
      RAISE EXCEPTION 'aggregation minutes must be 5..1440';
   END IF;
   FOR the_recipient IN
      SELECT r.recipient_id,r.email_address
      FROM buildengine.notification_recipient AS r WHERE r.enabled
      ORDER BY r.recipient_id
   LOOP
      PERFORM pg_advisory_xact_lock(
         hashtextextended('buildengine-digest:'||the_recipient.recipient_id::text,0));
      -- The recipient/event uniqueness constraint prevents duplicate mail.
      -- A previous digest must not suppress a new StackBuilder publication.
      SELECT array_agg(re.event_id ORDER BY re.event_id),
             min(re.first_relevant_at)
         INTO arr_events,the_oldest
         FROM buildengine.notification_recipient_event AS re
         WHERE re.recipient_id=the_recipient.recipient_id
           AND re.digest_id IS NULL;
      IF arr_events IS NULL THEN CONTINUE; END IF;
      -- Never collapse a pending Stack Definition Changed event and a later
      -- Stack Archive Published/Failed event into the same email. When both
      -- phases are queued before dispatch, send the definitions first and
      -- leave completed archive events pending for the next digest.
      IF EXISTS(SELECT 1 FROM buildengine.notification_event AS e
            WHERE e.event_id=ANY(arr_events)
              AND e.event_kind='stack-definition')
         AND EXISTS(SELECT 1 FROM buildengine.notification_event AS e
            WHERE e.event_id=ANY(arr_events)
              AND e.event_kind IN ('stack-published','stack-failed'))
      THEN
         SELECT array_agg(e.event_id ORDER BY e.event_id)
            INTO arr_events
            FROM buildengine.notification_event AS e
            WHERE e.event_id=ANY(arr_events)
              AND e.event_kind NOT IN ('stack-published','stack-failed');
      END IF;
      -- A phase transition or explicit report request flushes ALL pending
      -- events for this recipient in a single digest, without a daily cap.
      IF the_oldest>clock_timestamp()-make_interval(mins=>i_aggregation_minutes)
         AND NOT EXISTS (
            SELECT 1 FROM buildengine.notification_event AS e
            WHERE e.event_id=ANY(arr_events)
              AND e.event_kind IN ('stack-definition','stack-published',
                 'stack-failed','manual-report'))
      THEN CONTINUE;
      END IF;
      SELECT jsonb_agg(jsonb_build_object(
         'kind',e.event_kind,'subject',e.subject_key,
         'severity',e.severity,'state',e.payload,
         'scopes',COALESCE((SELECT jsonb_agg(
            jsonb_build_object('kind',s.scope_kind,'key',s.scope_key)
            ORDER BY s.scope_kind,s.scope_key)
            FROM buildengine.notification_event_scope AS s
            WHERE s.event_id=e.event_id
              AND EXISTS(SELECT 1 FROM buildengine.notification_subscription AS sub
                WHERE sub.recipient_id=the_recipient.recipient_id
                  AND sub.scope_kind=s.scope_kind
                  AND sub.scope_key=s.scope_key AND sub.enabled
                  AND sub.created_at<=e.detected_at)),'[]'::jsonb)
         ) ORDER BY e.event_id)
      INTO the_snapshot
      FROM buildengine.notification_event AS e
      WHERE e.event_id=ANY(arr_events);
      INSERT INTO buildengine.notification_digest(
         recipient_id,digest_key,period_start,period_end,snapshot)
      VALUES(the_recipient.recipient_id,
         encode(sha256(convert_to(
            the_recipient.recipient_id::text||':'||
            array_to_string(arr_events,','),'UTF8')),'hex'),
         the_oldest,clock_timestamp(),
         jsonb_build_object('events',the_snapshot))
      ON CONFLICT(digest_key) DO NOTHING
      RETURNING digest_id INTO i_digest;
      IF i_digest IS NOT NULL THEN
         UPDATE buildengine.notification_recipient_event AS re
            SET digest_id=i_digest
            WHERE re.recipient_id=the_recipient.recipient_id
              AND re.event_id=ANY(arr_events) AND re.digest_id IS NULL;
         i_prepared:=i_prepared+1;
      END IF;
   END LOOP;
   RETURN i_prepared;
END;
$prepare$;

-- Called only after a StackBuilder XML commit, published archive, failed
-- archive or an authenticated manual Send Report action.
CREATE OR REPLACE FUNCTION buildengine.enqueue_stack_notification(
   str_selection text,str_kind text,str_identity text,js_payload jsonb)
RETURNS bigint
LANGUAGE plpgsql SECURITY INVOKER
SET search_path=pg_catalog,buildengine
AS $enqueue$
DECLARE
   i_event bigint;
   str_hash char(64);
BEGIN
   IF length(str_selection) NOT BETWEEN 5 AND 512
      OR right(str_selection,4)<>'.xml'
      OR str_selection ~ '[^a-zA-Z0-9._-]'
      OR str_kind NOT IN ('stack-definition','stack-published',
         'stack-failed','manual-report')
      OR length(str_identity) NOT BETWEEN 8 AND 256
      OR jsonb_typeof(js_payload)<>'object'
   THEN
      RAISE EXCEPTION 'Invalid StackBuilder notification request';
   END IF;
   str_hash:=encode(sha256(convert_to(
      str_kind||':'||str_identity,'UTF8')),'hex');
   INSERT INTO buildengine.notification_event(
      event_kind,subject_key,state_sha256,severity,payload)
   VALUES(str_kind,'stack:'||str_selection,str_hash,
      CASE WHEN str_kind='stack-failed' THEN 'high' ELSE 'info' END,
      js_payload)
   ON CONFLICT(event_kind,subject_key,state_sha256) DO UPDATE
      SET detected_at=buildengine.notification_event.detected_at
   RETURNING event_id INTO i_event;
   INSERT INTO buildengine.notification_event_scope(event_id,scope_kind,scope_key)
   VALUES(i_event,'stackbuilder',str_selection)
   ON CONFLICT DO NOTHING;
   RETURN i_event;
END;
$enqueue$;

REVOKE ALL ON FUNCTION
   buildengine.enqueue_stack_notification(text,text,text,jsonb) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION
   buildengine.enqueue_stack_notification(text,text,text,jsonb)
   TO buildengine_user;

INSERT INTO buildengine.schema_migration(migration_no,migration_name,evidence)
VALUES(14,'Update_14.sql','Recorded atomically after urgent digest and event DDL')
ON CONFLICT(migration_no) DO NOTHING;

COMMIT;
