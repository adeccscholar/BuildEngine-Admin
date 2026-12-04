# BuildEngine-Admin – Technical Administration Data

**Status date:** November 16, 2026  
**Status:** active Schema-17 declarative contract for the Library-FSM architecture; 78 logical libraries and 113 version records declared

This directory contains the administration contracts that BuildEngine synchronizes and uses at runtime for tool provisioning, library builds, packaging, publishing, and small consumer smokes.

The `server-sql/` subdirectory is a deployment mirror of the authoritative
PostgreSQL scripts in `BuildEngine-Server/internal/postgresql/`. It is
synchronized recursively with the Admin repository but never executes SQL.
See [server-sql/README.md](server-sql/README.md) for copy and audit rules.

The normative library definition resides exclusively in:

```text
build-libraries.xml
```

Active libraries are not distributed across XML fragments.

## Current contract state

```text
build-libraries.xml : Schema 17
Library contracts   : 78 logical IDs / 113 version records (XML declaration count)
```

Declared logical IDs (78; older versions retained):

```text
abseil, ace, agg, bitmapplusplus, boost, brotli, bzip2, catch2, cmark-gfm, curl, dng-sdk, eigen,
expat, fast_float, freetype, glew, glslang, google-benchmark, googletest, graphite2, harfbuzz,
highway, icu, lcms2, leptonica, libaom, libarchive, libavif, libdeflate, libgav1, libjpeg-turbo,
libjxl, libpng, libpq, libpqxx, libtiff, libwebp, libxml2, libyuv, libzip, llvm-openmp,
lz4, mariadb-connector-c, nlohmann-json, onetbb, opencv, opengl, openjpeg, openssl, openxlsx,
pdfium, piex, podofo, poppler, pugixml, qpdf, raylib, sdl2, simdutf, skia, soil2, spirv-cross,
spirv-headers, spirv-tools, sqlite, tao, teckit, tesseract, vtk, vulkan-headers, vulkan-memory-allocator,
wil, win-iconv, wuffs, xerces-c, xz, zlib, zstd
```

Other central content:

```text
build-tools.xml    managed tool provisioning
smoke-tests.xml    transitional/compatibility file
schemas/           XSD contracts
cmake/             generic and library-specific CMake/toolchain adapters
patches/           version-bound source patches
programs/          technically justified special bridges
smokes/            small package-related consumer smokes
```

## Historical freeze evidence

The earlier 451/451 CURRENT run remains historical evidence for the pre-FSM architecture. It is not the current verification baseline and does not prove later FSM, documentation, extension, Publish or BZip2/libarchive changes.

## DXC native Windows build without DIA

For DXC 1.9.2609, the BCC64X build explicitly excludes the legacy DIA/PIX DIA interfaces: it does not discover Visual Studio's DIA SDK, compile `LLVMDxilDia`, link that target into `dxcompiler.dll`, register `CLSID_DxcDiaDataSource`, or expose the DIA-dependent PIX factory from `IDxcPdbUtils2`. Ordinary shader compilation, DXIL/SPIR-V output and the independent DXC PDB utilities remain in scope. The version-bound source patch is `admin/patches/dxc/1.9.2609/bcc64x-disable-dia.patch`. Native C++23 behavior tests and package smoke tests are still mandatory; the BCC64X result is **[not verified]** until the next real build.

## Core principle

BuildEngine keeps library knowledge out of the C++ core. XML describes libraries; C++ implements generic mechanisms.

Preferred flow:

```text
Upstream / source pin
-> download and hash/identity verification
-> extraction
-> optional version-bound patch
-> original build system
-> BCC64X build
-> tests / validation where meaningful
-> install
-> require gates
-> publish
-> package smoke
-> ready
```

## Generic technical actions

Currently used generic action types include:

```text
download
extract
copy
cmake
execute
require
target
```

Schema 16 permits optional graph metadata:

```text
id
dependsOn
```

Semantics:

- if `dependsOn` is absent, the historical serial predecessor relationship remains in effect,
- explicitly empty `dependsOn` means no local predecessor dependency,
- explicit dependencies currently reference previously defined technical actions through stable IDs.

Technical `id`/`dependsOn` graphs remain local to WorkItems. Fachliche progression and dependency barriers are owned by the Library-FSM, not by a global Action DAG.

## Extended copy semantics

Besides simple file/directory copies, `<copy>` supports generic packaging operations including:

- `recursive`,
- `overwrite`,
- include/exclude patterns,
- `flatten`,
- `cleanTarget`,
- `singleFile`.

This generic capability replaces the former ACE/TAO-specific Python packaging path.

## `<require>` and path kinds

Standalone `<require>` actions support:

```xml
<require path="..."/>
<require path="..." kind="file"/>
<require path="..." kind="directory"/>
<require path="..." kind="any"/>
```

`file` remains the compatible default. `directory` requires a real directory; `any` accepts any existing filesystem entry.

The nested `<extract><require path="..."/></extract>` remains file evidence for the extracted upstream artifact.

## Upstream, sources, and patches

Repository-managed compatibility patches are version-bound below:

```text
patches/<library>/<version>/
```

The flow remains:

```text
download upstream
-> verify identity
-> extract completely
-> reconstruct the complete effective file state after all earlier patches
-> create the complete desired target file
-> generate the unified diff mechanically
-> reapply and verify byte-identical target output
-> execute original build system
```

Source trees are regenerable artifacts. A temporary extraction tree must never become visible as a valid source tree.

## Native archive processing

The historical custom generic Python extraction path is no longer part of the active architecture. BuildEngine uses a private libarchive runtime with explicit in-process gzip, XZ and BZip2 filters. `.tar.bz2`, `.tbz2` and `.tbz` are accepted only when the BZip2 filter is in-process. The managed libarchive contract now consumes bzip2 1.0.8; the private runtime rebuild is still pending verification.

## Technically necessary special programs

`programs/opengl/meson_bootstrap.py` deliberately remains. It implements concrete Mesa/Meson/BCC64X compatibility requirements and is not general packaging logic.

The former ACE/TAO Python installer is no longer part of the active contract.

## Package and publish contract

Versioned producer packages reside below:

```text
install/packages/<id>/<version>/
```

Publish maps those packages into the shared consumer tree:

```text
install/Win64x
```

The versioned producer tree remains authoritative. Complete ownership/manifest separation of the shared consumer tree is follow-up work after the clean-room test.

## Small consumer smokes

`smokes/<library>/...` contains small package-acceptance tests. Their only purpose is to prove the published consumer contract:

```text
configure
-> compile
-> link
-> small runtime path
-> PASS
```

Complex multi-process, integration, and demo scenarios belong in `BuildEngine-Tests`.

The ACE/TAO smoke is already implemented as a small IDL/ORB/Naming path.

## Product form

For normal runtime libraries, Shared DLL + import library is the preferred product form where technically meaningful.

This product-form rule is independent of the compiler runtime rule: **all BCC64X Windows executables, DLLs and modules use the dynamic runtime (`-tR`) without exception. Static BCC64X runtime linkage is forbidden.** A library may still deliberately be a static archive (for example test infrastructure) while the final BCC64X executable consuming it remains dynamically linked to the BCC64X runtime.

## Incremental state

The library `timestamp` describes the revision of the effective logical contract and changes when that contract changes.

Persistent Current-State belongs to logical library scopes. Each successful scope records its own library timestamp plus the exact direct upstream completion identities required by that scope. Technical step markers, job IDs, fingerprints and runtime FSM states are not Current-State authority.

The historical 451/451 CURRENT run belongs to the pre-FSM baseline and must not be used as proof for the current contract.

## Current verification boundary

The old freeze rule has been superseded by the active Library-FSM implementation.

Verification remains staged. For the BZip2/libarchive transition the required sequence is:

1. build managed bzip2 1.0.8;
2. rebuild managed libarchive 3.8.9 with BZip2 enabled;
3. refresh the BuildEngine-private libarchive runtime;
4. rebuild/relink BuildEngine;
5. verify `[LIBARCHIVE] filter bzip2 : in-proc`;
6. restore the pinned Bash `.tar.bz2` tool contract.

A complete Clean-Room run remains a separate final evidence milestone.
