-- Read-only regression checks for Update_15.
-- Run after deploying Update_15.sql in each database.
BEGIN READ ONLY;
DO $test$
DECLARE
   js_previous jsonb:='{"selectedVersions":[{"library":"bzip2","version":"1.0.8"},{"library":"libarchive","version":"3.8.9"}],"closure":[{"library":"bzip2","version":"1.0.8","contractTimestamp":"old"},{"library":"libarchive","version":"3.8.9","contractTimestamp":"old"}],"archive":{"status":"unprepared"}}'::jsonb;
   js_metadata_only jsonb:='{"selectedVersions":[{"library":"libarchive","version":"3.8.9"},{"library":"bzip2","version":"1.0.8"}],"closure":[{"library":"bzip2","version":"1.0.8","contractTimestamp":"new"},{"library":"libarchive","version":"3.8.9","contractTimestamp":"new"}],"archive":{"status":"ready","fingerprint":"new"}}'::jsonb;
   js_version_change jsonb:='{"selectedVersions":[{"library":"bzip2","version":"1.0.8"},{"library":"libarchive","version":"3.8.11"}],"closure":[{"library":"bzip2","version":"1.0.8"},{"library":"libarchive","version":"3.8.11"}]}'::jsonb;
   js_dependency_change jsonb:='{"selectedVersions":[{"library":"bzip2","version":"1.0.8"},{"library":"libarchive","version":"3.8.9"}],"closure":[{"library":"bzip2","version":"1.0.8"},{"library":"libarchive","version":"3.8.9"},{"library":"zlib","version":"1.4"}]}'::jsonb;
BEGIN
   IF to_regprocedure('buildengine.stack_coordinates_changed(jsonb,jsonb)') IS NULL THEN
      RAISE EXCEPTION 'Update_15 is not installed';
   END IF;
   IF buildengine.stack_coordinates_changed(js_previous,js_metadata_only) THEN
      RAISE EXCEPTION 'Regression: metadata, archive or order created a version change';
   END IF;
   IF NOT buildengine.stack_coordinates_changed(js_previous,js_version_change) THEN
      RAISE EXCEPTION 'Regression: library version update was not detected';
   END IF;
   IF NOT buildengine.stack_coordinates_changed(js_previous,js_dependency_change) THEN
      RAISE EXCEPTION 'Regression: changed transitive closure was not detected';
   END IF;
   RAISE NOTICE 'Update_15 semantic coordinate comparison: PASS';
END;
$test$;
ROLLBACK;
