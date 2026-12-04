-- Migrate_Win64x_CachePaths.sql: data-only migration of cached BCC64X path references.
-- Historical name in BuildEngine-Server was Update_8.sql (incorrect numbering).
-- This is NOT a numbered schema migration; do not confuse it with canonical
-- Update_8.sql, which creates notification infrastructure.
-- Apply after the on-disk Win64x migration, with BuildEngineServer stopped.
-- All library FSM states, assessments, catalog identities, build timestamps,
-- stack selections, and archive_cache.state values remain unchanged.
-- No schema changes: archive_cache.archive_sha256 already exists in Update_7.
BEGIN;
SET LOCAL ROLE buildengine_user;

WITH rewritten AS (
   SELECT library_id,version_no,
      replace(replace(replace(artifact_manifest,
         '/win64/','/Win64x/'),
         E'\\\\win64\\\\',E'\\\\Win64x\\\\'),
         E'\\win64\\',E'\\Win64x\\') AS str_new
   FROM buildengine.library_version
   WHERE artifact_manifest IS NOT NULL
)
UPDATE buildengine.library_version AS v
SET artifact_manifest=r.str_new
FROM rewritten AS r
WHERE v.library_id=r.library_id
  AND v.version_no=r.version_no
  AND v.artifact_manifest IS DISTINCT FROM r.str_new;

WITH rewritten AS (
   SELECT showcase_path,
      replace(replace(replace(showcase_manifest,
         '/win64/','/Win64x/'),
         E'\\\\win64\\\\',E'\\\\Win64x\\\\'),
         E'\\win64\\',E'\\Win64x\\') AS str_new
   FROM buildengine.showcase_cache
   WHERE showcase_manifest IS NOT NULL
)
UPDATE buildengine.showcase_cache AS v
SET showcase_manifest=r.str_new
FROM rewritten AS r
WHERE v.showcase_path=r.showcase_path
  AND v.showcase_manifest IS DISTINCT FROM r.str_new;

-- No UPDATE is issued against library_scope_state, assessment tables,
-- the library catalog's version/timestamp/status columns, or archive_cache.
-- The restarted native exporter recomputes package/stack ZIP SHA256 and
-- updates archive_cache.archive_sha256 through its existing writer role.
COMMIT;

-- Read-only inspection of archive cache after native regeneration:
SELECT cache_kind,cache_key,state,archive_path,archive_bytes,archive_sha256
FROM buildengine.archive_cache
WHERE state='ready'
ORDER BY cache_kind,cache_key;
