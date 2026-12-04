# SQL migration verification and registry

## Source and deployment directory

The SQL scripts in `admin/server-sql/` are verbatim distribution copies
of `BuildEngine-Server/internal/postgresql/*.sql`, which is the development
and authoritative source. BuildEngine's recursive Admin synchronization
distributes the directory to `<production-root>/admin/server-sql/` without
executing any SQL. Update the Server repository first, run
`internal/postgresql/Sync-AdminSqlMirror.ps1` from its checkout, then
verify parity with `Verify-AdminSqlMirror.ps1` before publishing Admin.
The independently managed `admin/security/*.sql` files are unaffected.

Run `admin/server-sql/Check-Migrations.sql` as a read-only query on **each** database
(development and production). Check independently; source-control history
cannot establish the applied state of a database.

Updates 10 and 11 can be detected through installed function signatures and
the `previousClosure` marker. Such detection does **not** prove that the
specific migration files executed. Update 12 similarly cannot be proven
retroactively from source inspection. Do not mark historical versions as applied
without trusted SQL deployment records.

After manually checking prerequisites, run `admin/server-sql/Update_13.sql`. It creates
`buildengine.schema_migration` and
`buildengine.v_schema_migration_status`. Only Update 13 is recorded as
executed by its own transaction. Earlier migrations are displayed as detected,
possibly installed, or unknown. Never infer historical execution timestamps.

Inspect:

```sql
SELECT * FROM buildengine.v_schema_migration_status ORDER BY migration_no;
```

All future updates should append a registry insert within the **same SQL
transaction** as their schema changes, after successful DDL. This prevents a
migration from being reported as applied when its transaction fails.

**Important:** Do not replay Update 10, 11 or 12 blindly. Confirm the
installed function definitions and deployment records first.

## StackBuilder notification stage migration

After verifying and applying Update_13, apply `Update_14.sql` once. It
records itself in the schema registry, enables persistent idempotent
`stack-definition`, `stack-published`, `stack-failed`, and `manual-report`
source events, and makes urgent StackBuilder phases flush all existing pending
events for one recipient into one consolidated digest. Ordinary CVE events still
observe the configured aggregation window.

The manual Send Report endpoint returns HTTP 202 after the PostgreSQL event is
persisted, **not** after SMTP delivery. The worker subsequently generates the
English PoDoFo PDF and OpenXLSX workbook and sends both as MIME attachments.
Reports are generated in independent temporary directories under
`cache/server/Notfications`. HTTP transfers and SMTP workers remove their
own PDF/XLSX products after completion, with a 24-hour stale-directory
cleanup for interrupted processes. Automatic notification remains
controlled by `BuildEngine.xml` `notifications/@enabled`.

Remember that the registry cannot reconstruct whether Update_10 and Update_11
were originally executed or their original execution dates. The read-only
functional inspection is evidence of currently installed features only.

## Fresh database setup

The base `BuildEngine.sql` creates the core schema but does not itself
create a historical execution ledger. Install `Update_13.sql` and
`Update_14.sql`, `Update_15.sql` and `Update_16.sql` after the base schema on new databases as well, so the
registry and urgent notification functions are present. Do not insert
synthetic historical execution timestamps for the definitions embedded in
the base schema.

## Update 15: suppress metadata-only StackBuilder notifications

Apply `admin/server-sql/Update_15.sql` after the verified Update 13/14 migrations,
on **both development and production databases**. This changes the
installed PostgreSQL function `observe_notification_scope`.
Previously the complete monitored JSON was hashed and every change to it
could produce a `dependency-change`. A StackBuilder state includes
`archive.status`, `archive.fingerprint`, `contractTimestamp` and
`availableVersions`, which can change **without any StackBuilder ZIP being
built** or any library coordinate changing. Those changes remain observable
in PostgreSQL but no longer produce library-version notifications.

The new immutable comparator
`buildengine.stack_coordinates_changed(previous,current)` compares
canonical sets of (`library`,`version`) pairs from both
`selectedVersions` and the full transitive `closure`, disregarding array
order and unrelated fields. Only a genuine coordinate change creates
`dependency-change`. Explicit `stack-definition`, `stack-published`,
`stack-failed`, and `manual-report` events remain separate and unaffected.
A `stack-published` event is still generated only after an archive is
successfully created. Update 15 does not modify the archive cache.

Run `admin/server-sql/Test-Update_15.sql` for read-only assertions: unchanged
bzip2/libarchive coordinates with updated metadata create no version change,
while a library upgrade or changed transitive closure is detected.

**Historical notifications:** Events persisted before Update 15 are not
silently removed from the database, and digests already dispatched are not
retracted. The server HTML now suppresses an identical Previous/Current
version detail on such historical rows, but those old event records still
exist and may already have been queued. Review pending digests separately
if clean-up is required; do not delete notification history blindly.


## Update 16: CVE discovery and crossing the critical boundary

Run `admin/server-sql/Update_16.sql` after `Update_15.sql` on development and
production databases. The migration is atomic and inserts its own recorded
schema-migration row. The schema status view now includes update 16.

For each already-baselined catalog or StackBuilder scope, the observation
function now persists:
- a newly discovered CVE (including noncritical findings);
- a known CVE transitioning **into** critical;
- a known CVE transitioning **out of** critical.

For transitions it retains `previousSeverity`, `previousState`, and the
`criticalTransition` direction in the event JSON. Changes that stay on
the same side of the critical boundary remain observed without generating
an additional CVE-reclassification notification. StackBuilder
`dependency-change` events continue to require actual changes to
selected or transitively resolved library/version coordinates, as defined
in Update 15.

The first complete observation of a new source scope remains silent.
The migration does not replay existing CVE history, modify recipients,
reset observations, enable SMTP, or delete an old notification. Test both
entering and leaving critical before enabling automatic notifications.

The base `BuildEngine.sql` contains the same notification observation
and StackBuilder coordinate-comparison semantics for new databases.

## Update 17: repair missing StackBuilder coordinate comparator (4 December 2026)

The 2026-12-04 notification monitor failure reports a missing PostgreSQL
function `buildengine.stack_coordinates_changed(jsonb,jsonb)`, called by
`observe_notification_scope`. `Update_16.sql` expects this function from
`Update_15.sql` but does not define it. The exact reason the target database
lacks the function must be established through the read-only migration audit.

`Update_17.sql` repairs this dependency without replacing the Update 16
observation function or deleting notifications, subscriptions, digests,
archive caches, and monitoring baselines. It verifies the Update 16
`criticalTransition` implementation, installs the semantic comparator,
checks metadata-only versus coordinate changes and records Update 17
atomically. Run it with the server and database writers stopped, only
once the Update 16 prerequisite is verified. Do **not** replay Update 15
after Update 16: it would overwrite the newer CVE transition semantics.

From the Server checkout:

```bat
psql -h localhost -p 5432 -d BuildEngine -U postgres -v ON_ERROR_STOP=1 -f internal/postgresql/Check-Migrations.sql
psql -h localhost -p 5432 -d BuildEngine -U postgres -v ON_ERROR_STOP=1 -f internal/postgresql/Update_17.sql
psql -h localhost -p 5432 -d BuildEngine -U postgres -v ON_ERROR_STOP=1 -f internal/postgresql/Test-Update_15.sql
```

Verify `buildengine.v_schema_migration_status` and that the monitor
continues without errors. A successful DDL migration does not establish
that SMTP, digest preparation, or delivery is operational: verify those
stages independently. Repeat the checks against development and production
databases, and do not infer migration execution from the Git history.


## Update 18: consolidated StackBuilder notifications for new published versions

The authoritative SQL is maintained in
`BuildEngine-Server/internal/postgresql/Update_18.sql`, with a byte-identical
deployment copy under `admin/server-sql/Update_18.sql`.

The migration requires the verified and recorded Update 17 comparator and
preserves the Update 16 critical-CVE semantics. It introduces
`stack-versions-available`: one notification event per StackBuilder
project and polling observation when **new BuildEngine-published alternative
versions** become available for its directly or transitively referenced
libraries across all declared project releases. The source of a published
version is the completed Publish
state mirrored from the BuildEngine FSM, not the mere existence of a
catalog entry or a ZIP cache timestamp. Multiple new versions produce
a single event with `newPublishedVersions`. Concurrent selected/closure
changes remain a single `dependency-change` event carrying these alternatives.

The first scan after adding the `publishedVersions` field silently
initializes the comparison state; old publications are not replayed.
No database history, delivery state, recipients or StackBuilder XML
selection is modified by the migration.

From the Admin repository root, after stopping writers and verifying
that Update 17 has been applied:

```bat
psql -h localhost -p 5432 -d BuildEngine -U postgres -v ON_ERROR_STOP=1 -f admin/server-sql/Check-Migrations.sql
psql -h localhost -p 5432 -d BuildEngine -U postgres -v ON_ERROR_STOP=1 -f admin/server-sql/Update_18.sql
psql -h localhost -p 5432 -d BuildEngine -U postgres -v ON_ERROR_STOP=1 -f admin/server-sql/Test-Update_18.sql
```

The test is transaction-scoped and rolls back all synthetic observations.
Live database execution and BCC64X integration are **[not verified]**.
See the canonical Server migration guide for complete prerequisites.

