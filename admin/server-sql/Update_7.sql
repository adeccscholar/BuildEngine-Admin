-- Update_7.sql: persistent ZIP cache manifest and StackBuilder XML identities.
-- Apply to existing BuildEngine databases after Update_6.sql.
-- ZIP bytes remain on disk; PostgreSQL stores metadata only.
BEGIN;
SET LOCAL ROLE buildengine_user;

CREATE TABLE IF NOT EXISTS buildengine.archive_cache (
   cache_kind text NOT NULL,
   cache_key text NOT NULL,
   source_sha256 text,
   source_fingerprint text NOT NULL,
   archive_path text,
   archive_sha256 text,
   archive_bytes bigint,
   state text NOT NULL,
   checked_at timestamptz NOT NULL DEFAULT clock_timestamp(),
   built_at timestamptz,
   diagnostic text NOT NULL DEFAULT '',
   CONSTRAINT pk_archive_cache PRIMARY KEY(cache_kind,cache_key),
   CONSTRAINT ck_archive_cache_kind CHECK(cache_kind IN ('library','stack')),
   CONSTRAINT ck_archive_cache_state CHECK(state IN ('queued','building','ready','invalid','failed','cancelled')),
   CONSTRAINT ck_archive_cache_sha CHECK(source_sha256 IS NULL OR source_sha256 ~ '^[0-9a-f]{64}$'),
   CONSTRAINT ck_archive_cache_archive_sha CHECK(archive_sha256 IS NULL OR archive_sha256 ~ '^[0-9a-f]{64}$'),
   CONSTRAINT ck_archive_cache_size CHECK(archive_bytes IS NULL OR archive_bytes>=0),
   CONSTRAINT ck_archive_cache_ready CHECK(state<>'ready' OR
      (archive_path IS NOT NULL AND archive_bytes IS NOT NULL))
);

CREATE INDEX IF NOT EXISTS idx_archive_cache_checked
   ON buildengine.archive_cache(cache_kind,checked_at);

GRANT SELECT ON buildengine.archive_cache TO buildengine_reader;
COMMIT;
