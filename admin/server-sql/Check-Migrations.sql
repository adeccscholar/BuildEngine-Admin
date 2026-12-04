-- Read-only migration inventory. Safe before Update_13 is installed.
-- DETECTED means an expected function/semantic marker is visible, NOT proof
-- that the exact migration file ran. Unknown must never be treated as applied.
SELECT
   to_regprocedure('buildengine.observe_notification_scope(text,text,jsonb)') IS NOT NULL
      AS update_9_monitor_detected,
   to_regprocedure('buildengine.sync_notification_subscriptions(text,text,jsonb)') IS NOT NULL
      AND to_regprocedure('buildengine.claim_notification_digest()') IS NOT NULL
      AS update_10_dispatch_detected,
   position('previousClosure' IN COALESCE(pg_get_functiondef(
      to_regprocedure('buildengine.observe_notification_scope(text,text,jsonb)')),''))>0
      AS update_11_previous_closure_detected,
   to_regprocedure('buildengine.prepare_notification_digests(integer)') IS NOT NULL
      AS digest_function_present,
   to_regprocedure('buildengine.stack_coordinates_changed(jsonb,jsonb)') IS NOT NULL
      AS stack_coordinate_comparator_present,
   position('criticalTransition' IN COALESCE(pg_get_functiondef(
      to_regprocedure('buildengine.observe_notification_scope(text,text,jsonb)')),''))>0
      AS update_16_critical_transition_semantics_present,
   position('stack-versions-available' IN COALESCE(pg_get_functiondef(
      to_regprocedure('buildengine.observe_notification_scope(text,text,jsonb)')),''))>0
      AS update_18_published_version_notification_semantics_present;
SELECT CASE WHEN to_regclass('buildengine.schema_migration') IS NULL
   THEN 'NO_REGISTRY: historical migration execution cannot be proven'
   ELSE 'REGISTRY_AVAILABLE: inspect buildengine.v_schema_migration_status'
   END AS registry_status;
-- Once Update_13 has been applied:
-- SELECT * FROM buildengine.v_schema_migration_status ORDER BY migration_no;
