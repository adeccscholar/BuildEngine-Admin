-- BuildEngine Update_17: restore the required StackBuilder coordinate comparator.
-- Repair only missing/drifted notification dependency. Preserve Update_16
-- CVE critical-transition logic, all observations, events and delivery state.
-- Run after verifying that Update_16 semantics are installed.
BEGIN;
SET LOCAL ROLE buildengine_user;

DO $check$
DECLARE
   reg_observe regprocedure:=
      to_regprocedure('buildengine.observe_notification_scope(text,text,jsonb)');
BEGIN
   IF reg_observe IS NULL THEN
      RAISE EXCEPTION 'Update_17 requires observe_notification_scope; apply prior migrations first';
   END IF;
   IF position('criticalTransition' IN pg_get_functiondef(reg_observe))=0 THEN
      RAISE EXCEPTION 'Update_17 requires Update_16 observation semantics; do not replay Update_15 over Update_16';
   END IF;
   IF to_regclass('buildengine.schema_migration') IS NULL THEN
      RAISE EXCEPTION 'Update_17 requires the schema migration registry from Update_13';
   END IF;
END;
$check$;

-- Compare coordinate SETS; array order and metadata such as
-- contractTimestamp, archiveFingerprint, status, sha256 do not constitute
-- selection or dependency-version changes.
CREATE OR REPLACE FUNCTION buildengine.stack_coordinates_changed(
   js_previous jsonb,js_current jsonb)
RETURNS boolean
LANGUAGE sql IMMUTABLE STRICT
SET search_path=pg_catalog,buildengine
AS $compare$
   SELECT EXISTS(
      (SELECT 'selected' AS kind,
         x.value->>'library' AS library,x.value->>'version' AS version
       FROM jsonb_array_elements(COALESCE(js_previous->'selectedVersions','[]'::jsonb)) AS x
       UNION
       SELECT 'closure',x.value->>'library',x.value->>'version'
       FROM jsonb_array_elements(COALESCE(js_previous->'closure','[]'::jsonb)) AS x)
      EXCEPT
      (SELECT 'selected',x.value->>'library',x.value->>'version'
       FROM jsonb_array_elements(COALESCE(js_current->'selectedVersions','[]'::jsonb)) AS x
       UNION
       SELECT 'closure',x.value->>'library',x.value->>'version'
       FROM jsonb_array_elements(COALESCE(js_current->'closure','[]'::jsonb)) AS x)
   ) OR EXISTS(
      (SELECT 'selected' AS kind,
         x.value->>'library' AS library,x.value->>'version' AS version
       FROM jsonb_array_elements(COALESCE(js_current->'selectedVersions','[]'::jsonb)) AS x
       UNION
       SELECT 'closure',x.value->>'library',x.value->>'version'
       FROM jsonb_array_elements(COALESCE(js_current->'closure','[]'::jsonb)) AS x)
      EXCEPT
      (SELECT 'selected',x.value->>'library',x.value->>'version'
       FROM jsonb_array_elements(COALESCE(js_previous->'selectedVersions','[]'::jsonb)) AS x
       UNION
       SELECT 'closure',x.value->>'library',x.value->>'version'
       FROM jsonb_array_elements(COALESCE(js_previous->'closure','[]'::jsonb)) AS x)
   );
$compare$;

REVOKE ALL ON FUNCTION
   buildengine.stack_coordinates_changed(jsonb,jsonb) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION
   buildengine.stack_coordinates_changed(jsonb,jsonb) TO buildengine_user;

-- Fail the transaction if the comparator changes coordinates incorrectly.
DO $verify$
DECLARE
   js_original jsonb:='{"selectedVersions":[{"library":"zlib","version":"1.4"}],"closure":[{"library":"zlib","version":"1.4","contractTimestamp":"old"}]}'::jsonb;
   js_metadata jsonb:='{"selectedVersions":[{"library":"zlib","version":"1.4"}],"closure":[{"library":"zlib","version":"1.4","contractTimestamp":"new"}],"archive":{"status":"ready"}}'::jsonb;
   js_changed jsonb:='{"selectedVersions":[{"library":"zlib","version":"1.4"}],"closure":[{"library":"zlib","version":"1.5"}]}'::jsonb;
BEGIN
   IF buildengine.stack_coordinates_changed(js_original,js_metadata) THEN
      RAISE EXCEPTION 'Update_17 regression: metadata-only changes produced a dependency event';
   END IF;
   IF NOT buildengine.stack_coordinates_changed(js_original,js_changed) THEN
      RAISE EXCEPTION 'Update_17 regression: transitive dependency version change was missed';
   END IF;
END;
$verify$;

INSERT INTO buildengine.schema_migration(migration_no,migration_name,evidence)
VALUES(17,'Update_17.sql',
   'Restore and verify StackBuilder coordinate comparator, preserve Update_16 semantics')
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
FROM generate_series(1,17) AS s(migration_no)
CROSS JOIN detected AS d
LEFT JOIN buildengine.schema_migration AS m ON m.migration_no=s.migration_no
ORDER BY s.migration_no;
COMMIT;
