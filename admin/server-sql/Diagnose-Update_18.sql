-- Read-only preflight for an Update_18 integrity failure.
-- Never changes notification history, migration ledger or constraints.
SELECT current_database() AS database_name,current_user AS connected_role;
SELECT migration_no,migration_name,applied_at,evidence
FROM buildengine.schema_migration WHERE migration_no BETWEEN 16 AND 20
ORDER BY migration_no;
SELECT con.conname,con.convalidated,
       pg_get_constraintdef(con.oid) AS definition
FROM pg_constraint AS con
WHERE con.conrelid='buildengine.notification_event'::regclass
ORDER BY con.conname;
SELECT event_kind,count(*) AS events
FROM buildengine.notification_event
GROUP BY event_kind ORDER BY event_kind;
SELECT event_kind,count(*) AS incompatible_existing_events
FROM buildengine.notification_event
WHERE event_kind NOT IN (
   'cve-new','cve-reclassified','cve-resolved','library-version',
   'dependency-change','stack-release','stack-versions-available')
GROUP BY event_kind ORDER BY event_kind;
SELECT to_regprocedure('buildengine.stack_coordinates_changed(jsonb,jsonb)')
   AS required_stack_comparator,
       to_regprocedure('buildengine.observe_notification_scope(text,text,jsonb)')
   AS notification_observer;
