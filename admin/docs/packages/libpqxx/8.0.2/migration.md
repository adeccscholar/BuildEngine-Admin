## Updated BuildEngine contract (10 December 2026)

**Declared rebuild against libpq 18.7; native results [not verified].**

The latest released upstream version remains libpqxx 8.0.2. Upstream 8.1.0 is not a released tag at the time of this review. This explicitly requested rebuild changes the existing `libpqxx@8.0.2` extension coordinate from libpq 18.6 to libpq 18.7 and advances only its contract timestamp. No invented upstream version or separate product is introduced. The prior pinned source, BCC64X patch, C++23 DLL build and smoke settings are preserved.

### Complete transitive dependencies

```mermaid
flowchart LR
   N0["libpqxx@8.0.2"]
   N1["libpq@18.7"]
   N2["openssl@3.5.10"]
   N3["zlib@1.4"]
   N4["brotli@1.2.1"]
   N5["zstd@1.6.0"]
   N2 --> N3
   N2 --> N4
   N2 --> N5
   N1 --> N2
   N1 --> N3
   N0 -. extends .-> N1
```

**Direct extension:** `libpq@18.7`.

The catalog has no other library declaration depending on `libpqxx@8.0.2`. External StackBuilder files or archived lock files were not inspected and can still pin the earlier libpq/OpenSSL stack. Such a stack must be reconciled explicitly, not silently rewritten; the schema cannot represent two differently built packages with the identical upstream coordinate.

---

## Historical integration notes (previous libpq 18.6 contract)

## Updated BuildEngine contract (10 November 2026)

**Declared configuration; no new test PASS.**

### Complete transitive dependencies

```mermaid
flowchart LR
   N0["libpqxx 8.0.2"]
   N1["libpq 18.6"]
   N2["openssl 3.5.9"]
   N3["zlib 1.4"]
   N4["brotli 1.2.1"]
   N5["zstd 1.5.7"]
   N0 -.-> N1
   N1 --> N2
   N1 --> N3
   N2 --> N3
   N2 --> N4
   N2 --> N5
```

Direkt: `libpq@18.6`

### Current configuration

- `-DCMAKE_TOOLCHAIN_FILE:FILEPATH={BuildFileDir}\cmake\toolchains\bcc64x-buildengine-cxx.cmake`
- `-DCMAKE_MAKE_PROGRAM:FILEPATH={Tool:ninja}`
- `-DCMAKE_INSTALL_PREFIX:PATH={BuildRoot}\stage\packages\{LibraryId}\{LibraryVersion}\{Configuration}`
- `-DCMAKE_INSTALL_INCLUDEDIR:STRING=include`
- `-DBUILD_SHARED_LIBS:BOOL=ON`
- `-DBUILD_TEST:BOOL=OFF`
- `-DBUILD_EXAMPLES:BOOL=OFF`
- `-DBUILD_TOOLS:BOOL=OFF`
- `-DBUILD_DOC:BOOL=OFF`
- `-DCMAKE_CXX_STANDARD:STRING=23`
- `-DPostgreSQL_INCLUDE_DIR:PATH={DependencyRoot:libpq}\include`
- `-DPostgreSQL_LIBRARY:FILEPATH={DependencyRoot:libpq}\lib\Win64x\{Configuration}\libpq.lib`
- `-DCMAKE_BUILD_TYPE:STRING=Release`
- `-DCMAKE_CXX_FLAGS_RELEASE:STRING=-O2 -DNDEBUG`
- `-DCMAKE_INSTALL_LIBDIR:STRING=lib/Win64x/Release`
- `-DCMAKE_INSTALL_BINDIR:STRING=bin/Win64x/Release`
- `-DCMAKE_BUILD_TYPE:STRING=Debug`
- `-DCMAKE_CXX_FLAGS_DEBUG:STRING=-O0`
- `-DCMAKE_DEBUG_POSTFIX:STRING=d`
- `-DCMAKE_INSTALL_LIBDIR:STRING=lib/Win64x/Debug`
- `-DCMAKE_INSTALL_BINDIR:STRING=bin/Win64x/Debug`
- `-Dlibpqxx_DIR:PATH={ConsumerRoot}\lib\Win64x\{Configuration}\cmake\libpqxx`
- `-DPostgreSQL_INCLUDE_DIR:PATH={DependencyRoot:libpq}\include`
- `-DPostgreSQL_LIBRARY:FILEPATH={DependencyRoot:libpq}\lib\Win64x\Release\libpq.lib`

---

## Historical integration notes

# libpqxx 8.0.2: BCC64X migration and integration record

[TOC|Content]

**Contract identity:** `libpqxx@8.0.2` · **Category:** database · **Target:** RAD Studio 13 / native BCC64X / Windows x64.

**Evidence policy:** This document describes the version-specific, declared integration and the documented engineering decisions. A switch being present does not prove the corresponding upstream tests passed. Any result that is not backed by the FSM evidence or a maintained integration report is marked **[not verified]**.

## Purpose and integration strategy

Compile the libpqxx C++ adapter against the exact managed libpq package with C++23 and shared-library linkage. The BCC64X Windows export macro requires a version-specific fix; upstream examples and test programs are excluded from the deliverable profile.

**Why this boundary matters:** Each producer is controlled by the Admin XML and consumed via installed or published artifacts. Build variants and dependencies are explicit rather than discovered opportunistically from the developer workstation. Library product form (shared/static/header-only) is separate from the mandatory dynamic BCC64X Windows runtime for executable and DLL consumers (`-tR`).

## Dependency decisions

No direct BuildEngine library dependency is declared for this coordinate. This does **not** mean the generated binary uses no Windows system libraries or that its upstream bundled components are absent.

## Product profile: what is enabled and what is not

The entries below are actual flags in `build-libraries.xml`, not a generic upstream capability list. **Enabled** means the declared setting requests the feature; **disabled** means this integration profile explicitly excludes it. BuildEngine variables such as `{TestsEnabled}` are runtime-resolved and must not be interpreted as unconditional ON/OFF.

### Enabled switches

| Contract switch | Value |
| --- | --- |
| `BUILD_SHARED_LIBS` | `ON` |

### Deliberately disabled switches

| Contract switch | Value |
| --- | --- |
| `BUILD_TEST` | `OFF` |
| `BUILD_EXAMPLES` | `OFF` |
| `BUILD_TOOLS` | `OFF` |
| `BUILD_DOC` | `OFF` |

### Other selected build features and external settings

| Contract switch | Value |
| --- | --- |
| `PostgreSQL_INCLUDE_DIR` | `{InstallRoot}\packages\libpq\18.6\include` |
| `PostgreSQL_LIBRARY` | `{InstallRoot}\packages\libpq\18.6\lib\Win64x\{Configuration}\libpq.lib` |
| `libpqxx_DIR` | `{ConsumerRoot}\lib\Win64x\{Configuration}\cmake\libpqxx` |
| `PostgreSQL_LIBRARY` | `{InstallRoot}\packages\libpq\18.6\lib\Win64x\Release\libpq.lib` |


## Build architecture, variants and paths

**Selected build flow:** CMake/Ninja using BCC64X. **Declared variants:** Release, Debug. **State boundary:** Source acquisition and version-bound patches precede the build; install and publication consume completed variant artifacts.

**Representative compiler, installation and workflow arguments:**

- `-DCMAKE_TOOLCHAIN_FILE:FILEPATH={BuildFileDir}\cmake\toolchains\bcc64x-buildengine-cxx.cmake`
- `-DCMAKE_MAKE_PROGRAM:FILEPATH={Tool:ninja}`
- `-DCMAKE_INSTALL_PREFIX:PATH={BuildRoot}\stage\packages\{LibraryId}\{LibraryVersion}\{Configuration}`
- `-DCMAKE_INSTALL_INCLUDEDIR:STRING=include`
- `-DCMAKE_CXX_STANDARD:STRING=23`
- `-DCMAKE_BUILD_TYPE:STRING=Release`
- `-DCMAKE_CXX_FLAGS_RELEASE:STRING=-O2`
- `-DCMAKE_INSTALL_LIBDIR:STRING=lib/Win64x/Release`
- `-DCMAKE_INSTALL_BINDIR:STRING=bin/Win64x/Release`
- `-DCMAKE_BUILD_TYPE:STRING=Debug`
- `-DCMAKE_CXX_FLAGS_DEBUG:STRING=-O0`
- `-DCMAKE_DEBUG_POSTFIX:STRING=d`
- `-DCMAKE_INSTALL_LIBDIR:STRING=lib/Win64x/Debug`
- `-DCMAKE_INSTALL_BINDIR:STRING=bin/Win64x/Debug`

**Versioned source locations:**

- `https://github.com/jtv/libpqxx/archive/refs/tags/{LibraryVersion}.tar.gz`

**Declared extraction profiles:**

- `libarchive / libpqxx-{LibraryVersion}`

**Package-path convention:** `{InstallRoot}/packages/libpqxx/8.0.2/`; variant-specific binaries/import libraries generally use `lib/Win64x/{Configuration}` and `bin/Win64x/{Configuration}`, unless the actual per-library install contract specifies another layout. The XML is authoritative for each copied file; do not assume every package has all these directories.

## Difficulties, workarounds and unavoidable patches

| Version-bound patch | Problem and justification |
| --- | --- |
| `admin/patches/libpqxx/8.0.2/bcc64x-empty-declspec.patch` | Repair a Windows DLL import/export declaration that expands incompatibly for this BCC64X compile mode. |

### Declarative repairs and preparation actions

- `empty-declspec-patch-check`
- `empty-declspec-patch-apply`

These steps are owned by the XML-driven FSM, not by a separately invoked ad hoc build script. The presence of an action is not a license to run it concurrently from Debug and Release if it changes shared source.

**Patch criterion:** A source or build-system patch is justified only when the selected upstream revision cannot satisfy this BCC64X contract by configuration or packaging alone. Version-bound patches must be checked against the exact source state and applied in their declared order. Packaging omissions and generic toolchain defects belong to their respective layers instead.

## Installation, publication and consumer responsibilities

**Explicit copy/repair destinations from the contract:**

- `{BuildRoot}\stage\packages\{LibraryId}\{LibraryVersion}\{Configuration}\bin\Win64x\{Configuration} -> {InstallRoot}\packages\{LibraryId}\{LibraryVersion}\bin\Win64x\{Configuration}`
- `{BuildRoot}\stage\packages\{LibraryId}\{LibraryVersion}\{Configuration}\lib\Win64x\{Configuration} -> {InstallRoot}\packages\{LibraryId}\{LibraryVersion}\lib\Win64x\{Configuration}`
- `{BuildRoot}\stage\packages\{LibraryId}\{LibraryVersion}\Release\include -> {InstallRoot}\packages\{LibraryId}\{LibraryVersion}\include`
- `{Workspace}\COPYING -> {InstallRoot}\packages\{LibraryId}\{LibraryVersion}\COPYING`

**Declared smoke tests:**

- `consumer (Release, scope published; source smokes\libpqxx\consumer)`

**Selected environment inputs:**

- `CB_BCC64X={Tool:bcc64x}`
- `CB_BDS={BDS}`

**Consumer rule:** Use the actual package export/target when present and the matching Debug/Release artifact and transitive dependency closure. An installed archive or DLL alone does not prove the installed application links, loads and releases resources correctly.

## Verification and evidence boundaries

The contract includes one or more upstream tests, validation actions or consumer smokes. Their mere declaration does not establish a successful execution; use the FSM state evidence and process logs for the specific version and configuration.

**Gate checklist:** source pin/extract → ordered checked patches → BCC64X compile/link → installed headers and exact artifacts → configured test suite → external installed-package consumer → metadata/SBOM → documentation and ready state. A project-specific stage may be absent from the current contract; report it as a coverage gap rather than synthesizing a PASS.

## Maintenance and authoritative records

1. Confirm this version's active switches, source revisions and patch sequence against `admin/build-libraries.xml` before any upgrade.
2. For a version upgrade, rebase each necessary patch against the correct preceding source state; verify the complete resulting file and rerun the installed consumer.
3. Record any new failure as a specific compiler, test, packaging, ABI or runtime issue. Fix it at the owning layer and update this migration record with cause, decision and evidence.
4. Treat pending or unavailable local logs as **[not verified]**, not as historical success.

**Primary sources:** `admin/build-libraries.xml`; active version-bound patches in `admin/patches/`; `admin/server-docs/libraries.md`; `docs/bcc64x-library-integration-findings.md`. The present contract is the authority if a broad historical overview discusses an older release.
