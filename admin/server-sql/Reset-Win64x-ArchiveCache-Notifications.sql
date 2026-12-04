-- SPDX-FileCopyrightText: 2026 adecc Systemhaus GmbH
-- SPDX-License-Identifier: LicenseRef-PolyForm-Noncommercial-1.0.0
--
-- One-time Win64x 2.0.0 cache reset for a stopped BuildEngineServer.
-- Run after the physical package/stack ZIP caches have been cleared.
-- Run as a database administrator permitted to SET ROLE buildengine_user,
-- or as buildengine_user. PostgreSQL 15+.
--
-- Deletes only regenerable archive-cache records and notification history.
-- Intentionally preserves:
--   * buildengine.library_version, all catalog/assessment records,
--   * BuildEngine FSM / completed scope evidence,
--   * buildengine.notification_recipient and notification_subscription,
--   * buildengine.schema_migration, configuration, and XML sources.
-- Run ONCE for each database being reset. This is NOT a numbered schema migration.
-- Stop all BuildEngineServer instances and notification workers first.
--
-- Notification history is deliberately forgotten, including accepted SMTP
-- deliveries. Recipient/subscription configuration is retained. The next
-- monitor run establishes a fresh silent baseline, rather than replaying
-- all currently known CVEs as newly detected events.

BEGIN;
SET LOCAL ROLE buildengine_user;
SET LOCAL lock_timeout = '10s';

-- The delivery attempts and recipient-event relationships reference digests.
-- Remove dependent rows first; none of these tables has ON DELETE CASCADE.
DELETE FROM buildengine.notification_delivery_attempt;
DELETE FROM buildengine.notification_recipient_event;
DELETE FROM buildengine.notification_digest;

-- Event scopes reference events. Keep the two deletes in this order.
DELETE FROM buildengine.notification_event_scope;
DELETE FROM buildengine.notification_event;

-- Reset notification observation baselines, not recipient configuration.
DELETE FROM buildengine.notification_monitor_observation;
DELETE FROM buildengine.notification_monitor_scope;

-- Only the ZIP cache registry: library and StackBuilder archives are regenerated
-- by the server, without resetting library state, source timestamps, or XML.
DELETE FROM buildengine.archive_cache
WHERE cache_kind IN ('library','stack');

DO $check$
BEGIN
   IF EXISTS (SELECT 1 FROM buildengine.notification_delivery_attempt)
      OR EXISTS (SELECT 1 FROM buildengine.notification_recipient_event)
      OR EXISTS (SELECT 1 FROM buildengine.notification_digest)
      OR EXISTS (SELECT 1 FROM buildengine.notification_event_scope)
      OR EXISTS (SELECT 1 FROM buildengine.notification_event)
      OR EXISTS (SELECT 1 FROM buildengine.notification_monitor_observation)
      OR EXISTS (SELECT 1 FROM buildengine.notification_monitor_scope)
      OR EXISTS (SELECT 1 FROM buildengine.archive_cache
                  WHERE cache_kind IN ('library','stack'))
   THEN
      RAISE EXCEPTION 'Win64x cache reset incomplete; transaction rolled back';
   END IF;
END;
$check$;

COMMIT;

-- Optional post-reset verification (read-only):
-- SELECT cache_kind,state,count(*) FROM buildengine.archive_cache GROUP BY 1,2;
-- SELECT count(*) FROM buildengine.notification_event;
-- SELECT count(*) FROM buildengine.notification_monitor_scope;
-- SELECT count(*) FROM buildengine.notification_subscription;
