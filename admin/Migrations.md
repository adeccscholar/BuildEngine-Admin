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
