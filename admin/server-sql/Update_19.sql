-- BuildEngine Update_19: persist independent library-only package metadata.
-- Archive bytes remain on disk. Existing archive identities and notifications
-- remain unchanged; this migration is additive to the accepted kinds.
BEGIN;
SET LOCAL ROLE buildengine_user;

DO $check$
BEGIN
   IF NOT EXISTS (SELECT 1 FROM buildengine.schema_migration AS migration
                  WHERE migration.migration_no=18) THEN
      RAISE EXCEPTION 'Update_19 requires recorded Update_18';
   END IF;
   IF to_regclass('buildengine.archive_cache') IS NULL THEN
      RAISE EXCEPTION 'Update_19 requires persistent archive cache from Update_7';
   END IF;
END;
$check$;

ALTER TABLE buildengine.archive_cache
   DROP CONSTRAINT ck_archive_cache_kind;
ALTER TABLE buildengine.archive_cache
   ADD CONSTRAINT ck_archive_cache_kind CHECK(
      cache_kind IN ('library','library-only','stack'));

-- Update_18 could preserve legacy notification kinds under NOT VALID.
-- These three StackBuilder kinds are known historical BuildEngine events,
-- not corrupt data. Recognize them rather than leaving the constraint invalid.
DO $check$
DECLARE
   strUnknown text;
BEGIN
   SELECT string_agg(DISTINCT event.event_kind,', ' ORDER BY event.event_kind)
      INTO strUnknown
   FROM buildengine.notification_event AS event
   WHERE event.event_kind NOT IN (
      'cve-new','cve-reclassified','cve-resolved','library-version',
      'dependency-change','stack-release','stack-versions-available',
      'stack-definition','stack-failed','stack-published');
   IF strUnknown IS NOT NULL THEN
      RAISE EXCEPTION
         'Update_19: unknown historical notification event kinds: %',
         strUnknown;
   END IF;
END;
$check$;

ALTER TABLE buildengine.notification_event
   DROP CONSTRAINT IF EXISTS notification_event_event_kind_check;
ALTER TABLE buildengine.notification_event
   ADD CONSTRAINT notification_event_event_kind_check
   CHECK (event_kind IN (
      'cve-new','cve-reclassified','cve-resolved','library-version',
      'dependency-change','stack-release','stack-versions-available',
      'stack-definition','stack-failed','stack-published'));
-- The constraint is immediately validated against all historical rows.
-- No notification record is changed, deleted or reset.

CREATE INDEX IF NOT EXISTS idx_archive_cache_library_only_ready
   ON buildengine.archive_cache(cache_key)
   WHERE cache_kind='library-only' AND state='ready';

INSERT INTO buildengine.schema_migration(migration_no,migration_name,evidence)
VALUES(19,'Update_19.sql',
   'Persist independent library-only ZIP state, SHA-256, path and size')
ON CONFLICT(migration_no) DO NOTHING;

-- Existing migration-status view defined by Update_18; preserve all its
-- diagnostics while extending only the last known migration number.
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
FROM generate_series(1,19) AS s(migration_no)
CROSS JOIN detected AS d
LEFT JOIN buildengine.schema_migration AS m ON m.migration_no=s.migration_no
ORDER BY s.migration_no;
COMMIT;
