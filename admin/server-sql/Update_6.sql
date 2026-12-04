-- Update_6: repair ownership of the library-level assessment objects.
-- Run on the EXISTING BuildEngine database using the PostgreSQL administrator.
-- Do not run as buildengine_user: the migration must transfer objects
-- which may be owned by a different role.
-- Repeatable: changes only object ownership and the reader's SELECT grants.
-- Preserves all assessment rows, keys, timestamps and other table privileges.
BEGIN;

DO $verify$
BEGIN
   IF current_database() <> 'BuildEngine' THEN
      RAISE EXCEPTION 'Update_6 must run against database BuildEngine';
   END IF;
   IF to_regclass('buildengine.library_security_assessment') IS NULL OR
      to_regclass('buildengine.v_library_security_assessment_current') IS NULL THEN
      RAISE EXCEPTION 'Update_5 objects do not exist; apply Update_5 first';
   END IF;
   IF NOT EXISTS (
      SELECT 1 FROM pg_roles WHERE rolname='buildengine_user'
   ) OR NOT EXISTS (
      SELECT 1 FROM pg_roles WHERE rolname='buildengine_reader'
   ) THEN
      RAISE EXCEPTION 'BuildEngine writer/reader roles must already exist';
   END IF;
END
$verify$;

-- PostgreSQL checks ownership and the ability to transfer ownership.
-- Execute as an administrator allowed to alter both objects.
ALTER TABLE buildengine.library_security_assessment OWNER TO buildengine_user;
ALTER VIEW buildengine.v_library_security_assessment_current OWNER TO buildengine_user;

-- Subsequent privilege statements run under the actual owner. This also
-- validates that an administrator can SET ROLE to the application owner.
SET LOCAL ROLE buildengine_user;

REVOKE ALL ON buildengine.library_security_assessment,
   buildengine.v_library_security_assessment_current FROM PUBLIC;
GRANT USAGE ON SCHEMA buildengine TO buildengine_reader;
GRANT SELECT ON buildengine.library_security_assessment,
   buildengine.v_library_security_assessment_current TO buildengine_reader;
ALTER DEFAULT PRIVILEGES IN SCHEMA buildengine
   GRANT SELECT ON TABLES TO buildengine_reader;

COMMIT;

-- Verification query for the administrator:
-- SELECT n.nspname,c.relname,c.relkind,
--        pg_get_userbyid(c.relowner) AS owner
-- FROM pg_class AS c JOIN pg_namespace AS n ON n.oid=c.relnamespace
-- WHERE n.nspname='buildengine'
--   AND c.relname IN
--     ('library_security_assessment','v_library_security_assessment_current');
