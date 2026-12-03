## Updated BuildEngine contract (10 November 2026)

**Declared configuration; no new test PASS.**

### Complete transitive dependencies

```mermaid
flowchart LR
   N0["glew 2.3.1"]
   N1["opengl 26.2.1"]
   N0 --> N1
```

Direkt: `opengl@26.2.1`

### Current configuration

- `-DCMAKE_TOOLCHAIN_FILE:FILEPATH={BuildFileDir}\cmake\toolchains\bcc64x-buildengine-cxx.cmake`
- `-DCMAKE_MAKE_PROGRAM:FILEPATH={Tool:ninja}`
- `-DGLEW_SOURCE_DIR:PATH={Workspace}`
- `-DOPENGL_LIBRARY:FILEPATH={DependencyRoot:opengl}\lib\Win64x\{Configuration}\opengl32.lib`
- `-DCMAKE_INSTALL_PREFIX:PATH={BuildRoot}\stage\packages\{LibraryId}\{LibraryVersion}\{Configuration}`
- `-DCMAKE_INSTALL_INCLUDEDIR:STRING=include`
- `-DCMAKE_INSTALL_LIBDIR:STRING=lib\Win64x\{Configuration}`
- `-DCMAKE_INSTALL_BINDIR:STRING=bin\Win64x\{Configuration}`
- `-DCMAKE_BUILD_TYPE:STRING=Release`
- `-DCMAKE_C_FLAGS_RELEASE:STRING=-O2 -DNDEBUG`
- `-DCMAKE_BUILD_TYPE:STRING=Debug`
- `-DCMAKE_C_FLAGS_DEBUG:STRING=-O0`

---

## Historical integration notes

# glew 2.3.1: BCC64X migration and integration record

[TOC|Content]

**Contract identity:** `glew@2.3.1` · **Category:** graphics · **Target:** RAD Studio 13 / native BCC64X / Windows x64.

**Evidence policy:** This document describes the version-specific, declared integration and the documented engineering decisions. A switch being present does not prove the corresponding upstream tests passed. Any result that is not backed by the FSM evidence or a maintained integration report is marked **[not verified]**.

## Purpose and integration strategy

Use the upstream GLEW sources with an Admin CMake build adapter suitable for BCC64X, and link explicitly against the managed Mesa/OpenGL package. Keep native OpenGL imports and the package export under BuildEngine control.

**Why this boundary matters:** Each producer is controlled by the Admin XML and consumed via installed or published artifacts. Build variants and dependencies are explicit rather than discovered opportunistically from the developer workstation. Library product form (shared/static/header-only) is separate from the mandatory dynamic BCC64X Windows runtime for executable and DLL consumers (`-tR`).

## Dependency decisions

- `opengl@26.2.1`

These are declared direct dependencies. Transitive runtime DLLs and package CMake imports must be resolved through the BuildEngine dependency graph; they are not evidence for linking arbitrary host copies.

## Product profile: what is enabled and what is not

The entries below are actual flags in `build-libraries.xml`, not a generic upstream capability list. **Enabled** means the declared setting requests the feature; **disabled** means this integration profile explicitly excludes it. BuildEngine variables such as `{TestsEnabled}` are runtime-resolved and must not be interpreted as unconditional ON/OFF.

### Enabled switches

No switches of this category are explicitly selected in the parsed build arguments.

### Deliberately disabled switches

No switches of this category are explicitly selected in the parsed build arguments.

### Other selected build features and external settings

| Contract switch | Value |
| --- | --- |
| `GLEW_SOURCE_DIR` | `{Workspace}` |
| `OPENGL_LIBRARY` | `{InstallRoot}\packages\opengl\26.2.1\lib\Win64x\{Configuration}\opengl32.lib` |


## Build architecture, variants and paths

**Selected build flow:** CMake/Ninja using BCC64X. **Declared variants:** Release, Debug. **State boundary:** Source acquisition and version-bound patches precede the build; install and publication consume completed variant artifacts.

**Representative compiler, installation and workflow arguments:**

- `-DCMAKE_TOOLCHAIN_FILE:FILEPATH={BuildFileDir}\cmake\toolchains\bcc64x-buildengine-cxx.cmake`
- `-DCMAKE_MAKE_PROGRAM:FILEPATH={Tool:ninja}`
- `-DCMAKE_INSTALL_PREFIX:PATH={BuildRoot}\stage\packages\{LibraryId}\{LibraryVersion}\{Configuration}`
- `-DCMAKE_INSTALL_INCLUDEDIR:STRING=include`
- `-DCMAKE_INSTALL_LIBDIR:STRING=lib\Win64x\{Configuration}`
- `-DCMAKE_INSTALL_BINDIR:STRING=bin\Win64x\{Configuration}`
- `-DCMAKE_BUILD_TYPE:STRING=Release`
- `-DCMAKE_C_FLAGS_RELEASE:STRING=-O2`
- `-DCMAKE_BUILD_TYPE:STRING=Debug`
- `-DCMAKE_C_FLAGS_DEBUG:STRING=-O0`

**Versioned source locations:**

- `https://github.com/nigels-com/glew/releases/download/glew-{LibraryVersion}/glew-{LibraryVersion}.zip`

**Declared extraction profiles:**

- `zip / glew-{LibraryVersion}`

**Package-path convention:** `{InstallRoot}/packages/glew/2.3.1/`; variant-specific binaries/import libraries generally use `lib/Win64x/{Configuration}` and `bin/Win64x/{Configuration}`, unless the actual per-library install contract specifies another layout. The XML is authoritative for each copied file; do not assume every package has all these directories.

## Difficulties, workarounds and unavoidable patches

**No active version-bound `.patch` file is referenced by this library's present XML.** That is a meaningful result: source changes must not be invented merely because porting was difficult. Additional Admin-side adapters, generated configuration or post-install repairs may still be used.


**Patch criterion:** A source or build-system patch is justified only when the selected upstream revision cannot satisfy this BCC64X contract by configuration or packaging alone. Version-bound patches must be checked against the exact source state and applied in their declared order. Packaging omissions and generic toolchain defects belong to their respective layers instead.

## Installation, publication and consumer responsibilities

**Explicit copy/repair destinations from the contract:**

- `{BuildRoot}\stage\packages\{LibraryId}\{LibraryVersion}\{Configuration}\bin\Win64x\{Configuration} -> {InstallRoot}\packages\{LibraryId}\{LibraryVersion}\bin\Win64x\{Configuration}`
- `{BuildRoot}\stage\packages\{LibraryId}\{LibraryVersion}\{Configuration}\lib\Win64x\{Configuration} -> {InstallRoot}\packages\{LibraryId}\{LibraryVersion}\lib\Win64x\{Configuration}`
- `{Workspace}\include\GL -> {InstallRoot}\packages\{LibraryId}\{LibraryVersion}\include\GL`
- `{Workspace}\LICENSE.txt -> {InstallRoot}\packages\{LibraryId}\{LibraryVersion}\LICENSE.txt`

**Declared smoke tests:**

- `consumer (Release, scope published; source smokes\glew\consumer)`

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

## Public header self-containment correction (20 November 2026)

The BCC64X consumer reported `unknown type name 'ptrdiff_t'` when `GL/glew.h` was included without a preparatory `stddef.h`. The previous GLEW smoke concealed the contract issue by using a private `-include stddef.h` compiler option. The updated GLEW producer now derives an installed public `glew.h` from the upstream source header, prepending `#include <stddef.h>`, without changing the upstream archive. The remaining official GLEW headers are installed unchanged.

The BuildEngine XML now copies the headers from the producer's installed Release stage, **not from the original workspace source**. This is essential: the old common install copy would otherwise overwrite the corrected public header. The GLEW consumer smoke no longer uses any forced header, so it tests `#include <GL/glew.h>` directly.

**[not verified]** Rebuild and reinstall GLEW 2.3.1, then rebuild the dependent ImGui backend and Navigation Reactor under BCC64X. No PASS is claimed before local FSM evidence.
