# StackBuilder: Packaging and Distributing the BuildEngine Third-Party Stack

[TOC|Content]

## Purpose

StackBuilder is a separate C++23 console application from the [BuildEngine repository](https://github.com/adeccscholar/BuildEngine/tree/main/StackBuilder). It packages a deliberately selected set of **already installed** libraries for distribution and future bootstrap use. It is not another builder: compilation, testing, installation and the corresponding finite-state-machine (FSM) evidence remain BuildEngine responsibilities.

The separation matters because the distributable stack must be reproducible, auditable, and independent of the workstation on which the packages were originally compiled. A package archive contains the selected installed files unchanged, together with machine-readable identity and integrity information.

```mermaid
flowchart TD
   A[BuildEngine XML and FSM] --> B[Build and test]
   B --> C[Versioned install/packages]
   D[StackPackages XML schema 2] --> E[StackBuilder]
   C --> E
   F[BuildEngine.xml root and installRoot] --> E
   E --> G[Versioned ZIPs]
   E --> H[Package and global lock files]
   E --> I[Distribution disclaimer]
   G --> J[Distribution or future bootstrap]
   H --> J
```

## Project-oriented StackBuilder management in the HTTP server (December 2026)

The BuildEngine HTTP server presents **one row per selection XML** in the
`/stackbuilder` overview. A selection is a project-specific distribution
contract; it is not itself a library build. The table shows project name,
responsible person or team, contact email, intended use, explicitly selected
package count, exact-version validity, successor proposals and prepared
archive status. With download authorization, a completed archive is offered
directly from the corresponding row. A selection can still be inspected
individually, including its transitive BuildEngine dependency closure.

### Optional project metadata

Schema-2 and schema-3 selections may carry a descriptive `<project>` element.
It is intentionally ignored by the standalone StackBuilder parser, but read by
the server's project overview. The fields are optional for older selections.

| Attribute | Purpose |
| --- | --- |
| `name` | Human-readable project identifier (the XML filename remains the stable selection key). |
| `responsible` | Accountable person or team, used for operational ownership. |
| `email` | Accountable project contact, displayed in the table and included in project-scoped notification subscriptions when central automatic sending is enabled. |
| `usage` | The consumer application or deployment purpose. |

For backward compatibility, the server also accepts root attributes
`project`, `responsible`, `email`, `usage` and the respective aliases
`name`, `owner`, `contactEmail`, `purpose`.
The structured child takes precedence. Values are escaped for HTML output.
Email checking is deliberately a basic syntax screen, not proof of ownership.

An **illustrative** version-pinned schema-3 project selection:

```xml
<?xml version="1.0" encoding="UTF-8"?>
<stackPackages schemaVersion="3" toolchain="bcc64x">
   <project name="Claims Service" responsible="Claims Integration Team"
            email="claims@example.invalid"
            usage="Internal integration and deployment stack"/>
   <releases default="2026.12">
      <release id="2026.12">
         <package name="fmt" version="12.1.0" release="2026.12"/>
      </release>
   </releases>
</stackPackages>
```

All names, addresses and versions in this example are illustrative. The
example is not evidence that these exact artifacts are installed.

### Updating a selection and rebuilding its complete stack

The protected StackBuilder page now accepts a reviewed replacement XML document
for an existing selection. The new route is:

`POST /api/v1/stackbuilder/selection/{name}.xml/update`

It uses the same package-download network allowlist, same-origin check, XML
size limit and bcc64x/schema validation as the create-only upload. Replacement
uses a temporary file and an atomic Windows `ReplaceFileW` operation. Once
published, the selection is queued for processing again. The existing
fingerprint-based preparation expands transitively required packages and
generates the full outer ZIP with global and per-package locks.

A change to the `version` attribute in a selection is an **explicit version
update** only after the replacement is submitted; a `supersededBy` recommendation
is never applied automatically. A selected package must actually exist in the
managed installation, with the specified package `release`. A changed version
does not imply that an older release label remains valid. The build/download
status reports failures if the replacement cannot be prepared.

A schema-3 selection can preserve historical release groups and move the
`releases/@default` pointer to a newly reviewed release. Existing package
coordinates and release labels are not rewritten in place by this route.
The server UI exposes the replacement file upload explicitly, with a
confirmation before applying it.

### Editing StackBuilder projects in the server

Users permitted to **edit security assessments** can also open a StackBuilder
selection at `/stackbuilder/<selection>.xml` and use the new project editor
directly in the browser. The editor exposes project name, responsible team,
owner email, purpose, project description, the default release, release ID and
description, and exact library selections. Explicit packages can be added,
changed and removed; each package retains its installed distribution
`release` alongside its upstream version. Derived transitive dependencies
are displayed separately and are not rewritten silently.

Every schema-3 `<release>` may carry a human-written description, while
its published **GitHub Release assets are derived exclusively from the
selected libraries and the resolved dependency closure**. For example:

```xml
<releases default="2026.12">
   <release id="2026.12" description="CVE-reviewed production stack">
      <package name="fmt" version="12.1.0"
               release="2026.12" description="Formatting runtime"/>
   </release>
</releases>
```

There is **no editable `<assets>` list** in StackBuilder selection XML.
StackBuilder produces the package archives. The global
`thirdparty.lock` and `thirdparty.lock.xml` give the authoritative
published archive filenames, byte sizes and SHA-256 hashes, including any
schema-3 archive suffix. Never infer the final asset filename from the
library/version coordinate alone.

For a human-readable release description, follow the existing
[DeckKernel release example](https://github.com/adeccscholar/DeckKernel/blob/main/Docs/releases/2026.09.26-1.md):
list the actual library/version/archive/size/description in tables and
provide integrity evidence from the locks. The readable release description
may be maintained separately, but must not contradict the generated locks.

The API routes `/api/v1/stackbuilder/selection/{name}/editor` (GET and POST)
are restricted to the same assessment-edit CIDRs and validated same-origin
requests. POST uses a revision token to reject concurrent modifications,
validates package/release coordinates, atomically replaces the reviewed XML,
and queues stack preparation only when the model changed. The previous
contact-only editor remains available and does **not** queue package
preparation. No automatic upstream-version substitution occurs.

Existing selected libraries can be upgraded deliberately in the browser:
the editor provides a library selector and a version selector populated
from the actual `admin/build-libraries.xml` catalog. Versions marked
`supersededBy` are indicated, but are never automatically replaced.
The server rejects a newly submitted coordinate that is not present in the
catalog. The installed package `release` identifier is editable separately
from the library's upstream version and is not guessed.

When an explicit library's `description` is empty, the editor populates
its editable text with the description from the **exact library/version**
catalog entry. An existing custom description is preserved. If the
library/version is changed and its description matches the old catalog text,
the editor adopts the new version's catalog description. Blank project or
release description fields retain a visible `Description` placeholder.


#### Lock-file inspection

The project detail page displays the **actual published** global integrity
locks `thirdparty.lock` and `thirdparty.lock.xml` from the last successful
StackBuilder ZIP. Views are read-only and available to authorized assessment
editors or package-download clients; the HTTP request never regenerates the
manifest. Per-package `metadata/package.lock` and
`metadata/package.lock.xml` remain inside their nested package archives and
can be retrieved through the managed stack ZIP download. This is not yet a
browser-level per-package lock viewer.

### Notification contacts and planned PDF/XLSX reports

A schema-2/3 document can contain a separate notification distribution list
alongside its accountable `<project email="..."/>` contact. The standalone
StackBuilder ignores this metadata; the BuildEngine server uses the list for
subscriptions to the **same StackBuilder source scope**. Example:

```xml
<project name="Claims Service" responsible="Claims Integration Team"
         email="owner@example.invalid" usage="Internal integration stack"/>
<notifications>
   <recipients>
      <recipient address="security@example.invalid"/>
      <recipient address="operations@example.invalid"/>
   </recipients>
</notifications>
```

The `<notifications>` block is a direct child of `<stackPackages>`. Its
`<recipients>` list is optional and permits several addresses (maximum 200).
The project owner's email remains separate and is included automatically.
The server validates additional addresses on selection upload/replacement
and synchronizes them into the PostgreSQL notification subscription table.
Duplicated recipients are rejected in the additional list, while the
recipient/event relationship is unique across multiple project subscriptions.

**New recipient enrollment never generates or replays source events.**
The CVE and StackBuilder monitors keep their own persistent baselines,
independent of all recipient changes. Adding an address only makes it
eligible for later source changes. The aggregate SMTP switch is defined
centrally by `BuildEngine.xml` as `<notifications enabled="true"/>`.
A selection-local `enabled`, `stackRebuilt`, or `criticalCve` attribute
is not currently used to control dispatch.

The server now has a read-only `/notifications/` page and
`GET /api/v1/notifications` endpoint listing event history and affected
monitor scopes, **without any recipient information**. The first successful
monitoring baseline creates no events.

PDF/XLSX attachment generation remains a future implementation step.
Do not place SMTP credentials in selection XML.

### Version checks and distribution generation

1. The server validates exact `name/version` coordinates against the common
   library catalog, then expands declared dependencies transitively.
   `supersededBy` produces **proposals**, never automatic substitutions.
2. A dedicated background scheduler checks selections periodically, and at
   most one `StackBuilder.exe` child process is active. It prepares output
   independently of a connected user's right to download.
3. For each job, the server keeps `original-selection.xml` and produces
   `resolved-selection.xml`. The latter adds every missing transitive
   coordinate to the active release with the clearly identified distribution
   release label `buildengine-transitive`. The unmodified standalone
   StackBuilder reads this derived selection and creates its standard per-package
   ZIPs, global locks and integrity evidence.
4. After confirming that the input fingerprint has not changed, the server
   packages the completed directory as a **single outer ZIP**. This includes
   the original and resolved XML, global locks, per-package ZIPs and disclaimer.
   Completed archives are published atomically under
   `<production-root>/cache/server/stacks/<selection-file>/<fingerprint>.zip`.
   The intermediate output directory is removed after successful packaging.
5. Cached outer ZIPs can be reused after a service restart when the current
   input fingerprint matches. A modified selection, BuildEngine configuration
   or managed package tree triggers regeneration; old output is not offered
   through the download endpoint.

The standalone StackBuilder still uses its own original package contract:
**dependency expansion happens in the server's generated selection**, not
inside the standalone executable. Existing `release` values for explicit
packages are preserved; generated dependency packages get the synthetic
`buildengine-transitive` label. This label is not an upstream release or
a statement about binary compatibility.

The fingerprint currently captures XML/configuration contents and declared
package paths, sizes and modification timestamps; it is a **cache invalidation
identity**, not a cryptographic integrity proof. The actual StackBuilder
package locks continue to contain file and archive SHA-256 digests.

### Library-package ZIP preparation

A separate **single background worker** prewarms exact active library-version
ZIPs from the shared `PackageExporter`. These are cached at
`<production-root>/cache/server/packages/<library>/<version>/` and reused
when their source fingerprint matches. New files are built under temporary
names and atomically published so HTTP workers do not compress packages or
truncate active downloads. The browser queries the package preparation state;
if an archive is not ready, the download action visibly reports preparation.

A manually requested project rebuild is queued immediately without scanning
package trees on the HTTP thread:

```text
POST /api/v1/stackbuilder/build/{selection-file}.xml
Content-Type: application/json
Origin: <same-origin>
Body: {}
```

The response is HTTP 202 with `accepted:true`, `status:"queued"` and
the `selection` name. The actual generated `jobId` becomes available via
`GET /api/v1/stackbuilder/job`. That endpoint also provides a
`projects` object containing each known selection's `status`, `error`
and `ready` flag. The browser uses **one status request** to update
all visible project rows and activates each stack ZIP download only when ready.
Its table supports local text filtering. A status query by itself never starts
a build or exposes a ZIP to an unauthorized client.

Large project inventories are revalidated in a bounded round-robin background
sweep. A direct download checks the requested project's actual source
fingerprint before returning its archive, so a stale archive is not served
merely because it was displayed as ready moments earlier.

The following HTTP requests are intentionally different:

```text
GET /api/v1/package/{library}/{version}/status
GET /api/v1/package/{library}/{version}/download
GET /api/v1/stackbuilder/selection/{file}.xml/status
GET /api/v1/stackbuilder/selection/{file}.xml/download
GET /api/v1/stackbuilder/job
```

All package and stack ZIP/status endpoints require the existing
`serverAllowPackageDownloads` switch and the configured allowed download
network, including the privileged deny-network checks. Preparation itself
does not bypass or grant access. A request made before an archive is ready
returns HTTP 202 and its current status, **not** a partial ZIP. The
project overview remains readable under the normal server access policy.

### Operations and verification limits

Archive preparation and process launching are performed off the HTTP
workers, but their final BCC64X/Windows service behavior, cancellation
latency, storage capacity and binary closure still require native acceptance
tests. The cache uses filesystem metadata for invalidation and should not be
misrepresented as a verified CycloneDX or binary-SBOM generator. Project
contacts are descriptive metadata, not an authenticated user database.

### Persistent cache refresh and shutdown contract (1 December 2026)

The server retains finished library ZIPs and completed project stack ZIPs in
`<production-root>/cache/server` between service restarts. A restart
reconstructs in-memory state, not the archives themselves. The library
producer rechecks the on-disk ZIP against its fingerprint sidecar and
reuses it when source metadata still agrees; the stack scheduler locates
the existing `<fingerprint>.zip` for each selection. Missing or changed
archives are rebuilt automatically.

The library preparation worker reloads the active library catalog
**every 60 seconds**, queuing newly added active versions. It also checks
four previously completed library ZIPs per idle ten-second interval,
using a rotating cursor so long-running services eventually revalidate
all known versions. The project scheduler checks up to eight selections
per ten-second sweep and compares selection XML, build configuration,
resolved dependency packages, and additional package subtrees. Each
download additionally validates the source identity before serving.

The service shutdown now **requests cancellation from every archive producer
before joining any producer thread**. This applies both to ordinary stop
and to exceptions escaping the HTTP loop. In-process libzip compression
uses the registered cancellation callback while writing ZIP entries;
both exporters check the stop token before publishing their final archive.
Incomplete `.building` archives are removed by an RAII cleanup guard.
For external StackBuilder.exe the server also requests the child-thread
stop so its Windows process cancellation is initiated without waiting
for other ZIP workers to finish. A completed, already published ZIP is
not deleted merely because the service shuts down.

**Acceptance evidence:** the changes describe the current C++ source
contract; native BCC64X builds and Windows console/service termination
tests during compression are still required. File-size/mtime-based
cache fingerprints are not cryptographic source integrity proofs.

## Exact-version transitive add-ons and dependency origins (4 December 2026)

A StackBuilder release has an explicit package list supplied by the
project owner. The BuildEngine Server resolves the complete dependency graph
against versioned catalog entries, without changing that owner-managed XML.

| Package class | Displayed | Required by | Archive entry |
| --- | --- | --- | --- |
| Explicitly selected | Main selection | Not applicable | Exactly once as the selected package |
| Additional transitive package | Addon (transitive) | Comma-separated direct parents and their exact versions | Exactly once in the resolved package closure |
| Explicitly selected and transitively required, same version | Main selection only | Not duplicated | Exactly one copy of the explicitly selected version |
| Same library required in different versions, regardless of origin | **Version conflict** | Diagnostic identifies the incompatible coordinates and requiring parent | **Archive rejected** |

An illustrative resolved package is:

```xml
<package name="openssl" version="3.5.9"
         release="buildengine-transitive"
         requiredBy="curl@8.23.0, libpqxx@8.0.2"/>
```

`requiredBy` contains the **immediate requiring libraries**, not the
whole chain of ancestors. Values are unique, sorted and separated by
comma plus space, for reproducible inspection. If two direct parents
independently require the same transitive coordinate, both are retained.

**Version conflicts are errors, never upgrade suggestions.** Conflicts
are checked before the server saves an edited project release, before it
generates an archive fingerprint, when materializing the resolved
selection and again at the packaging and installer boundaries. Older
catalog entries can still be displayed as voluntary successor proposals;
they do not authorize a silent replacement.

The server's StackBuilder detail table and the Windows Stack Package
Manager expose a `Required by` column. Server library and package pages
list only **additional** transitive dependencies under that category,
with the same provenance column. The metadata is preserved in
`thirdparty.lock.xml` and in event-based report snapshots when recorded;
both XLSX and PDF StackBuilder reports display the recorded origins.
The original editable project selection remains free of generated addons.

The server archive cache identity includes the resolved dependency origins,
so changing an immediate parent edge invalidates an outdated lock even
when the complete library/version set has not otherwise changed. The new
provenance-aware lock format is generated once and reused while unchanged.

## Requirements and ownership

StackBuilder uses the installed libraries in `<installRoot>/packages`, not the original source or build workspace. It does not download upstream releases, choose the newest version, automatically resolve transitive dependencies, start the BuildEngine FSM, or re-run smoke tests.

The implementation uses **pugixml** for XML parsing and lock-file generation, **libarchive** for ZIP archives with deflate compression and **OpenSSL libcrypto EVP** for SHA-256 hashing. The application uses the native Windows/BC C64X toolchain and standard C++23 facilities.

The authoritative implementation is in [Main.cpp](https://github.com/adeccscholar/BuildEngine/blob/main/StackBuilder/Main.cpp) and [StackBuilder.cpp](https://github.com/adeccscholar/BuildEngine/blob/main/StackBuilder/StackBuilder.cpp). The original project README contains an older description of the `buildRoot/ThirdParty` and schema-1 format; those parts no longer describe the current implementation.

## Inputs and command line

```text
StackBuilder --packages=<selection.xml> --output=<directory> [BuildEngine.xml]
StackBuilder --help
```

Both `--packages` and `--output` are required. If `BuildEngine.xml` is omitted, StackBuilder looks for it beside the executable.

The program reads the `<buildEngine>` configuration, resolves `parameters/@root` relative to the location of `BuildEngine.xml` if necessary, then resolves `parameters/@installRoot` relative to that production root. The package base is:

```text
<resolved installRoot>/
   packages/
      zlib/
         1.3.2/
            include/
            lib/
            bin/
            ...
      boost/
         1.92.0/
            ...
```

The package/version selection file must be an XML document with root `stackPackages` and `schemaVersion="2"`. Each selected `package` requires a non-empty `name`, `version` and `release`. `toolchain` defaults to `bcc64x` if absent. All coordinate elements must be safe filename components.

### Example: select exactly two installed packages

```xml
<?xml version="1.0" encoding="utf-8"?>
<stackPackages schemaVersion="2" toolchain="bcc64x">
   <package name="zlib" version="1.3.2" release="2026.10.18-1"/>
   <package name="boost" version="1.92.0" release="2026.10.18-1">
      <additional path="bcc64x-native-clang"/>
   </package>
</stackPackages>
```

These release identifiers are **illustrative distribution identifiers**, not automatically detected upstream versions. The optional `additional` entry selects another existing subtree under `<installRoot>/packages/<name>/`, next to the package's version directory. This example assumes that the selected Boost additional subtree actually exists; otherwise StackBuilder rejects the selection.

Do not list a transitive dependency unless it is intentionally part of the distribution: StackBuilder does not discover and include other packages on the user's behalf. Duplicate package name/version pairs and duplicate or unsafe additional paths are rejected.

### Example: invoke from a Windows command prompt

```cmd
StackBuilder.exe --packages=D:\distribution\StackPackages.xml --output=D:\distribution\bcc64x D:\local\embarcadero\test_v3\BuildEngine.xml
```

A successful run reports how many packages were produced and prints the path of each ZIP. It does **not** imply that the packages have passed new tests during the packaging run.

## Packaging steps and reproducibility

```mermaid
flowchart TD
   A[Parse BuildEngine.xml] --> B[Find installRoot/packages]
   B --> C[Validate schema-2 selection]
   C --> D[Inspect exact version directories]
   D --> E[Reject unsafe and overlapping entries]
   E --> F[Sort paths deterministically]
   F --> G[Write ZIP and hash each file]
   G --> H[Embed package locks and disclaimer]
   H --> I[Hash completed ZIP]
   I --> J[Write global text and XML locks]
```

For each selected package, StackBuilder scans the version directory and any declared additional directories. It accepts regular files and traverses directories. Symbolic links, unusual filesystem entries, overlapping file paths and collisions with reserved metadata names produce errors.

Files are sorted by their relative archive path. Archive entries use normalized timestamps (epoch zero), defined regular-file permissions and ZIP deflate compression. These measures reduce environment-dependent differences. Byte-for-byte reproducibility across all environments has not been independently established by this document.

SHA-256 is calculated while writing each source file to the archive; after the ZIP is closed, StackBuilder hashes the completed archive again.

## Output and lock-file contracts

```text
<output>/
   DISCLAIMER.md
   thirdparty.lock
   thirdparty.lock.xml
   packages/
      zlib-1.3.2-bcc64x.zip
      boost-1.92.0-bcc64x.zip
```

Each package ZIP contains the files selected from the installed library subtree and three generated entries:

```text
metadata/
   package.lock
   package.lock.xml
   BUILDENGINE-DISTRIBUTION-DISCLAIMER.md
```

The **package locks**, in text and XML schema-2 forms, record the package identity (`name`, `version`, `release`, `toolchain`) and the relative path, size and SHA-256 digest of every selected file.

The **global locks**, `thirdparty.lock` and `thirdparty.lock.xml`, record the toolchain, SHA-256 of the selection XML and, for each ZIP, its package identity, relative archive name, size and archive SHA-256. The text representation is deliberately simple enough to be parsed by a later minimal bootstrap program; the XML is intended for structured tooling.

**Important:** The ZIP filename contains `name-version-toolchain`, but not `release`. Two releases for the same package version and toolchain therefore produce the same ZIP filename within one output directory. Keep releases in separate output directories or establish an explicit replacement policy.

## Using a packaged stack

The intended Stage-0 bootstrap sequence is to obtain the global lock and archives from a trusted distribution, verify each ZIP's size and SHA-256 against the global lock, extract the archive safely, then verify its individual file hashes against `metadata/package.lock` before allowing the files into a project's include/library/runtime search paths.

This is the **planned consumer workflow**, not a claim that the current StackBuilder executable implements the bootstrap side. The current application **produces** packages and lock files; a separate bootstrap must consume and verify them.

For library consumers, ensure that the selected headers, Debug/Release binaries, imported dependencies and required runtime DLLs belong to the same compatible stack. In particular, **the managed Boost include directory must precede any other Boost installation** in the consumer's include-search order.

## Failure conditions and security

StackBuilder refuses missing configuration or selection files, an invalid schema, missing installed package directories, invalid package coordinates, unsupported symlinks or special entries, duplicate or overlapping source paths, missing additional directories and ZIP/digest write errors. It must not silently substitute another installed version.

All third-party licenses remain applicable. The distribution disclaimer explicitly disclaims a warranty and states that compilation or tests do not constitute certification or product-level approval. Packaging does not remove licensing, compatibility or security responsibilities.

## Related documentation

- [BuildEngine documentation contract](/manual/documentation.md): FSM-owned documentation production and rendering
- [Library migration records](/library-docs/): version-specific build strategies, patches, disabled features and consumer constraints
- [StackBuilder source and schema-2 selection example](https://github.com/adeccscholar/BuildEngine/tree/main/StackBuilder)
- [BuildEngine-Admin package documentation](https://github.com/adeccscholar/BuildEngine-Admin/tree/main/admin/docs/packages)

**Verification status:** The behavior documented above is derived from the current StackBuilder source and selection example. The Doc-Server route and this new Markdown document still require a runtime rendering test after synchronizing Admin.
