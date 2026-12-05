-- Rollback-only regression test for Update_19.
-- Confirms the new library-only cache identity and leaves no data behind.
BEGIN;
SET LOCAL ROLE buildengine_user;

DO $check$
BEGIN
   IF NOT EXISTS (
      SELECT 1 FROM buildengine.schema_migration WHERE migration_no=19
   ) THEN
      RAISE EXCEPTION 'Update_19 is not recorded';
   END IF;
END;
$check$;

SAVEPOINT test_archive_kind;
INSERT INTO buildengine.archive_cache(
   cache_kind,cache_key,source_fingerprint,state,diagnostic
) VALUES(
   'library-only','__update19_test__@0.0.0',
   'test-only-fingerprint','queued','rollback-only migration test'
);
DO $check$
BEGIN
   IF NOT EXISTS (
      SELECT 1 FROM buildengine.archive_cache
      WHERE cache_kind='library-only'
        AND cache_key='__update19_test__@0.0.0'
        AND state='queued'
   ) THEN
      RAISE EXCEPTION 'library-only cache identity could not be persisted';
   END IF;
END;
$check$;
ROLLBACK TO SAVEPOINT test_archive_kind;
ROLLBACK;
