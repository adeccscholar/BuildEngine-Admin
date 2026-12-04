-- BuildEngine Update_18 regression test. Transaction is always rolled back.
-- Does not send SMTP mail, update real StackBuilder files, or persist events.
-- Requires Update_18 and the buildengine_user role.
BEGIN;
SET LOCAL ROLE buildengine_user;

DO $test$
DECLARE
   str_scope text:='Update18-SQL-Test-'||txid_current()::text||'.xml';
   str_subject text;
   js_base jsonb;
   js_versions jsonb;
   js_metadata jsonb;
   js_second jsonb;
   i_changed bigint;
   i_count bigint;
   str_legacy_scope text;
   str_legacy_subject text;
   js_legacy jsonb;
   str_added_scope text;
   str_added_subject text;
   js_added jsonb;
BEGIN
   str_subject:='stack:'||str_scope;
   js_base:=jsonb_build_object(
      'stack',str_scope,
      'selectedVersions','[{"library":"zlib","version":"1.4"}]'::jsonb,
      'closure','[{"library":"zlib","version":"1.4"}]'::jsonb,
      'availableVersions','[]'::jsonb,
      'publishedVersions','[]'::jsonb);
   i_changed:=buildengine.observe_notification_scope(
      'stackbuilder',str_scope,
      jsonb_build_array(jsonb_build_object('subject',str_subject,
         'severity','info','state',js_base)));
   IF i_changed<>0 THEN
      RAISE EXCEPTION 'Update_18: first scan must be a silent baseline';
   END IF;

   js_versions:=jsonb_set(js_base,'{publishedVersions}',
      '[{"library":"zlib","version":"1.5","publishedAt":"2026-12-01T10:00:00Z"},
        {"library":"zlib","version":"1.6","publishedAt":"2026-12-01T10:01:00Z"}]'::jsonb);
   i_changed:=buildengine.observe_notification_scope(
      'stackbuilder',str_scope,
      jsonb_build_array(jsonb_build_object('subject',str_subject,
         'severity','info','state',js_versions)));
   IF i_changed<>1 THEN
      RAISE EXCEPTION 'Update_18: two published versions must generate one event';
   END IF;
   SELECT count(*) INTO i_count
   FROM buildengine.notification_event AS e
   JOIN buildengine.notification_event_scope AS scope
      ON scope.event_id=e.event_id
   WHERE scope.scope_kind='stackbuilder'
      AND scope.scope_key=str_scope
      AND e.event_kind='stack-versions-available'
      AND jsonb_array_length(e.payload->'newPublishedVersions')=2;
   IF i_count<>1 THEN
      RAISE EXCEPTION 'Update_18: expected one event with two versions';
   END IF;

   js_metadata:=jsonb_set(js_versions,'{archive}',
      '{"status":"ready","fingerprint":"new"}'::jsonb);
   js_metadata:=jsonb_set(js_metadata,'{publishedVersions}',
      '[{"library":"zlib","version":"1.5","publishedAt":"2026-12-03T11:00:00Z"},
        {"library":"zlib","version":"1.6","publishedAt":"2026-12-03T11:01:00Z"}]'::jsonb);
   i_changed:=buildengine.observe_notification_scope(
      'stackbuilder',str_scope,
      jsonb_build_array(jsonb_build_object('subject',str_subject,
         'severity','info','state',js_metadata)));
   IF i_changed<>0 THEN
      RAISE EXCEPTION 'Update_18: metadata-only updates must remain silent';
   END IF;

   js_second:=jsonb_set(js_metadata,'{publishedVersions}',
      (js_metadata->'publishedVersions')||
         '[{"library":"zlib","version":"1.7","publishedAt":"2026-12-04T10:00:00Z"}]'::jsonb);
   i_changed:=buildengine.observe_notification_scope(
      'stackbuilder',str_scope,
      jsonb_build_array(jsonb_build_object('subject',str_subject,
         'severity','info','state',js_second)));
   IF i_changed<>1 THEN
      RAISE EXCEPTION 'Update_18: newly published third version missing';
   END IF;
   i_changed:=buildengine.observe_notification_scope(
      'stackbuilder',str_scope,
      jsonb_build_array(jsonb_build_object('subject',str_subject,
         'severity','info','state',js_second)));
   IF i_changed<>0 THEN
      RAISE EXCEPTION 'Update_18: repeated identical observation emitted an event';
   END IF;

   -- New availability and coordinate changes in one poll must not create
   -- two events. The dependency-change event includes the new alternatives.
   js_second:=jsonb_set(js_second,'{closure}',
      '[{"library":"zlib","version":"1.5"}]'::jsonb);
   js_second:=jsonb_set(js_second,'{publishedVersions}',
      (js_second->'publishedVersions')||
         '[{"library":"zlib","version":"1.8"}]'::jsonb);
   i_changed:=buildengine.observe_notification_scope(
      'stackbuilder',str_scope,
      jsonb_build_array(jsonb_build_object('subject',str_subject,
         'severity','info','state',js_second)));
   IF i_changed<>1 THEN
      RAISE EXCEPTION 'Update_18: simultaneous selection/publication must aggregate';
   END IF;
   SELECT count(*) INTO i_count
   FROM buildengine.notification_event AS e
   JOIN buildengine.notification_event_scope AS scope
      ON scope.event_id=e.event_id
   WHERE scope.scope_key=str_scope
      AND e.event_kind='dependency-change'
      AND jsonb_array_length(e.payload->'newPublishedVersions')=1;
   IF i_count<>1 THEN
      RAISE EXCEPTION 'Update_18: dependency change must retain new publication';
   END IF;

   -- Old Update_17 observations have no publishedVersions key. The first
   -- Update_18 scan must quietly seed that comparison; only the next
   -- publication may generate a newly-available event.
   str_legacy_scope:=str_scope||'-legacy.xml';
   str_legacy_subject:='stack:'||str_legacy_scope;
   js_legacy:=js_base-'publishedVersions';
   i_changed:=buildengine.observe_notification_scope(
      'stackbuilder',str_legacy_scope,
      jsonb_build_array(jsonb_build_object('subject',str_legacy_subject,
         'severity','info','state',js_legacy)));
   IF i_changed<>0 THEN
      RAISE EXCEPTION 'Update_18: legacy initial baseline emitted event';
   END IF;
   js_legacy:=jsonb_set(js_legacy,'{publishedVersions}',
      '[{"library":"zlib","version":"1.5"}]'::jsonb);
   i_changed:=buildengine.observe_notification_scope(
      'stackbuilder',str_legacy_scope,
      jsonb_build_array(jsonb_build_object('subject',str_legacy_subject,
         'severity','info','state',js_legacy)));
   IF i_changed<>0 THEN
      RAISE EXCEPTION 'Update_18: first post-migration scan replayed old versions';
   END IF;
   js_legacy:=jsonb_set(js_legacy,'{publishedVersions}',
      (js_legacy->'publishedVersions')||
         '[{"library":"zlib","version":"1.6"}]'::jsonb);
   i_changed:=buildengine.observe_notification_scope(
      'stackbuilder',str_legacy_scope,
      jsonb_build_array(jsonb_build_object('subject',str_legacy_subject,
         'severity','info','state',js_legacy)));
   IF i_changed<>1 THEN
      RAISE EXCEPTION 'Update_18: first subsequent new version was not observed';
   END IF;

   -- Adding a new release/library to a saved StackBuilder definition
   -- must NOT masquerade as a new BuildEngine publication.
   str_added_scope:=str_scope||'-added.xml';
   str_added_subject:='stack:'||str_added_scope;
   js_added:=js_base||jsonb_build_object(
      'monitoredVersions',js_base->'closure');
   i_changed:=buildengine.observe_notification_scope(
      'stackbuilder',str_added_scope,
      jsonb_build_array(jsonb_build_object('subject',str_added_subject,
         'severity','info','state',js_added)));
   IF i_changed<>0 THEN
      RAISE EXCEPTION 'Update_18: edit-only setup baseline unexpectedly emitted event';
   END IF;
   js_added:=jsonb_set(js_added,'{monitoredVersions}',
      (js_added->'monitoredVersions')||
         '[{"library":"libpng","version":"1.6.59"}]'::jsonb);
   js_added:=jsonb_set(js_added,'{publishedVersions}',
      '[{"library":"libpng","version":"1.6.60"}]'::jsonb);
   i_changed:=buildengine.observe_notification_scope(
      'stackbuilder',str_added_scope,
      jsonb_build_array(jsonb_build_object('subject',str_added_subject,
         'severity','info','state',js_added)));
   IF i_changed<>0 THEN
      RAISE EXCEPTION 'Update_18: added project library was treated as a BuildEngine publication';
   END IF;

   RAISE NOTICE 'Update_18 regression: baseline, legacy baseline, aggregation, metadata, idempotency, project edits, coalescing PASS; all changes roll back';
END;
$test$;

ROLLBACK;
