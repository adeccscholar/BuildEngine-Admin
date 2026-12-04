# BuildEngine Configuration and Command Line

[TOC|Content]

## Server role and assessment configuration (29 November 2026)

The central `<parameters>` element now supports independent listener
and allowed HTTP Host identities through `serverAddress`, `serverName`,
`serverPort` and comma-separated `serverAllowedHosts`.

`serverDownloadsEnabled` and `serverDownloadAllowedNetworks` control
ZIP export separately from read access. `serverAssessmentsEnabled` and
`serverAssessmentAllowedNetworks` control the embedded browser editor.
`serverPrivilegedDeniedNetworks` overrides privileged CIDR permissions.
`serverTrustedProxies` and `serverTrustForwardedClientIp` optionally
permit validated forwarded client identities from explicitly trusted
reverse proxies; direct VPN access uses the observed TCP peer address.

The read-only PostgreSQL account remains `databaseReaderUser` with
`databasePasswordEnv`. Assessment writes and CVE refresh use
`databaseWriterUser`, optionally with distinct
`databaseWriterPasswordEnv`. Secrets remain environment-sourced in
password mode; `databaseAuth="integrated"` requires real PostgreSQL
Windows/SSPI role mappings. The writer is not a promotion of the reader
session. If assessment writer authentication or table permission checks
fail, the browser editor is disabled while the public read-only site
continues to operate.

For current routes and security semantics see
[server architecture](/manual/server.md) and the
[assessment implementation guide](https://github.com/adeccscholar/BuildEngine-Server/blob/main/docs/ASSESSMENT-EDITOR.md).

The historical November 10/October sections below describe earlier
deployment contracts and do not supersede this newer extension.


**Catalog snapshot, 10 November 2026:** Schema 17 declares **95 versioned library records across 62 logical IDs** and **32 `supersededBy` entries**. Execution evidence applies only to its exact FSM and binary revision. [Full catalog](/manual/libraries.md) · [Change history](/news/).

**Status:** configuration reviewed **21 October 2026**. The Library-FSM is active and `admin/build-libraries.xml` now declares schema version **17**.

BuildEngine combines one local machine/deployment configuration with synchronized administration contracts.

- `BuildEngine.xml` selects production root, concurrency, repository synchronization, feature switches and server endpoint.
- `admin/build-tools.xml` describes managed tools.
- `admin/build-libraries.xml` describes logical libraries, versions, dependencies and build contracts.
- `admin/build-documentation.xml` describes shared documentation policy and library/collection overrides.
- generated `tools.xml` / `machine-state.xml` are runtime evidence, not library knowledge.

Related documents:

- [BuildEngine architecture](buildengine.md)
- [Library contract](build-libraries.md)
- [Library extensions](library-extensions.md)
- [Documentation contract](documentation.md)
- [Server and REST interface](server.md)
- [Tool contract](build-tools.md)

## Optional PostgreSQL server catalog (November 2026)

The root `BuildEngine.xml` is read through the common
`BuildEngineConfiguration` by **both** the BuildEngine executable and the
BuildEngineDocServer. The XML build contract and the filesystem `.state`
timestamps remain authoritative. PostgreSQL is an optional, independently
reconstructible server cache and never authorizes FSM work.

All of these optional settings are attributes of the existing
`<parameters>` element (schema version 5):

| Attribute | Default | Purpose |
| --- | --- | --- |
| `databaseEnabled` | `false` | Disable all PostgreSQL operations unless explicitly enabled |
| `databaseRequired` | `false` | Make connection/cache failures fatal instead of using filesystem compatibility mode |
| `databaseHost` | `localhost` | Database server hostname |
| `databasePort` | `5432` | PostgreSQL TCP port |
| `databaseName` | `BuildEngine` | Target database |
| `databaseWriterUser` | `buildengine_user` | Writer and schema owner for the BuildEngine executable |
| `databaseReaderUser` | `buildengine_reader` | Read-only service identity for the HTTP server |
| `databaseAuth` | `integrated` | `integrated` for Windows SSPI, or `password` |
| `databasePasswordEnv` | none | Environment-variable name used only for password mode; no XML password |
| `databaseSslMode` | `prefer` | libpq SSL policy |
| `databaseGssEncMode` | `disable` | libpq GSS encryption policy |
| `databaseSchemaFile` | `admin/server-sql/BuildEngine-Legacy.sql` | Optional override of the synchronized Server SQL deployment mirror; resolved relative to the configured production root |

The default legacy compatibility SQL file is distributed at `admin/server-sql/BuildEngine-Legacy.sql` from the Server development repository alongside the canonical greenfield `BuildEngine.sql` and numbered migrations. Override `databaseSchemaFile` only if necessary. BuildEngine-Common maps the exact old relative paths `admin/buildengine.sql` and `admin/BuildEngine.sql`, as well as `admin/server-sql/buildengine.sql`, to their corresponding `admin/server-sql/` locations for backward compatibility; custom paths remain untouched. The
**database itself and both PostgreSQL login roles must already exist**;
the writer creates the `buildengine` schema and schema objects from the
baseline when missing, then imports the complete source XML. No bootstrap
depends on the versions of `libpq` and `libpqxx` built by the FSM:
application dependencies are supplied independently from `../ThirdParty`
and adecc headers from `../adecc`.

The full source SHA-256 is compared to the latest **completed** XML import.
Changing the source triggers a complete relational reconciliation of
libraries, versions and relationships, while filesystem state evidence is
rechecked on every run. Exact completion timestamps are mirrored only after
the authoritative `.state` write succeeds. Server JSON APIs for catalog,
versions, dependencies, usage, tools and scopes have a read-only PostgreSQL
adapter. HTML page rendering, independent CVE ingestion and security routes
have **not** yet been migrated.

**[not verified]** PostgreSQL first-run initialization, SSPI authentication
and end-to-end HTTP behavior still require live tests.
See the [PostgreSQL schema documentation](postgresql-catalog.md).

## October 2026 local configuration checklist

For the current catalog (**95 library versions / 62 IDs**), keep the
following boundaries separate:

| Area | Authoritative input | Not a replacement |
| --- | --- | --- |
| Machine and parallelism | local `BuildEngine.xml` | repository metadata |
| Tools | `admin/build-tools.xml` (27 tool IDs) | undeclared PATH changes |
| Library/variant/dependencies | Schema-17 `admin/build-libraries.xml` | package directory names |
| Documentation | `admin/build-documentation.xml` | per-library ad-hoc Doxygen scripts |
| Executed evidence | logical FSM state, logs, installed artifacts | XML-declared tests alone |
| Licenses and provenance | installed `LICENSE-INFO.txt` and `sbom.cdx.json` | raw source SBOM alone |

When configuring a standalone BCC64X CMake consumer (for example
`Test/PDFiumSDL2`), set **both** `CB_BDS` and `CB_BCC64X` as
environment variables in the *same cmd.exe session* before CMake
configure. `-DCB_BDS=...` alone does not satisfy the toolchain's
`ENV{CB_BDS}` requirement. Use a single physical command line per CMake
invocation, the exact toolchain file, Ninja and versioned package roots.

The latest BuildEngine runtime stager supports explicit
`EXCLUDE_DLLS` for a **named retired DLL**, including removal of a
stale copy from an incremental consumer output folder. The SDL2 viewer
excludes `third_party_abseil-cpp_absl.dll`; it still requires
`libabseil_dll.dll`. The package and executable import rules remain
separate from staging composition checks.

## Local `BuildEngine.xml`

Unless explicitly supplied, BuildEngine uses the configuration file next to the executable according to the current CLI contract.

Representative structure:

```xml
<buildEngine schemaVersion="5">
   <parameters
      companyName="adecc Systemhaus GmbH"
      rsvars="C:\Program Files (x86)\Embarcadero\Studio\37.0\bin\rsvars.bat"
      root="D:\local\embarcadero\test_v3"
      heartbeatSeconds="20"
      workers="4"
      queueLength="8"
      testJobs="4"
      serverLanguage="en"
      serverAddress="127.0.0.1"
      serverName="localhost"
      serverPort="8765"
      managerLanguage="en"
      WithTests="true"
      WithSmokeTests="true"
      WithDoc="true"
      WithDoxygen="true"
      WithLatex="true"
      configurations="All"
      buildTools="admin\build-tools.xml"
      toolsState="admin\tools.xml"
      machineState="admin\machine-state.xml"
      toolsRoot="tools"
      sourceRoot="src"
      buildRoot="build"
      installRoot="install"
      repositoriesRoot="repositories"
      logsRoot="logs\buildengine"/>

   <repository id="admin"
               url="https://github.com/adeccscholar/BuildEngine-Admin.git"
               branch="main"
               checkout="BuildEngine-Admin">
      <sync source="admin" target="admin"/>
   </repository>

   <build file="admin\build-libraries.xml"/>
</buildEngine>
```

Exact worker counts, local paths and endpoint values are deployment choices and not synchronized library knowledge.

## Important parameters

| Parameter | Meaning |
| --- | --- |
| `root` | central BuildEngine production root |
| `rsvars` | C++Builder environment initialization |
| `workers` | technical ProcessScheduler/worker limit for released jobs |
| `queueLength` | technical execution queue capacity |
| `testJobs` | parallelism supplied to supported test runners |
| `heartbeatSeconds` | heartbeat interval |
| `WithTests` | enable upstream/library tests |
| `WithSmokeTests` | enable consumer/package smoke tests |
| `WithDoc` | enable generated project/library information |
| `WithDoxygen` | enable generic Doxygen API documentation |
| `WithLatex` | local default for LaTeX/PDF; synchronized policy may override it |
| `configurations` | selected build variants, for example `All` |
| `serverAddress` | concrete bind interface, default `127.0.0.1` |
| `serverName` | accepted server/Host identity, default `localhost` |
| `serverPort` | TCP port, default `8765` |
| `buildTools` | synchronized managed-tool contract |
| `toolsState` | generated effective tool evidence |
| `machineState` | generated execution summary; not library Current-State authority |
| `sourceRoot` | source workspace |
| `buildRoot` | build/generated workspace |
| `installRoot` | package/payload root |
| `repositoriesRoot` | repository checkouts |
| `logsRoot` | BuildEngine logs |

## Local versus synchronized authority

```mermaid
flowchart TD
    L[BuildEngine.xml local machine/deployment] --> E[Effective run]
    A[Admin XML/XSD synchronized contracts] --> E
```

| Concern | Local | Admin contract |
| --- | ---: | ---: |
| Production root | yes | no |
| Server endpoint | yes | no |
| Worker/queue count | yes | no |
| Repository checkout locations | yes | repository content is synchronized |
| Tool definitions/versions | no | yes |
| Library identities/versions/build contracts | no | yes |
| Direct library dependencies / FSM requirements | no | yes |
| Documentation defaults/capability | local feature switch | project/library/module policy |
| Security identity | no | yes |

A local setting must not become hidden alternative library/build knowledge.

## Server endpoint

Example:

```xml
serverAddress="10.20.30.15"
serverName="buildengine.intern.example"
serverPort="8765"
```

`serverAddress` is intentionally one concrete interface. `common::HttpServer` rejects unspecified/multicast addresses such as `0.0.0.0` or `::`.

`serverName` is used for Host validation. Loopback remains the safe default. Non-loopback operation requires the intended protected network/firewall boundary.

The standalone Server reads the same `BuildEngine.xml`; invocation options such as `--root`, `--address`, `--name` and `--port` are one-run overrides, not a second persistent configuration store.

## Concurrency

The global invariant is:

$
N_{active} \leq N_{workers}
$

Technical WorkItems released by independent Library-FSMs can execute concurrently when their local dependencies and physical resources allow it. One outer BuildEngine worker may itself start internally parallel tools such as Ninja, CTest or Doxygen; the worker count is therefore not a CPU-count model.

Build, Test, Validation and Install are logical upper states. Selected variant scopes run in parallel below that upper state and share one exit barrier. The number of variants is not fixed.

There are no separate architectural worker pools for Build, Test or Documentation.

Shared mutable prerequisites are explicit. Example: one managed MiKTeX runtime preflight can initialize shared runtime state before independent document `texify` actions run.

## `admin/build-tools.xml`

Defines reproducible tools and browser assets. Tools can be discovered or provisioned through managed download/extract/generate/prepare/probe workflows.

MiKTeX is provisioned when effective documentation configuration requires LaTeX/PDF. Runtime package installation during individual `texify` calls remains disabled.

See [build-tools.md](build-tools.md).

## `admin/build-libraries.xml`

This is the primary declarative library contract.

A library can describe:

- metadata/licenses/security identity,
- source acquisition and validation,
- build arguments and variants,
- tests/validation,
- installation,
- publish/consumer view,
- smoke tests,
- extension relationships.

The library `timestamp` is the logical contract-change token used by persistent logical scope state.

Technical Actions inside these phases do not become independent persistent Current-State entries.

See [build-libraries.md](build-libraries.md).

## `admin/build-documentation.xml`

Defines shared documentation policy and overrides.

Effective settings can be inherited in this order:

```text
BuildEngine.xml feature/default
-> build-documentation.xml root/default
-> library override
-> collection module override
```

`WithDoxygen=false` is a hard local stop for Doxygen generation. `WithLatex` is a local default that synchronized policy may refine.

### One Doxygen run per logical scope

When LaTeX is effective, BuildEngine does not start a second Doxygen analysis. The same Doxygen invocation emits HTML and LaTeX; MiKTeX compiles `refman.tex` afterward.

### Collection libraries

`collection="true"` means the library is documented as one root scope plus one recursive scope per discovered first-level module.

The discovery source is the library's **logical public/install API view**, not a requirement that global consumer publish already succeeded.

Current logical topology:

```text
doxygen:root
doxygen:<module-1>
doxygen:<module-2>
...
```

There is no current logical `collection-prepare` scope and no separate logical module-PDF scope.

`--check` uses the same discovery/scope source and the same Library-FSM/orchestrator semantics as execution, but remains read-only and submits no technical library jobs.

See [documentation.md](documentation.md).

## Generated state/evidence files

### `admin/tools.xml`

Generated effective managed-tool state.

### `admin/machine-state.xml`

Generated broader execution/machine summary. It is **not** the persistent per-library Current-State authority.

### logical library state

Persistent logical scope state lives below:

```text
<ProductionRoot>/.buildengine/libraries/<library>/<version>/<safe-scope>.state
```

Current canonical content:

```text
timestamp=<library timestamp>
completedAt=<completion timestamp>
state=completed
```

Historical `upstream=` and `fingerprint=` lines can still be read for migration compatibility, but they are not current authority and are not written by new commits.

Normal library dependencies are runtime `satisfied / waiting / impossible` gates in the shared Library registry. Their completion timestamps do not age local consumer Evidence. The explicit exception is extension Source inheritance, where an extension shares the prepared base Source.

Fingerprints, command hashes, output files and technical Step markers are not Current-State authority.

## Commands

General form:

```text
BuildEngine [command] [options] [configuration-file]
BuildEngine --help
BuildEngine --version
```

### `--make`

Default incremental command. The declarative contract is compiled into Library-FSM definitions; current scopes transition without technical work and stale scopes release WorkItems for execution.

### `--build`

Forces selected logical work while keeping the same Library-FSM architecture. Old Evidence is not deleted before execution. A successful Scope atomically replaces its own Evidence; a failed forced build leaves the previous Evidence untouched, while the current run still ends failed.

With `--lib`, only the explicitly selected library is forced. Its Requirement closure remains governed by normal Evidence and runs only when its own state requires work.

### `--check`

Read-only evaluation through the same declarative definitions and Library-FSM/orchestrator semantics used by execution. It submits no technical library jobs and changes no persistent state. Dynamic collection documentation scopes use the same discovery as execution.

Examples after the active library IDs are confirmed from the current synchronized catalog:

```text
BuildEngine --check --lib=<library> --libversion=<version>
```

Do not hard-code historical combined IDs such as `ace-tao` into documentation when the active catalog uses separated logical components.

### `--show`

Displays effective configuration.

### `--monitor`

Synchronizes administration data and performs the configured security-monitoring workflow.

### `--parse`

Reserved/recognized according to the current CLI implementation; if not implemented by the current source, it must report that explicitly rather than silently performing another action.

## Selection

`--lib` / `--libversion` identify logical library coordinates and are case-sensitive.

For `--make` and `--build`, BuildEngine reduces the Library-FSM definition set to the selected library plus its transitive Requirement closure. The selected consumer therefore does not bypass dependencies and no second execution path is created.

`--config` selects variants before FSM compilation. `--tests` changes the same declarative contract; neither option creates a special scheduler path.

## BCC64X runtime configuration invariant

The synchronized CMake/BCC64X rules enforce dynamic compiler-runtime linkage for every Windows executable, shared library and module. `-tR` is mandatory; static BCC64X runtime linkage is rejected at configure time.

This is a project-wide invariant, not a per-library option. It prevents accidental ABI/allocator separation when C++ ownership crosses DLL boundaries.

## Current verification boundary

The historical static no-run gate from the 15 September repair phase has been superseded by the active Library-FSM implementation.

Verification remains staged: architecture changes are checked statically and with targeted BCC64X runs first; a complete Clean-Room run remains a separate evidence milestone.

The current BZip2/libarchive capability has its own explicit gate: the BuildEngine-private libarchive runtime must be rebuilt and must report `filter bzip2 : in-proc` before the hidden Bash `.tar.bz2` tool contract is restored.

## Validation checklist

- [ ] Production root is the intended central tree.
- [ ] Server endpoint matches the intended network boundary.
- [ ] Admin synchronization is configured.
- [ ] `build-libraries.xml` and `schemas/build-libraries.xsd` agree on the schema version.
- [ ] worker/queue/test parallelism is intentional.
- [ ] Library-FSM state and persistent logical scope state remain separate.
- [ ] technical ProcessJobs/Actions are not treated as library-state authority.
- [ ] tests/documentation feature switches are explicit.
- [ ] documentation inheritance/collection settings are intentional.
- [ ] generated `tools.xml`/`machine-state.xml` are not hand-authored library knowledge.
- [ ] physical package paths are not used as logical library identity.
- [ ] private libarchive capability banner matches the archive formats used by active tool contracts.
- [ ] contract and maintained Markdown pages are updated together.


## Console and heartbeat

Interactive output is intentionally grouped by semantic level:

```text
[FSM] activated ...
[HEARTBEAT] ... scheduler: running=... ready=... pending=...
[COMPLETED since last heartbeat]
...
```

The heartbeat shows current FSM totals, scheduler queue state and active technical actions. Short successful FSM scopes that start and finish between heartbeats are collected under `COMPLETED since last heartbeat` with their duration. Failures are printed immediately instead of waiting for the next heartbeat.

Successful technical substeps remain available in detailed logs without flooding the interactive console.
