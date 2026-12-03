-- BuildEngine Update_13: auditable SQL migration registry.
-- Update_13 does not assert that older migrations were executed.
-- Apply only after verifying Updates 9 through 12 using Check-Migrations.sql.
BEGIN;
SET LOCAL ROLE buildengine_user;

DO $check$
BEGIN
   IF to_regprocedure('buildengine.observe_notification_scope(text,text,jsonb)') IS NULL
      OR to_regprocedure('buildengine.sync_notification_subscriptions(text,text,jsonb)') IS NULL
      OR to_regprocedure('buildengine.prepare_notification_digests(integer)') IS NULL
      OR position('previousClosure' IN COALESCE(pg_get_functiondef(
         to_regprocedure('buildengine.observe_notification_scope(text,text,jsonb)')),''))=0
   THEN
      RAISE EXCEPTION 'Update_13 requires verified notification migrations 9, 10 and 11';
   END IF;
   IF position('i_aggregation_minutes' IN COALESCE(pg_get_functiondef(
      to_regprocedure('buildengine.prepare_notification_digests(integer)')),''))=0
   THEN
      RAISE EXCEPTION 'Notification digest function is unavailable';
   END IF;
END;
$check$;

CREATE TABLE IF NOT EXISTS buildengine.schema_migration (
   migration_no integer PRIMARY KEY CHECK(migration_no>0),
   migration_name text NOT NULL,
   applied_at timestamptz NOT NULL DEFAULT clock_timestamp(),
   applied_by name NOT NULL DEFAULT session_user,
   evidence text NOT NULL CHECK(length(evidence)>0)
);

-- Never backfill 1..12 as applied: the historical installation records are unknown.
INSERT INTO buildengine.schema_migration(migration_no,migration_name,evidence)
VALUES (13,'Update_13.sql','Recorded atomically by the migration itself')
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
FROM generate_series(1,13) AS s(migration_no)
CROSS JOIN detected AS d
LEFT JOIN buildengine.schema_migration AS m ON m.migration_no=s.migration_no
ORDER BY s.migration_no;

REVOKE ALL ON buildengine.schema_migration FROM PUBLIC;
GRANT SELECT ON buildengine.schema_migration TO buildengine_reader;
GRANT SELECT ON buildengine.v_schema_migration_status TO buildengine_reader;
COMMIT;
