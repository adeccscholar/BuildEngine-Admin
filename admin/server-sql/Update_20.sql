-- BuildEngine Update_20: persisted UTC-aligned CVE-provider refresh schedule.
-- Requires Update_19; never truncates provider evidence or notification history.
BEGIN;
SET LOCAL ROLE buildengine_user;

DO $check$
BEGIN
   IF NOT EXISTS(SELECT 1 FROM buildengine.schema_migration AS migration
      WHERE migration.migration_no=19) THEN
      RAISE EXCEPTION 'Update_20 requires recorded Update_19';
   END IF;
END;
$check$;

CREATE TABLE IF NOT EXISTS buildengine.cve_refresh_schedule (
   schedule_key text PRIMARY KEY CHECK(schedule_key='provider-cves'),
   last_started_slot_epoch bigint,
   last_completed_slot_epoch bigint,
   last_started_at timestamptz,
   last_completed_at timestamptz,
   last_failed_at timestamptz,
   last_error text NOT NULL DEFAULT '',
   last_status text NOT NULL DEFAULT 'never'
      CHECK(last_status IN ('never','running','completed','failed')),
   CONSTRAINT ck_cve_refresh_slot_order CHECK(
      last_completed_slot_epoch IS NULL OR last_started_slot_epoch IS NULL OR
      last_completed_slot_epoch<=last_started_slot_epoch)
);
INSERT INTO buildengine.cve_refresh_schedule(schedule_key)
VALUES('provider-cves')
ON CONFLICT(schedule_key) DO NOTHING;
GRANT SELECT ON buildengine.cve_refresh_schedule TO buildengine_reader;
GRANT SELECT,INSERT,UPDATE ON buildengine.cve_refresh_schedule TO buildengine_user;

INSERT INTO buildengine.schema_migration(migration_no,migration_name,evidence)
VALUES(20,'Update_20.sql',
   'Persist UTC fixed-slot CVE provider refresh completion and failure evidence')
ON CONFLICT(migration_no) DO NOTHING;

-- Leave earlier migration-detection rules and history untouched.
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
FROM generate_series(1,20) AS s(migration_no)
CROSS JOIN detected AS d
LEFT JOIN buildengine.schema_migration AS m ON m.migration_no=s.migration_no
ORDER BY s.migration_no;
COMMIT;
