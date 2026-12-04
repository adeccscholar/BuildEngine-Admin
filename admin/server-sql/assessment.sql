-- BuildEngine demonstrator: hypothetical attack surface assessments.
-- NOT VERIFIED. No entry is a security clearance or negative CVE finding.
-- Run after Update_5.sql. Matches all catalog versions of these library IDs.
-- Only currently declared versions are inserted. Existing records are not replaced.
BEGIN;
WITH examples(library_code,attack_surface,input_trust,exposure,scope_description,comment) AS (
 VALUES
   ('fmt','Formatting of untrusted strings','potentially-untrusted','runtime','Consumer-controlled format specifications and dynamic formatting','Test failures alone do not establish runtime exposure.'),
   ('openssl','TLS protocol, certificates and untrusted peer input','untrusted','runtime','Protocol handlers, certificate validation and deployed DLL closure','Verify actual TLS configuration, providers and reachable protocol versions.'),
   ('curl','Untrusted network responses and URL handling','untrusted','runtime','Outbound HTTP clients, redirects and TLS verification','Verify effective URL protocols and redirect restrictions.'),
   ('vtk','3D data readers, parsers and GPU display','potentially-untrusted','runtime','VTK input formats, external assets and GPU backend selection','Separate data parsing from rendering-only paths.'),
   ('opencv','Image/video decoding and external capture streams','potentially-untrusted','runtime','Enabled codecs and ingest paths','Only shipped enabled decoders contribute to release exposure.'),
   ('tesseract','OCR decoding and externally supplied image files','potentially-untrusted','runtime','Input parsing and transitive image libraries','Verify image provenance and decoder closure.'),
   ('dxc','Shader source and binary compiler inputs','potentially-untrusted','build-time-only','Shader compiler use in build tooling and interactive showcases','Build-time classification is provisional if compiler is shipped in a showcase.'),
   ('googletest','Test-only assertion and test runner code','trusted','test-only','Testing dependency not distributed in products','Test failures are quality evidence, not automatically product attack vectors.'),
   ('boost','Network protocol, parsers, serialization and process APIs','potentially-untrusted','runtime','Only enabled and actually shipped Boost components','Boost is modular; a blanket secure assertion is not valid.'),
   ('sqlite','SQL input and local database file parsing','potentially-untrusted','runtime','Database files and query parameter usage','Parameter binding and file provenance require consumer review.'),
   ('libarchive','Compressed archive and filesystem extraction input','untrusted','runtime','Supported in-process decompression filters and archive extraction','Audit archive path normalization, links and filter handling.'),
   ('zlib','Compression and decompression of attacker-supplied data','potentially-untrusted','runtime','Transitive decoder linkage and decompression limits','Evaluate consumer bounds, not only library version.'),
   ('libpng','PNG image decoding','potentially-untrusted','runtime','Externally supplied images and linked decoder','Decode paths may be reachable transitively.'),
   ('libjpeg-turbo','JPEG image decoding','potentially-untrusted','runtime','Externally supplied images and linked decoder','Decode paths may be reachable transitively.'),
   ('icu','Unicode transforms and locale data ingestion','potentially-untrusted','runtime','Actual shipped ICU features and data files','Distinguish build-time use from shipped runtime.'),
   ('pdfium','PDF parsing, JavaScript and rendering surfaces','untrusted','runtime','Enabled PDF features and rendered input','Feature configuration and upstream security patches require review.'),
   ('poppler','PDF content parsing and rendering','untrusted','runtime','Readers, enabled decoders, fonts and runtime dependencies','Verify embedded decoder closure and document trust.'),
   ('libxml2','XML parsing, entity and URL resolution','untrusted','runtime','Parser options, entity expansion and external resources','Verify settings for network and external entities.'),
   ('pugixml','XML input parsing','potentially-untrusted','runtime','External XML ingestion','Identify input source, entity policy and actual consumers.'),
   ('raylib','Graphics assets and interactive input','potentially-untrusted','runtime','Enabled asset loaders and third-party dependencies','Assess exported showcase rather than upstream tests.')
)
INSERT INTO buildengine.library_security_assessment
 (library_id,version_no,changed_at,reviewer,kind,attack_surface,input_trust,
  exploitability,scope_description,applicability_id,exposure_id,effective_risk_id,
  decision_id,reason_id,publication_state_id,evaluated_contract_timestamp,
  mitigations,evidence,comment)
SELECT v.library_id,v.version_no,TIMESTAMPTZ '2026-11-29 12:00:00+00',
 'BuildEngine demo, not reviewed','demo',e.attack_surface,e.input_trust,'unknown',
 e.scope_description,101,
 CASE e.exposure WHEN 'runtime' THEN 201 WHEN 'test-only' THEN 203 ELSE 202 END,
 306,407,511,601,v.current_contract_timestamp,
 'Not independently assessed',
 'DEMO ONLY / NOT VERIFIED. Generic attack surface hypothesis; check actual build artifacts and consumer paths.',
 e.comment
FROM examples AS e JOIN buildengine.library AS l ON l.library_code=e.library_code
 JOIN buildengine.library_version AS v ON v.library_id=l.library_id
 WHERE v.in_catalog
ON CONFLICT (library_id,version_no,changed_at) DO NOTHING;
COMMIT;
