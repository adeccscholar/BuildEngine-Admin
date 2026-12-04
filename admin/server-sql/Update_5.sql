-- Update_5: independent library-level security assessment history
-- Requires all preceding schema migrations.
BEGIN;
-- Enforce the designated application owner even when applied by postgres.
-- The migration operator must be allowed to SET ROLE buildengine_user.
SET LOCAL ROLE buildengine_user;
CREATE TABLE buildengine.library_security_assessment (
  library_id bigint NOT NULL,
  version_no bigint NOT NULL,
  changed_at timestamptz NOT NULL,
  recorded_at timestamptz NOT NULL DEFAULT clock_timestamp(),
  reviewer text NOT NULL,
  kind text NOT NULL CHECK (kind IN ('review','demo')),
  attack_surface text NOT NULL,
  input_trust text NOT NULL CHECK (input_trust IN ('unknown','trusted','potentially-untrusted','untrusted')),
  exploitability text NOT NULL CHECK (exploitability IN ('unknown','not-established','conditional','plausible','demonstrated')),
  scope_description text NOT NULL,
  applicability_id integer NOT NULL REFERENCES buildengine.dom_applicability(value_id),
  exposure_id integer NOT NULL REFERENCES buildengine.dom_exposure(value_id),
  effective_risk_id integer NOT NULL REFERENCES buildengine.dom_effective_risk(value_id),
  decision_id integer NOT NULL REFERENCES buildengine.dom_decision(value_id),
  reason_id integer NOT NULL REFERENCES buildengine.dom_reason(value_id),
  publication_state_id integer NOT NULL REFERENCES buildengine.dom_publication_state(value_id),
  evaluated_contract_timestamp timestamptz NOT NULL,
  mitigations text NOT NULL DEFAULT '',
  evidence text NOT NULL,
  comment text NOT NULL DEFAULT '',
  PRIMARY KEY (library_id,version_no,changed_at),
  FOREIGN KEY (library_id,version_no) REFERENCES buildengine.library_version(library_id,version_no)
);
CREATE VIEW buildengine.v_library_security_assessment_current AS
SELECT DISTINCT ON (a.library_id,a.version_no) a.*,
       (a.evaluated_contract_timestamp IS DISTINCT FROM v.current_contract_timestamp) AS is_stale
FROM buildengine.library_security_assessment AS a
JOIN buildengine.library_version AS v ON v.library_id=a.library_id AND v.version_no=a.version_no
ORDER BY a.library_id,a.version_no,a.changed_at DESC;
REVOKE ALL ON buildengine.library_security_assessment,buildengine.v_library_security_assessment_current FROM PUBLIC;
GRANT SELECT ON buildengine.library_security_assessment,buildengine.v_library_security_assessment_current TO buildengine_reader;
COMMIT;
