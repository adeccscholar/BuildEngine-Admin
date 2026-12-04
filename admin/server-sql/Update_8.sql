-- Update_8.sql: persistent aggregated notification state.
-- Apply to existing BuildEngine database AFTER Update_7.sql.
-- Run as database administrator authorized to SET ROLE buildengine_user,
-- or as buildengine_user. Do not replay baseline on an existing database.
-- This migration only creates empty tables and indexes: it sends NO email.
BEGIN;
SET LOCAL ROLE buildengine_user;

-- Canonical events are independent of scans, mail jobs and restarts.
-- Hash only semantic changes (not scan timestamps).
CREATE TABLE buildengine.notification_event (
   event_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
   event_kind text NOT NULL CHECK (event_kind IN
      ('cve-new','cve-reclassified','cve-resolved','library-version',
       'dependency-change','stack-release')),
   subject_key text NOT NULL CHECK (length(subject_key) BETWEEN 1 AND 1024),
   state_sha256 char(64) NOT NULL CHECK (state_sha256 ~ '^[0-9a-f]{64}$'),
   severity text NOT NULL DEFAULT 'info'
      CHECK (severity IN ('info','low','medium','high','critical')),
   detected_at timestamptz NOT NULL DEFAULT clock_timestamp(),
   payload jsonb NOT NULL DEFAULT '{}'::jsonb
      CHECK (jsonb_typeof(payload)='object'),
   CONSTRAINT uq_notification_event_state UNIQUE(event_kind,subject_key,state_sha256)
);
CREATE INDEX ix_notification_event_detected
   ON buildengine.notification_event(detected_at,event_id);

-- Store the event's affected scopes. A global active-catalog finding is
-- distinguishable from its impact on any number of individual stack selections.
CREATE TABLE buildengine.notification_event_scope (
   event_id bigint NOT NULL REFERENCES buildengine.notification_event(event_id),
   scope_kind text NOT NULL CHECK (scope_kind IN ('catalog-active','stackbuilder')),
   scope_key text NOT NULL CHECK (length(scope_key) BETWEEN 1 AND 512),
   PRIMARY KEY(event_id,scope_kind,scope_key),
   CHECK (scope_kind <> 'catalog-active' OR scope_key='all')
);
CREATE INDEX ix_notification_event_scope_lookup
   ON buildengine.notification_event_scope(scope_kind,scope_key,event_id);

CREATE TABLE buildengine.notification_recipient (
   recipient_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
   email_address text NOT NULL
      CHECK (length(email_address) BETWEEN 3 AND 254 AND
             email_address = btrim(email_address) AND
             email_address !~ '[[:space:]]'),
   enabled boolean NOT NULL DEFAULT true,
   created_at timestamptz NOT NULL DEFAULT clock_timestamp()
);
CREATE UNIQUE INDEX uq_notification_recipient_address
   ON buildengine.notification_recipient(lower(email_address));

-- One recipient may have catalog-level responsibility and several stack roles.
CREATE TABLE buildengine.notification_subscription (
   subscription_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
   recipient_id bigint NOT NULL
      REFERENCES buildengine.notification_recipient(recipient_id),
   scope_kind text NOT NULL CHECK (scope_kind IN ('catalog-active','stackbuilder')),
   scope_key text NOT NULL CHECK (length(scope_key) BETWEEN 1 AND 512),
   enabled boolean NOT NULL DEFAULT true,
   UNIQUE(recipient_id,scope_kind,scope_key),
   CHECK (scope_kind <> 'catalog-active' OR scope_key='all')
);
CREATE INDEX ix_notification_subscription_scope
   ON buildengine.notification_subscription(scope_kind,scope_key)
   WHERE enabled;

-- A report snapshot is immutable once prepared. The digest identity is
-- assigned per recipient and reporting window; no per-event SMTP is permitted.
CREATE TABLE buildengine.notification_digest (
   digest_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
   recipient_id bigint NOT NULL
      REFERENCES buildengine.notification_recipient(recipient_id),
   digest_key char(64) NOT NULL UNIQUE
      CHECK (digest_key ~ '^[0-9a-f]{64}$'),
   period_start timestamptz NOT NULL,
   period_end timestamptz NOT NULL,
   state text NOT NULL DEFAULT 'prepared'
      CHECK (state IN ('prepared','sending','accepted',
                       'failed','uncertain','cancelled')),
   snapshot jsonb NOT NULL CHECK (jsonb_typeof(snapshot)='object'),
   created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
   sending_at timestamptz,
   accepted_at timestamptz,
   updated_at timestamptz NOT NULL DEFAULT clock_timestamp(),
   CHECK (period_end>period_start),
   CHECK (state<>'accepted' OR accepted_at IS NOT NULL),
   UNIQUE(digest_id,recipient_id)
);
CREATE INDEX ix_notification_digest_state
   ON buildengine.notification_digest(state,updated_at);

-- A recipient/event pair exists exactly once, regardless of how many
-- StackBuilder projects or global subscriptions make it relevant.
-- The digest foreign key prevents incorrectly assigning another user's report.
CREATE TABLE buildengine.notification_recipient_event (
   recipient_id bigint NOT NULL
      REFERENCES buildengine.notification_recipient(recipient_id),
   event_id bigint NOT NULL
      REFERENCES buildengine.notification_event(event_id),
   first_relevant_at timestamptz NOT NULL DEFAULT clock_timestamp(),
   digest_id bigint,
   PRIMARY KEY(recipient_id,event_id),
   FOREIGN KEY(digest_id,recipient_id)
      REFERENCES buildengine.notification_digest(digest_id,recipient_id)
);
CREATE INDEX ix_notification_recipient_event_pending
   ON buildengine.notification_recipient_event(recipient_id,first_relevant_at,event_id)
   WHERE digest_id IS NULL;
CREATE INDEX ix_notification_recipient_event_digest
   ON buildengine.notification_recipient_event(digest_id)
   WHERE digest_id IS NOT NULL;

-- Record each transport handoff before SMTP I/O. SMTP acceptance followed by
-- a crash before DB commit must be treated as uncertain, NOT resent blindly.
CREATE TABLE buildengine.notification_delivery_attempt (
   attempt_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
   digest_id bigint NOT NULL
      REFERENCES buildengine.notification_digest(digest_id),
   attempt_no integer NOT NULL CHECK (attempt_no>0),
   state text NOT NULL DEFAULT 'sending'
      CHECK (state IN ('sending','accepted','failed','uncertain')),
   started_at timestamptz NOT NULL DEFAULT clock_timestamp(),
   finished_at timestamptz,
   diagnostic_code text,
   UNIQUE(digest_id,attempt_no),
   CHECK ((state='sending' AND finished_at IS NULL) OR
          (state<>'sending' AND finished_at IS NOT NULL))
);
CREATE UNIQUE INDEX uq_notification_delivery_active
   ON buildengine.notification_delivery_attempt(digest_id)
   WHERE state='sending';

-- No stored SMTP credentials, raw SMTP responses, or MIME body.
-- The report snapshot can later drive both PDF and XLSX, and server downloads.
REVOKE ALL ON buildengine.notification_event,
   buildengine.notification_event_scope,buildengine.notification_recipient,
   buildengine.notification_subscription,buildengine.notification_digest,
   buildengine.notification_recipient_event,
   buildengine.notification_delivery_attempt FROM PUBLIC;
GRANT SELECT ON buildengine.notification_event,
   buildengine.notification_event_scope,buildengine.notification_recipient,
   buildengine.notification_subscription,buildengine.notification_digest,
   buildengine.notification_recipient_event,
   buildengine.notification_delivery_attempt TO buildengine_reader;

COMMIT;

-- Future Common delivery worker contract:
-- (1) INSERT event ON CONFLICT DO NOTHING using stable semantic SHA-256.
-- (2) Assign events to scope(s), then recipient/event pair ON CONFLICT DO NOTHING.
-- (3) Create recipient digest and assign currently pending events in one transaction.
-- (4) Commit digest and delivery-attempt='sending' BEFORE SMTP I/O.
-- (5) After confirmed SMTP acceptance commit attempt/digest='accepted'.
-- (6) On restart, mark leftover 'sending' as 'uncertain', no automatic retry.
-- (7) Already 'accepted' digest/event combinations are never re-sent.
-- (8) Retry of 'uncertain' must require manual resolution or a durable
--     provider-confirmation mechanism; SMTP itself does not provide exactly-once.
