-- BuildEngine Update_12: allow new consolidated notifications for
-- additional archive changes without the old 24-hour recipient suppression.
-- Apply after Update_11.sql. Pending changes remain aggregated by the
-- configured digest interval; each event is sent at most once per recipient.
BEGIN;
SET LOCAL ROLE buildengine_user;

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
      IF arr_events IS NULL OR
         the_oldest>clock_timestamp()-make_interval(mins=>i_aggregation_minutes)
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

COMMIT;
