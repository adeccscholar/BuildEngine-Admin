-- Rollback-only verification for UTC-aligned CVE schedule persistence.
BEGIN;
SET LOCAL ROLE buildengine_user;
DO $check$
BEGIN
   IF NOT EXISTS(SELECT 1 FROM buildengine.schema_migration WHERE migration_no=20) THEN
      RAISE EXCEPTION 'Update_20 is not recorded';
   END IF;
   IF NOT EXISTS(SELECT 1 FROM buildengine.cve_refresh_schedule
      WHERE schedule_key='provider-cves') THEN
      RAISE EXCEPTION 'Missing CVE refresh schedule seed row';
   END IF;
END;
$check$;

SAVEPOINT cve_slot_test;
UPDATE buildengine.cve_refresh_schedule SET
   last_started_slot_epoch=1796428800,
   last_started_at=clock_timestamp(),
   last_completed_slot_epoch=1796428800,
   last_completed_at=clock_timestamp(),
   last_status='completed'
WHERE schedule_key='provider-cves';
DO $check$
BEGIN
   IF NOT EXISTS(SELECT 1 FROM buildengine.cve_refresh_schedule
      WHERE schedule_key='provider-cves'
        AND last_completed_slot_epoch=1796428800
        AND last_status='completed') THEN
      RAISE EXCEPTION 'CVE refresh slot did not persist correctly';
   END IF;
END;
$check$;
ROLLBACK TO SAVEPOINT cve_slot_test;
ROLLBACK;
