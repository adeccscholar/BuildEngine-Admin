# SQL migration verification and registry

Run `admin/Check-Migrations.sql` as a read-only query on **each** database
(development and production). Check independently; source-control history
cannot establish the applied state of a database.

Updates 10 and 11 can be detected through installed function signatures and
the `previousClosure` marker. Such detection does **not** prove that the
specific migration files executed. Update 12 similarly cannot be proven
retroactively from source inspection. Do not mark historical versions as applied
without trusted SQL deployment records.

After manually checking prerequisites, run `admin/Update_13.sql`. It creates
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
The report files remain under the BuildEngine production StackBuilder reports
directory by immutable digest identifier. Automatic notification remains
controlled by `BuildEngine.xml` `notifications/@enabled`.

Remember that the registry cannot reconstruct whether Update_10 and Update_11
were originally executed or their original execution dates. The read-only
functional inspection is evidence of currently installed features only.

## Fresh database setup

The base `BuildEngine.sql` creates the core schema but does not itself
create a historical execution ledger. Install `Update_13.sql` and
`Update_14.sql` after the base schema on new databases as well, so the
registry and urgent notification functions are present. Do not insert
synthetic historical execution timestamps for the definitions embedded in
the base schema.
