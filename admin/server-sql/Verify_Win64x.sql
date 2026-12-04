-- BuildEngine BCC64X Win64x migration: read-only audit.
-- PostgreSQL 15+. Run against the existing BuildEngine database.
-- Nothing in this script modifies status, FSM, catalog or cache rows.
BEGIN READ ONLY;

SELECT 'library_version.artifact_manifest' AS source,
       count(*) FILTER (
          WHERE position('/win64/' in artifact_manifest)>0
             OR position(E'\\win64\\' in artifact_manifest)>0
       ) AS legacy_rows,
       count(*) AS total_rows
FROM buildengine.library_version
UNION ALL
SELECT 'showcase_cache.showcase_manifest',
       count(*) FILTER (
          WHERE position('/win64/' in showcase_manifest)>0
             OR position(E'\\win64\\' in showcase_manifest)>0
       ),
       count(*)
FROM buildengine.showcase_cache
UNION ALL
SELECT 'archive_cache.archive_path',
       count(*) FILTER (
          WHERE position('/win64/' in archive_path)>0
             OR position(E'\\win64\\' in archive_path)>0
       ),
       count(*)
FROM buildengine.archive_cache;

-- Technical cache state must be reviewed separately from BuildEngine FSM.
SELECT cache_kind,state,count(*) AS records,
       count(*) FILTER (
          WHERE state='ready' AND
             (archive_sha256 IS NULL OR archive_bytes IS NULL)
       ) AS missing_ready_zip_evidence
FROM buildengine.archive_cache
GROUP BY cache_kind,state
ORDER BY cache_kind,state;

-- Archive hashes and sizes are compared to the offline PowerShell audit.
SELECT cache_kind,cache_key,archive_path,archive_bytes,archive_sha256,state
FROM buildengine.archive_cache
WHERE archive_path IS NOT NULL
ORDER BY cache_kind,cache_key;

-- FSM evidence must not be reset by a purely physical directory migration.
SELECT d.state_code,count(*) AS scope_records,
       count(*) FILTER (WHERE s.completed_at IS NOT NULL) AS completed_scopes
FROM buildengine.library_scope_state AS s
JOIN buildengine.dom_library_state AS d ON d.state_id=s.state_id
GROUP BY d.state_code
ORDER BY d.state_code;

COMMIT;
