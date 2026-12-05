# BuildEngine Server SQL deployment mirror

This directory contains **deployment copies** of the SQL scripts developed and
maintained in the **BuildEngine-Server** repository:

- **Authoritative source:** `BuildEngine-Server/internal/postgresql/*.sql`
- **Distribution mirror:** `BuildEngine-Admin/admin/server-sql/*.sql`
- **Installed location:** `<BuildEngine production root>/admin/server-sql/`

The SQL files are copied **unchanged** from the server development repository
to this directory, so the existing recursive BuildEngine-Admin repository sync
distributes them to the production server along with the other administration
files. This directory is not an independent SQL source of truth. Do not edit
SQL files here: edit the originating file in `BuildEngine-Server`, then run
`BuildEngine-Server/internal/postgresql/Sync-AdminSqlMirror.ps1` from the
server checkout to refresh the distribution copy. Run
`Verify-AdminSqlMirror.ps1` to require byte-for-byte SHA-256 parity.

The mirror includes the current `BuildEngine.sql` greenfield baseline, the
legacy `BuildEngine-Legacy.sql` compatibility script, numbered
`Update_1.sql` through `Update_20.sql`, migration/verification scripts,
assessment seed SQL, the rollback-only `Test-Update_18.sql` regression,
and separate Win64x operational scripts.

**Distribution is not database migration.** Neither BuildEngine's repository
synchronization nor the Server applies these SQL scripts to PostgreSQL
automatically. Verify the target database's recorded migration state before
running an update, stop affected writer/server processes for schema changes,
and never apply a greenfield baseline to an existing database. The legacy
compatibility script is not interchangeable with the uppercase greenfield script.
The separate `Reset-Win64x-ArchiveCache-Notifications.sql` can delete
notification history; never run it as part of routine sync or deployment.

For deployment procedures and migration ordering, consult
`BuildEngine-Server/internal/postgresql/README.md` and
`BuildEngine-Admin/admin/Migrations.md`.

Only this Server SQL mirror is relocated. The independent SQL files under
`admin/security/` are separate BuildEngine-Admin security-schema assets and
are **not** copies of the Server PostgreSQL schema.

The deployment mirror now includes **Update_20.sql** (persisted UTC CVE-provider
schedule), rollback-only **Test-Update_20.sql** and read-only
**Diagnose-Update_18.sql**. Apply only migrations that have not already been
recorded in `buildengine.schema_migration`, in ascending order, with affected
server/writer processes stopped. The latest CVE slot is tracked by PostgreSQL
and does not require re-fetching provider APIs on an ordinary service restart.
The source is still `BuildEngine-Server/internal/postgresql` and this folder
remains a byte-identical deployment mirror, not an independent SQL source.
