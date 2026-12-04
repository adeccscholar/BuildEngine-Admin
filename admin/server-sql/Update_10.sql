-- BuildEngine Update_10: secure subscription synchronization and digest dispatch.
-- Requires Update_9.sql; uses PostgreSQL transactions for every transition.
-- NO mail is sent by SQL functions; actual sending remains in Common.
BEGIN;
SET LOCAL ROLE buildengine_user;

-- Sync a complete recipient set for one source scope. Removed or disabled
-- contacts stop receiving future digests. Reactivation starts at CURRENT time;
-- new contacts never inherit old events from an existing scope.
CREATE OR REPLACE FUNCTION buildengine.sync_notification_subscriptions(
   str_kind text,str_key text,js_emails jsonb)
RETURNS bigint
LANGUAGE plpgsql SECURITY INVOKER
SET search_path=pg_catalog,buildengine
AS $sync$
DECLARE
   str_address text;
   i_recipient bigint;
   i_count bigint:=0;
BEGIN
   IF str_kind NOT IN ('catalog-active','stackbuilder')
      OR (str_kind='catalog-active' AND str_key<>'all')
      OR length(str_key) NOT BETWEEN 1 AND 512
      OR jsonb_typeof(js_emails)<>'array'
      OR jsonb_array_length(js_emails)>200 THEN
      RAISE EXCEPTION 'Invalid notification subscription scope';
   END IF;
   PERFORM pg_advisory_xact_lock(
      hashtextextended('buildengine-subscription:'||str_kind||':'||str_key,0));
   FOR str_address IN SELECT DISTINCT lower(btrim(value))
      FROM jsonb_array_elements_text(js_emails) LOOP
      IF length(str_address) NOT BETWEEN 3 AND 254
         OR str_address !~ '^[^[:space:]@]+@[^[:space:]@]+$' THEN
         RAISE EXCEPTION 'Invalid notification recipient address';
      END IF;
      INSERT INTO buildengine.notification_recipient(email_address)
      VALUES(str_address) ON CONFLICT DO NOTHING;
      SELECT recipient_id INTO i_recipient
         FROM buildengine.notification_recipient
         WHERE lower(email_address)=str_address;
      INSERT INTO buildengine.notification_subscription(
         recipient_id,scope_kind,scope_key)
      VALUES(i_recipient,str_kind,str_key)
      ON CONFLICT(recipient_id,scope_kind,scope_key) DO UPDATE
         SET enabled=true,
             created_at=CASE WHEN NOT buildengine.notification_subscription.enabled
                THEN clock_timestamp()
                ELSE buildengine.notification_subscription.created_at END;
      i_count:=i_count+1;
   END LOOP;
   UPDATE buildengine.notification_subscription AS s
      SET enabled=false
      WHERE s.scope_kind=str_kind AND s.scope_key=str_key AND s.enabled
        AND NOT EXISTS (
           SELECT 1 FROM buildengine.notification_recipient AS r
           WHERE r.recipient_id=s.recipient_id
              AND lower(r.email_address) IN (
                 SELECT lower(btrim(value))
                 FROM jsonb_array_elements_text(js_emails)));
   RETURN i_count;
END;
$sync$;

-- Prepare at most one aggregated report per recipient per 24 hours.
-- Only event IDs already mapped after subscription activation are included.
-- Digest assembly, pending selection and recipient-event claims are atomic.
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
      IF EXISTS(SELECT 1 FROM buildengine.notification_digest AS d
         WHERE d.recipient_id=the_recipient.recipient_id
         AND d.created_at>clock_timestamp()-interval '24 hours'
         AND d.state IN ('prepared','sending','accepted','failed','uncertain')) THEN
         CONTINUE;
      END IF;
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

-- Crash recovery: if the previous SMTP transaction stopped without final
-- confirmation, it is UNKNOWN whether the relay accepted it.
-- Do not automatically retry those digests.
CREATE OR REPLACE FUNCTION buildengine.reconcile_notification_transfers()
RETURNS bigint
LANGUAGE plpgsql SECURITY INVOKER
SET search_path=pg_catalog,buildengine
AS $recover$
DECLARE
   i_changed bigint;
BEGIN
   WITH marked AS (
      UPDATE buildengine.notification_digest
      SET state='uncertain',updated_at=clock_timestamp()
      WHERE state='sending' AND
         sending_at<clock_timestamp()-interval '3 minutes'
      RETURNING digest_id
   ), attempts AS (
      UPDATE buildengine.notification_delivery_attempt AS a
      SET state='uncertain',finished_at=clock_timestamp(),
         diagnostic_code='unknown-after-restart'
      WHERE a.state='sending' AND a.digest_id IN
         (SELECT digest_id FROM marked)
      RETURNING 1
   ) SELECT count(*)::bigint INTO i_changed FROM marked;
   RETURN i_changed;
END;
$recover$;

-- Atomic assignment of one digest to exactly one SMTP worker.
CREATE OR REPLACE FUNCTION buildengine.claim_notification_digest()
RETURNS TABLE(digest_id bigint,email_address text,snapshot_text text)
LANGUAGE plpgsql SECURITY INVOKER
SET search_path=pg_catalog,buildengine
AS $claim$
DECLARE
   i_claim bigint;
BEGIN
   SELECT d.digest_id INTO i_claim
   FROM buildengine.notification_digest AS d
   WHERE d.state='prepared'
   ORDER BY d.created_at,d.digest_id
   LIMIT 1 FOR UPDATE OF d SKIP LOCKED;
   IF i_claim IS NULL THEN RETURN; END IF;
   UPDATE buildengine.notification_digest AS d
      SET state='sending',sending_at=clock_timestamp(),
          updated_at=clock_timestamp()
      WHERE d.digest_id=i_claim;
   INSERT INTO buildengine.notification_delivery_attempt(
      digest_id,attempt_no,state)
   VALUES(i_claim,1,'sending');
   RETURN QUERY SELECT d.digest_id,r.email_address,d.snapshot::text
      FROM buildengine.notification_digest AS d
      JOIN buildengine.notification_recipient AS r
      ON r.recipient_id=d.recipient_id
      WHERE d.digest_id=i_claim;
END;
$claim$;

CREATE OR REPLACE FUNCTION buildengine.finish_notification_digest(
   i_digest bigint,str_result text,str_diagnostic text DEFAULT NULL)
RETURNS boolean
LANGUAGE plpgsql SECURITY INVOKER
SET search_path=pg_catalog,buildengine
AS $finish$
DECLARE
   b_updated boolean;
BEGIN
   IF str_result NOT IN ('accepted','failed','uncertain') THEN
      RAISE EXCEPTION 'Invalid SMTP completion state';
   END IF;
   UPDATE buildengine.notification_digest
      SET state=str_result,accepted_at=CASE WHEN str_result='accepted'
         THEN clock_timestamp() ELSE NULL END,
         updated_at=clock_timestamp()
      WHERE digest_id=i_digest AND state='sending';
   b_updated:=FOUND;
   IF NOT b_updated THEN RETURN false; END IF;
   UPDATE buildengine.notification_delivery_attempt
      SET state=str_result,finished_at=clock_timestamp(),
          diagnostic_code=left(str_diagnostic,120)
      WHERE digest_id=i_digest AND state='sending';
   RETURN true;
END;
$finish$;

REVOKE ALL ON FUNCTION
   buildengine.sync_notification_subscriptions(text,text,jsonb),
   buildengine.prepare_notification_digests(integer),
   buildengine.reconcile_notification_transfers(),
   buildengine.claim_notification_digest(),
   buildengine.finish_notification_digest(bigint,text,text) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION
   buildengine.sync_notification_subscriptions(text,text,jsonb),
   buildengine.prepare_notification_digests(integer),
   buildengine.reconcile_notification_transfers(),
   buildengine.claim_notification_digest(),
   buildengine.finish_notification_digest(bigint,text,text)
   TO buildengine_user;

COMMIT;
