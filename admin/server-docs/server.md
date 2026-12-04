# BuildEngine Server

[TOC|Content]

## Navigation modes, legal footer and TeX rendering (4 December 2026)

The native server HTML shell provides three display modes for every page
rendered by BuildEngine-Common:

| Mode | Navigation behavior | Content behavior |
| --- | --- | --- |
| **Full** | Both menu rows remain visible; the Menu button can still collapse them | Standard dashboard/table width |
| **Compact** | Menu is collapsed behind the persistent hamburger button | Standard dashboard/table width |
| **Reading** | Menu is collapsed; a narrow toolbar preserves access to navigation | Narrower reading column; duplicate documentation hero is hidden |

Markdown documentation and news default to **Reading**, while dashboards and
data tables default to **Compact**. A layout selection is stored in the
browser's origin-local storage under `buildengine.ui.layout.v1`, not in
PostgreSQL and not in any server-side profile. If browser storage or
JavaScript is disabled, the complete navigation remains visible. The menu
uses a semantic button with `aria-expanded` and `aria-controls`, supports
Enter, Space and Escape, and returns keyboard focus when a menu closes.
A skip-to-content link is available to keyboard users. No tracking
requests or external CDNs are introduced.

All native HTML-rendered pages, the initial status fallback, browser error
pages, and direct static HTML documentation share one legal footer from
`SecurityHtmlRenderer::SharedFooter()`. The footer links resolve to the
first-party About This Site, Legal Notice and Privacy Policy pages. JSON
APIs and binary downloads are not HTML pages and remain unchanged.

### Markdown and MathJax regression contract

MathJax remains the existing locally managed **3.2.2** installation
served via `/js/mathjax/es5/tex-svg.js`. No new third-party JavaScript
library is required for the navigation or formula fix.

The MarkdownRenderer protects TeX expressions *before* passing Markdown
to cmark-gfm, so Markdown parsing cannot consume TeX backslashes, subscripts
or escaped delimiters. After Markdown conversion, the original expressions
are restored as HTML-escaped math text for the locally served MathJax runtime.
The supported notation is:

| Source notation | Meaning |
| --- | --- |
| `\(x^2 + \tau\)` | Inline math |
| `$x^2 + \tau$` | Inline math |
| `\[x^2 + \tau\]` | Display math |
| A standalone block delimited by `$$` | Multiline display math |

Fenced and inline code examples remain literal. Bare `\tau` outside
a supported mathematical delimiter is ordinary text and is **not**
automatically interpreted as a mathematical formula.

### Deployment acceptance checklist

- Confirm navigation modes on `/server/`, `/libraries/`, `/security/`,
  `/notifications/`, `/stackbuilder/`, `/news/` and `/manual/server.md`
- Confirm menu keyboard interaction, focus restoration, saved mode after
  reload and full navigation without JavaScript
- Confirm all browser HTML pages and generated HTML documents expose the
  shared About This Site, Legal Notice and Privacy Policy links
- Confirm inline and multiline TeX (`\tau`, subscript, superscript, aligned
  equations), as well as unchanged literal formula examples in code blocks
- Confirm `/js/mathjax/es5/tex-svg.js` responds locally and that no public
  CDN requests are emitted while browsing
- Confirm responsive navigation, browser zoom, and reduced-motion behavior

**Verification status:** the source changes have been committed; an actual
Windows BCC64X build, deployed asset check, W3C validation and browser-based
accessibility regression are still **[not verified]**.


## Server diagnostic log rotation (29 November 2026)

Both the server executable (`StartupLog()`, including scheduled CVE scans)
and the Common HTTP server (`ServerLog()`) use the exported
`WriteServerDiagnostic()` logging entry point and its single synchronized
session log file. Records are also sent to Windows debug output; console
output remains disabled for executable startup events in service mode. Instead of continuously appending
to `BuildEngineServer.startup.log`, it stores diagnostic files below the
`Logs` directory beside the server executable. This includes startup,
HTTP routing failures, access decisions and shutdown diagnostics emitted via
the same logger.

Each new server process starts a separate file. The filename includes the
local calendar date, startup time to milliseconds and Windows process ID:

```text
Logs/BuildEngineServer_2026-11-29_213041_152_pid-1234.log
```

A server process crossing local midnight opens a new file on its **next log
entry**. No timer, additional worker or separate service is needed.
Rotation and writes are synchronized by the existing mutex; the file remains
open and flushes after each message. Older log files are retained unchanged;
there is no automatic cleanup or retention period.

The directory is derived from the executable path and is created on demand.
If that directory is unavailable, console and Windows debugger output
continue; file logging can only succeed when the service identity has write
access to the executable-adjacent `Logs` directory. The previous
`BuildEngineServer.startup.log` remains untouched by this change.

**Verification:** Source committed; production BCC64X compilation, service
account filesystem permissions and day-boundary operation remain to be
validated on the target Windows server.

## Cooperative shutdown of CVE refresh and nonblocking log-file mutex

Server and CVE progress messages share one process-wide file logger. Console and
Windows debugger writes are outside its file mutex; file creation, rotation
and append/flush remain serialized. Existing daily and per-start filenames
and historical retention are unchanged.

Windows Service Control Manager stop requests propagate through the server
stop token into the CVE scanning worker. The scanner now checks cancellation
between libraries and CVE enrichment records. Provider JSON downloads via
libcurl have a transfer progress cancellation callback; NVD rate limits
and transient provider retry delays use stop-aware waits instead of
uninterruptible sleeps. Existing HTTP timeouts still bound transport failures
when no stop is requested. A cancelled scan does not publish an incomplete
final provider-enrichment result as a successful refresh.

This does not forcibly terminate a running PostgreSQL write, XML file read,
or an unrelated HTTP request handler. The scanner and logger shutdown behavior
must still be validated under the target BCC64X Windows service runtime.

## Current PostgreSQL control plane and privileged assessments (29 November 2026)

The November 29 operator log confirms the Windows production listener was started
on `10.1.1.2:8765`, four HTTP workers were ready, the PostgreSQL reader was
enabled and the separate assessment writer was initialized. Direct VPN client
`10.2.2.15` was admitted. These observations verify startup and authentication,
not a complete ZIP download or assessment POST.

The current server is PostgreSQL-backed for structured catalog, CVE and review
information, including the Dashboard and REST status projections. Generated
documentation and physical package ZIP payloads are still served from the
managed production filesystem. New assessment editors operate inside the
existing website under privileged network authorization; no second application
is deployed. All unrelated GET routes remain read-only.

The version-level assessment aggregates CVE decisions and independent library
security reviews. The most restrictive component determines the combined
red/yellow/green result. An incomplete scan, stale or high-risk CVE, or stale
library review cannot be cleared by a favourable review in another dimension.
The Dashboard and status page show SQL-derived counts, and the Dashboard
includes all version decisions in an expandable history-aware inventory.

**GET REST:** `/api/v1/assessments`, `/api/v1/assessments/summary`,
`/api/v1/status`, `/api/v1/security`, `/api/v1/risk/{library}/{version}`,
and the existing independent assessment history routes. The REST output
includes `cveStatus` and `libraryAssessment` components. Read-only GET
calls require no assessment write permission.

**Protected POST:** `/api/v1/assessment/{library}/{version}` and
`/api/v1/assessment/{library}/{version}/{cve}` require the assessment writer,
matching CIDR permission and same-origin JSON validation. Reader and writer
use independent PostgreSQL connections and explicitly configured roles.

Configuration additionally supports `serverAllowedHosts`,
`serverAssessmentsEnabled`, `serverAssessmentAllowedNetworks`,
`serverTrustForwardedClientIp`, `serverTrustedProxies`,
`serverPrivilegedDeniedNetworks`, and
`databaseWriterPasswordEnv`. The ordinary listener and privileges are
separate: `serverAllowedNetworks` may allow more clients than export
or assessment policies. Forwarded identity is considered only for an
explicitly trusted proxy, never from arbitrary inbound headers.

[Assessment configuration, status algorithm and API](https://github.com/adeccscholar/BuildEngine-Server/blob/main/docs/ASSESSMENT-EDITOR.md)
· [PostgreSQL design](/manual/postgresql-catalog.md)
· [29 November operational news](/news/2026-11-29/)

**Verification:** Current source integration, combined-status rendering and
REST extensions have not yet passed a fresh production BCC64X/regression run.
The sections below preserve earlier dated historical implementation states;
their older read-only/GET-only statements do not describe the newer
assessment-specific write routes.


**Current catalog, 17 November 2026:** Schema 17 declares **116 versioned library records across 81 logical IDs**. The 10 November historical snapshot comprised 95 records across 62 IDs, including 32 `supersededBy` entries. Build success evidence remains tied to its exact FSM and binary revision. [Full catalog](/manual/libraries.md) · [Change history](/news/).

**Status:** server contract reviewed 21 October 2026. The server is Common-based, but several extension/package details are still open implementation issues and are explicitly identified below.

BuildEngine Server is the read-only HTTP presentation and machine-interface layer for one BuildEngine production tree. It exposes the logical library catalog, package metadata, generated documentation, CycloneDX data, dependency/usage information, security results, package export, project documentation and a browser UI.

The server is **not** an independent state or repository authority.

The server's **primary purpose is the live, read-only visualization of the BuildEngine working environment**. It also serves existing HTML files and renders repository-managed Markdown documents with syntax highlighting, Mermaid diagrams, and MathJax where required by the document. Library and package data are read from the configured environment, while narrative documentation is prepared separately from project owner materials, architectural specifications, blog posts, development history, and repository revisions with AI editorial assistance. The shared footer links to [About This Site: Live BuildEngine View and Documentation Provenance](/manual/about-this-site.md), which explains this distinction and the verification rules.


## Passive internal HTTP server and in-memory cache (17 November 2026)

The server remains a **read-only GET-only HTTP service**. HTTPS certificates, external authentication, rate limiting and TLS termination belong to the trusted firewall or reverse proxy. The internal hop may remain HTTP on a private, explicitly bound interface. There is **no** application request telemetry, search history, or cookie tracking. Browser view/filter preferences use optional localStorage on the client only; they are never transmitted in requests.

### Deployment controls

The already supported `BuildEngine.xml` `<parameters>` attributes `serverAddress`, `serverName` and `serverPort` select a concrete local interface, expected Host identity and HTTP port. The following optional attributes provide the stricter deployment contract:

| Parameter | Default | Meaning |
| --- | --- | --- |
| `serverAllowedNetworks` | `127.0.0.1/32,::1/128` | Explicit comma-separated IPv4/IPv6 CIDR networks of allowed **direct TCP peers** |
| `serverWorkers` | `4` | Fixed worker pool (1–32) with bounded pending queue |
| `serverDownloadsEnabled` | `false` | Enable ZIP export endpoints (additional network authorization still applies) |
| `serverDownloadAllowedNetworks` | `127.0.0.1/32,::1/128` | Independent IPv4/IPv6 direct-peer CIDR allowlist for ZIP downloads; the general server allowlist must also permit the peer |
| `serverSecurityRefreshEnabled` | `true` when not explicitly set in the central configuration | Enable independently scheduled OSV/NVD/EPSS/KEV collection |
| `serverSecurityRefreshMinutes` | `1440` | Scan period, 15–10080 minutes |

Package ZIP downloads require both serverDownloadsEnabled and matching the independent serverDownloadAllowedNetworks list. The check uses the actual TCP peer address obtained from the accepted socket and ignores X-Forwarded-For. By default, only loopback clients are eligible even if ordinary pages are accessible from a wider network. Future mTLS identity authorization should be enforced separately from this network gate; it is not yet implemented.

When enabling a reverse proxy, allowlist the **proxy's internal source IP**, not arbitrary client addresses. `X-Forwarded-For` is **not trusted for access authorization**. The reverse proxy must enforce its own authentication and inbound access policies. Wildcard listener addresses remain prohibited. IPv4/IPv6 CIDR prefix `/0` is rejected.

The HTTP server uses a fixed, bounded worker pool, size-limited request headers and receive/send timeouts. Published overview HTML for Dashboard, Libraries, Packages, Security, Status, Tools and the local Security inventory is built in a background thread and atomically swapped as an immutable in-memory snapshot. The refresh worker fingerprints XML **content** and installed SBOM and documentation evidence every five seconds. Failed refreshes retain the previous complete overview until a coherent replacement is available; the server reports failures to the startup log.

Individual package and security details read BuildEngine package evidence and the **independent in-memory CVE snapshot only**. HTTP requests never trigger CVE provider queries or SQLite archive reads. The periodic security worker uses `SecurityMonitorService` to retrieve OSV, NVD, EPSS and CISA KEV data. It atomically publishes independent partial snapshots during the scan and the final result even when individual provider or enrichment calls fail. Only successful OSV responses mark a package as `scanned`; partial results do not imply complete coverage. No provider scan is started by an incoming HTTP request. Until persistent evidence is integrated, coverage after startup remains `not-scanned` until the security worker publishes results.

### Security, package and catalog presentation

XML timestamps are shown alongside the package coordinate across Dashboard/Libraries/Packages/Security. Package and Security overview tables have local-only name search, sortable Name/Category/XML timestamp and optional superseded hiding. The browser optionally remembers sorting, superseded hiding and library tile/list view through localStorage (not cookies). Search queries are not persisted. Security findings expand to reveal evidence details, known fixes and upstream links; compact columns show normalized Severity, CVSS, EPSS, Percentile, KEV and Fix. Absent CVSS/EPSS evidence remains unknown rather than being assigned zero.

The package ZIP export route exists only when explicitly enabled. The server must **not** expose the administrative filesystem as an unrestricted static web root. The shared physical-payload ownership caveat for extension ZIP exports remains a separate correctness constraint and is not solved merely by a download toggle.

This section records the implemented repository contract. Native BCC64X/server concurrency tests, proxy configuration and deployment approval are separate operational gates; no new performance metric is asserted here.

## Dependency closure display (15 November 2026)

The version detail page at `/library/{library}/{version}` and the installed package page at `/package/{library}/{version}` now expose three expandable component inventories: **Direct dependencies**, **Transitive dependencies**, and **Bundled components**. Direct package relationships are classified from the authoritative BuildEngine XML catalog. The complete external component closure and embedded third-party components are derived from the installed CycloneDX SBOM. The existing four-part summary of direct, transitive, bundled and overall components remains, and each list includes distinct library/version coordinates without double counting.

The direct and transitive entries link to versioned library detail pages. Bundled components are explicitly labeled as embedded and do not link to nonexistent BuildEngine package coordinates. The display reads existing repository data: it neither creates another dependency source of truth nor asserts that a newly registered library has been installed. Pages for uninstalled versions continue to show the configured direct relationships only, and must not fabricate an SBOM closure.

The normalized `/api/v1/library/{library}/{version}` JSON also exposes the `componentList[].relation` values `root`, `direct`, `transitive`, and `bundled`. These values correspond to the same categorization displayed in the HTML tables. All direct edges that have not yet been installed are visible only in the configuration section, not as existing SBOM components.

**Verification:** Changes to BuildEngine-Common have been committed. Deployment, BCC64X compilation and browser tests have not yet been performed in the production environment. The operator confirmed `libwebp@1.6.0` built successfully; the new Skia build was still in progress.

## Server-facing catalog update (10 November 2026)

The synchronized Schema-17 contract declares **95 library/version records across 62 logical IDs**. 32 version lines have a `supersededBy` successor; both a predecessor and a successor remain addressable where logically installed. The server must reflect the resolved catalog, not assume that a directory count, a previous 44-library figure, or a file's presence proves successful installation. Details: [full inventory](libraries.md).

The current `pdfium@2025.11.19` XML contract references Skia 153, ICU 79.1, FreeType 2.15.0, LittleCMS 2.20, zlib 1.4 and external Abseil 20260817.0. This is the **declared** dependency graph; binary verification must come from the latest build/smoke evidence. See [PDF workflow](pdf-processing.md).

The REST/browser layer remains **read-only** and must show provenance/status from package/machine evidence. The existing Common extension existence, ownership and ZIP export gaps described below remain explicitly **unverified**; this documentation refresh does not declare them fixed.

## Common/DLL is the leading repository view

A physical package directory is not sufficient to identify every logical library. Extensions may intentionally share a payload with their base library.

TAO is the reference case:

```text
logical library: tao 4.0.6
base:            ace 8.0.6
physical payload: install/packages/ace/8.0.6/
logical metadata: install/packages/ace/8.0.6/.buildengine/extensions/tao/4.0.6/
```

The server consumes `LibraryCatalog` and `BuildEngineRepository` from BuildEngine-Common.

```mermaid
flowchart TD
    XML[admin/build-libraries.xml] --> C[Common LibraryCatalog]
    C --> R[BuildEngineRepository]
    R --> API[REST /api/v1]
    R --> UI[Browser UI]
    R --> SEC[Security]
    R --> PKG[Package service]
```

Server-specific filesystem heuristics must not be added to compensate for a Common repository bug.

## One production tree

BuildEngine writes the production tree. Common interprets it. Server and Manager consume that interpretation.

```mermaid
flowchart LR
    A[Admin contracts] --> BE[BuildEngine]
    BE --> P[Production tree]
    P --> C[BuildEngine-Common]
    C --> S[Server]
    C --> M[Manager]
```

The server does not maintain a second persistent copy of package, SBOM, documentation or security state.

## Current Common audit status

The logical catalog infrastructure is present, but the 15 September repository audit found several active implementation gaps.

### Logical route existence

`BuildEngineRepository::LibraryExists()` and `VersionExists()` currently still test physical package directories.

That is incorrect for an extension that has no sibling `install/packages/<extension>/<version>` tree. Therefore an extension can be present in `/api/v1/libraries` yet an individual route may currently return an incorrect `404`.

**Required fix:** make existence checks catalog-based in Common and distinguish configured/logically known from installed/metadata-available.

### Installed state

Catalog list functions currently infer `installed` from the physical payload directory. For an extension, the base payload may already exist before the extension has actually completed its logical installation.

**Required fix:** define extension-aware logical installed evidence without creating a new competing Current-State system.

### Artifact evidence

The intended artifact contract includes relative path, size and SHA-256. Current Common `ArtifactManifest` still stores only path and size.

This means same-size content changes are not detected yet.

### Package export

`PackageExporter` currently iterates each logical component's physical `PackageRoot` recursively. When ACE and TAO share the same physical payload, this can duplicate or mislabel content in the ZIP.

**Required fix:** package export must consume the same central ownership/closure interpretation as Publish and future cleanup.

Until these fixes are implemented and verified, server documentation must not claim that all extension routes or shared-payload exports are fully correct.

## Transport and scope

Safe defaults:

```text
serverAddress="127.0.0.1"
serverName="localhost"
serverPort="8765"
```

The endpoint is configured in `BuildEngine.xml`.

`common::HttpServer` rejects unspecified and multicast bind addresses. Wildcard addresses such as `0.0.0.0` or `::` are therefore not valid listener configuration.

Only HTTP `GET` is part of the current server contract. The intended deployment is localhost or a protected internal network.

## Browser routes

Important routes include:

| Route | Purpose |
| --- | --- |
| `/server/` | Dashboard |
| `/status/` | Effective status |
| `/libraries/` | Logical library catalog |
| `/library/{library}/{version}/` | Library/version detail |
| `/pdf/{library}/{version}` | PDF documentation |
| `/packages/` | Package overview |
| `/package/{library}/{version}/` | Package detail/export |
| `/security/` | Security overview |
| `/security/{library}/{version}/` | Security detail |
| `/news/` | Chronological BuildEngine change history from `admin/server-docs/news/index.md` |
| `/news/YYYY-MM-DD/` | Datierter News-Eintrag `news-YYYY-MM-DD.md` |
| `/package/{library}/{version}/migration` | Version-specific configuration, integration notes and transitive Mermaid dependencies |
| `/manual/*.md` | Synchronized project/server documentation |
| `/index.html` | Generated central documentation index |

## StackBuilder version availability notifications (Update 18)

When BuildEngine has completed publication of new active library versions,
a StackBuilder project referencing those libraries directly or through its
dependency closure in any declared release may receive **one aggregated notification** listing every
newly available version detected in that observation. The recorded details
contain the currently used versions, newly published versions, and whether
the library is selected directly or only transitively.

Catalog additions without completed Publish evidence, unchanged archives and
metadata-only changes are not version availability triggers. A first
post-migration scan silently initializes the publication baseline.
Notifications do not automatically change the StackBuilder XML.
The notification page, consolidated email, PDF and Excel reports show the
same recorded alternatives. This feature requires SQL Update 18; the Server
never executes migrations automatically when distributing SQL files.

## PostgreSQL-backed server state

SQL schemas and migration files are developed in
`BuildEngine-Server/internal/postgresql/` and distributed through the
synchronized `admin/server-sql/` directory on the production server.
This ensures that the executable and deployment have access to the matching
script versions. **Synchronizing files does not execute migrations**;
install outstanding updates only after inspecting the connected database's
migration ledger on `/migrations`.

BuildEngine Server uses a PostgreSQL database named **BuildEngine** to persist
selected cache data, security findings and assessments. Persisted information is
used to restore server state at startup and to retain the history of changes
over time.

**Integration status:** PostgreSQL persistence and startup restoration are being
implemented; the currently deployed server still uses its in-memory CVE
snapshot. The database is not yet required for normal server operation.

## Active showcase version selectors and latest persisted evidence (19 November 2026)

Showcase manifests may declare a dependency with `"version": "active"`.
This is a symbolic selector, **not** a concrete library version and not
a lexicographic "latest" guess. In PostgreSQL catalog mode, the server
resolves it against exactly one `in_catalog` version without a current
`supersededBy` relationship. The showcase lists the resolved version
alongside the `active` designation and links to the concrete library page.
Existing `/library/{library}/active/` and
`/package/{library}/active/` links are also resolved by the server.
If the selection has no unique match, an explicit non-resolved response
is returned, rather than silently selecting a version.

The REST API publishes two independently meaningful classes of evidence:
the latest catalog synchronization and mirrored state observation, and
the current recorded CVE scan evidence. The database has **no persisted
BuildEngine process-execution run table**; the latest catalog sync must
not be mislabeled a completed process execution. A real process-run
history requires a separate explicit data contract and storage.

The PostgreSQL-specific endpoints are:

| Endpoint | Result |
| --- | --- |
| `GET /api/v1/runs/latest` | Latest `catalog_sync` record and most recently checked `library_scope_state` record, including status, times, counts, source and diagnostics; either item is `null` if no evidence exists |
| `GET /api/v1/security` | Current per-version persisted CVE counts, scan status, check time and diagnostic message; **direct findings**, not dependency-closure counts |
| `GET /api/v1/security/{library}/{version}` | Version-specific security analysis with direct/transitive components, known findings, scan coverage and current reviewed root-version assessment |
| `GET /api/v1/libraries/{library}/active` | The same version metadata response as for the resolved concrete version, when a unique active version exists |
| `GET /api/v1/libraries/{library}/{version}/states` | Persisted state-scope evidence for the exact library version |
| `GET /api/v1/cve/{CVE-ID}` | Full stored CVE record, provider rating history, affected versions and source details |
| `GET /api/v1/cve/{CVE-ID}/ratings` | Independent provider rating changes with stored observation time |
| `GET /api/v1/assessment/{library}/{version}/{CVE-ID}/history` | Chronological reviewed assessments for an exact library/version/CVE |

All these endpoints are GET-only and read persisted records. They do not
start a build or a provider scan. PostgreSQL-only paths return
`503 Service Unavailable` when PostgreSQL catalog mode is disabled
(where explicitly routed) or `404` for unavailable/unknown routes or
unresolved coordinates. No existing library, security or package API
route has been removed.

**Verification:** Implemented in source. Native BCC64X build,
PostgreSQL query execution and HTTP integration checks are
**not verified**.

## Machine API

The machine API is GET-only. The versioned namespace is `/api/v1`; responses are JSON except for the downloadable ZIP. The server performs no outbound provider requests for an incoming HTTP request. Invalid routes return 404 and non-GET requests are rejected with 405.

### Implemented endpoints

| Endpoint | Data returned |
| :--- | :--- |
| `GET /api/v1/status` | Application/API versions, API roots, bind, server name, port, worker count, download enablement, transport description. |
| `GET /api/v1/tools` | Production-root tool inventory. |
| `GET /api/v1/libraries` | `count` and `libraries[]`: logical library ID, name, version, category, description, XML timestamp, `supersededBy`, `licenseSignal`, installed/SBOM/documentation flags and optional extension relation. |
| `GET /api/v1/libraries/{library}` | `count` and `versions[]`: versions with names, categories, descriptions, XML timestamps, license signals, supersession, installed/SBOM/license-info/documentation flags. |
| `GET /api/v1/libraries/{library}/{version}` | Version metadata including `name`, `category`, `description`, `installed`, `timestamp`, `supersededBy`, `licenseSignal`, normalized CycloneDX root `component`, direct `dependencies[]`, `dependencyCount`, SBOM/license-info/documentation flags, CycloneDX version. |
| `GET /api/v1/libraries/{library}/{version}/dependencies` | Direct SBOM edges (`library`, `version`, `bundled`) and count, not a full closure. |
| `GET /api/v1/libraries/{library}/{version}/usage` | Reverse package consumers (`library`, `version`, `relation` = `direct` or `transitive`), count; currently computed by traversing other SBOM closures. |
| `GET /api/v1/libraries/{library}/{version}/findings` | Exact-package in-memory CVE observations: `queryStatus`, `findingCount`, `findings[]`, `providerMode` and `kevCatalogAvailable`; not the dependency closure. |
| `GET /api/v1/library/{library}/{version}` | Package closure and relation categories, count of direct, transitive and bundled components, package/SBOM/license-info paths, metadata fields, optional CycloneDX `dependencyGraph`. |
| `GET /api/v1/sbom/{library}/{version}` | The full published CycloneDX JSON, including any component, license, PURL, dependency, hash or external-reference evidence present in that document. |
| `GET /api/v1/risk/{library}/{version}` | Root and installed dependency-closure CVE findings; `findingCount`, `rootFindingCount`, `queriedComponents`, `components[]`, XML timestamp and assessment placeholder. |
| `GET /api/v1/package/{library}/{version}/download` | On-demand package-closure ZIP, only if downloads are enabled in the server configuration. |

The two similar package routes, `/libraries/{library}/{version}` and `/library/{library}/{version}`, have different payloads: the former describes the root component and direct edges; the latter describes the complete published component closure. These are existing contracts, not aliases.

### Nested payloads and semantics

The normalized `component` in a version detail includes `name`, `version`, `type`, `purl` and `bomRef`, plus optional `description`, `supplier`, `licenses`, `externalReferences` and `properties`.

The package-closure `componentList[]` records `library`, `version`, `relation` (`root`, `direct`, `transitive` or `bundled`), `bundled`, and `packageRoot` when not bundled. The package totals include `components`, `buildEngineDependencies`, `directDependencies`, `transitiveDependencies` and `bundledComponents`. Source-of-truth metadata is the logical catalog and installed CycloneDX evidence, not filesystem directory proximity.

Security `findings[]` records can include `id`, `primaryId`, `component`, `componentVersion`, `summary`, `details`, OSV `published` and `modified` timestamps, `providerSeverity`, `cvssSeverity`, `cvssVersion`, `cvssVector`, optional numeric `cvss`, `epss` and `percentile`, `kev`, `kevStatus`, `fixAvailable`, `fixedVersions[]` and `links[]`.

CVSS assessment now collects available scores from OSV, the published CVE.org record (CNA and ADP), and NVD. The displayed base score is the highest valid available CVSS score. Equal scores prefer the more recently updated source. The selected `cvssSource`, `cvssSelectedModified`, and all `cvssCandidates[]` (source, version, vector, base score, provider update time) are exposed in the findings JSON and expanded detail view. This conservative maximum is not a probability of exploitation and does not imply that scores from distinct CVSS versions are methodologically identical. German BSI advisories can supply further vulnerability context but are not automatically scored or attributed without an authoritative CVE-specific mapping.

The browser detail view interprets available CVSS 3.0, 3.1 and 4.0 base vectors in English. CVSS 4.0 uses Attack Requirements and distinct Vulnerable/Subsequent System impacts rather than the CVSS 3.x Scope metric. Recognized additional CVSS 4.0 metrics are interpreted when present. The vector remains source evidence: the interpretation neither modifies the reported score nor establishes vulnerability applicability to the current build. Missing, incomplete or unsupported vector formats are not assigned invented values. Missing numeric evidence is not a score of zero. The KEV status is `yes`, `no` or `unknown`; `kevCatalogAvailable=false` means that negative KEV conclusions cannot be trusted. `queryStatus=not-scanned` does **not** establish absence of vulnerabilities.

The `/risk` endpoint includes the root package and its dependency closure. Individual `/findings` is restricted to the queried package. Bundled components are reported separately. The `assessment` field currently reports `status=not-loaded` until the PostgreSQL-backed assessments integration becomes available.

### Missing first-class package data

| Area | Currently not provided as an independent, normalized REST contract |
| :--- | :--- |
| Build provenance | Verified upstream commit, source archive hash, applied patches, compiler/ABI and build variant, compile/link options, artifact inventory and fingerprints, reproducibility and tests per configuration. Some raw evidence may exist outside this API. |
| Licensing | Complete normalized license/notice texts and licensing assessment; existing data is `licenseSignal`, availability flags and raw CycloneDX licenses. |
| Security scan health | Last successful run timestamp, scan ID, per-provider failure diagnostics, complete coverage indicator, and CVE attribution confidence. Advisory identity and installed-version applicability are separate questions; a shared Git repository alone is insufficient. |
| Assessments | Persisted decisions and review histories are planned for PostgreSQL; they are not yet available through the REST API. |
| Dependency contracts | Unified view comparing configured-but-not-installed XML dependencies with installed CycloneDX edges, including discrepancies. |
| FSM and execution | BuildEngine lifecycle and state per library/variant, job/task history, build/test status and progress. `/status` describes the HTTP server, not the BuildEngine job scheduler. |

These are documented gaps, not values to guess. In particular, `findingCount=0` must not be interpreted as verified security clearance. The current extension route-validation and ownership-safe ZIP-export limitations remain separately documented below.

### API examples

```text
GET http://127.0.0.1:8765/api/v1/libraries/curl/8.21.0
GET http://127.0.0.1:8765/api/v1/library/curl/8.21.0
GET http://127.0.0.1:8765/api/v1/libraries/curl/8.21.0/dependencies
GET http://127.0.0.1:8765/api/v1/libraries/curl/8.21.0/findings
GET http://127.0.0.1:8765/api/v1/risk/curl/8.21.0
GET http://127.0.0.1:8765/api/v1/sbom/curl/8.21.0
```

The URLs demonstrate the route contract; they are not runtime test results. These endpoints are versioned read-only interfaces. Package identity and vulnerability applicability must always remain explicit.

## Current catalog breadth

The synchronized XML contract declares **95 versioned entries / 62 logical third-party library IDs** across compression, archives, security, networking, embedded/client-server databases, middleware, graphics, image codecs, testing, text/Unicode, XML and PDF/document processing.

Recent additions include the PostgreSQL client pair libpq/libpqxx and the document-processing branch win-iconv/libxml2/QPDF/PoDoFo/Poppler. The Server presents these from the same Common catalog and license/security metadata as every earlier library; it does not maintain a separate hard-coded roster.

## Dependency and usage data

Direct dependencies, closure and reverse usage are derived from logical CycloneDX/component relationships. Physical directory proximity does not create a dependency.

```mermaid
flowchart LR
    T[TAO 4.0.6] --> A[ACE 8.0.6]
    A --> O[OpenSSL]
    A --> X[Xerces-C]
    A --> Z[zlib]
```

## License traffic lights in the browser UI

The library catalog carries the `metadata/@licenseSignal` value through BuildEngine-Common into the live server presentation.

The same signal is rendered on the dynamic HTML views for:

- the library overview in tile and list mode;
- library/version pages;
- library detail pages;
- package overview and package detail pages;
- the security overview.

The browser uses the same semantic values as the admin contract:

- **Green** — normal proprietary integration with ordinary license/notice obligations;
- **Yellow** — explicit product-specific licensing/integration review required;
- **Red** — do not plan as an in-process proprietary dependency.

The license signal is independent of the security assessment traffic light. A library can be license-green while still having security findings, or license-red while having no known vulnerability.

The REST library representations also expose `licenseSignal` so Server, Manager and other clients consume the same Common interpretation.

## Security

Security views combine:

- logical component identity,
- CycloneDX data,
- provider findings,
- approved local BuildEngine assessments.

Security and package views must enumerate logical catalog entries rather than treating the physical `packages` directory as the catalog.

## Documentation rendering

The server renders/supplies:

- synchronized Markdown,
- Mermaid,
- syntax highlighting,
- MathJax where requested,
- generated Doxygen HTML,
- generated PDFs.

It does not decide Doxygen state or inputs. Documentation generation belongs to BuildEngine.

## Read-only boundary

```mermaid
flowchart TD
    BE[BuildEngine writes state/evidence] --> C[Common repository model]
    C --> S[Server reads/presents]
    S -. no build mutation .-> BE
```

Build execution, state transitions, installation and artifact inventory belong to BuildEngine. Shared interpretation belongs to Common.

## Development rule

When repository semantics change:

1. correct the Common model;
2. adapt shared services if necessary;
3. let Server/Manager follow the Common contract;
4. do not create application-local parsers or ownership heuristics.

## Verification status

The current Common/Server extension corrections are **not verified** until a later explicitly approved C++Builder/BCC64X build and server/API test is performed. No such run was started during this documentation cleanup.
