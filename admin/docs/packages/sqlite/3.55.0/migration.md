# sqlite 3.55.0: BCC64X migration and integration record

[TOC|Content]

**Contract identity:** `sqlite@3.55.0` · **Category:** database · **Target:** RAD Studio 13 / native BCC64X / Win64x.

**Status (10 December 2026):** source-level integration review; native source acquisition, archive extraction, build, install, upstream tests where enabled, consumer smokes and ready state **[not verified]**. No new native PASS evidence is claimed. The previous version `sqlite@3.54.1` remains unchanged and is not superseded.

## Source and reproducibility

- [Upstream source and release](https://www.sqlite.org/releaselog/3_55_0.html)
- [Official source archive](https://www.sqlite.org/2026/sqlite-autoconf-3550000.tar.gz)
- SHA-256: `1d9c4569215c99f8e8e1c4a8aa405a89105de45bb1ce010a6bfba9dfa74049e8`
- [Previous integration guide](/package/sqlite/3.54.1/migration)

Source requirements:

- `sqlite3.c`
- `sqlite3.h`
- `sqlite3ext.h`

## Dependencies and complete transitive closure

**Direct dependencies:** none.

```mermaid
flowchart LR
   N0["sqlite@3.55.0"]

```

Each logical library ID resolves to exactly one version in this closure. Existing external stacks and older library contracts are not modified by this registration.

## Build and migration decisions

Retain the existing direct BCC64X amalgamation build: SQLITE_THREADSAFE=1, exported SQLITE_API and dynamic runtime. No source patches or new dependencies. The official sqlite-autoconf-3550000.tar.gz distribution contains sqlite3.c, sqlite3.h and sqlite3ext.h, and has a published SHA-256; it replaces the previous amalgamation ZIP solely as the source transport. Do not execute the configure script or introduce Autotools into the build. Archive digest published at https://fossies.org/linux/misc/sqlite-autoconf-3550000.tar.gz/; upstream publishes SHA3-256 at https://www.sqlite.org/download.html.

The existing native BCC64X runtime, Win64x Debug/Release product form, dependency resolution, install/publish contracts and consumer validation are retained unless a version-local change is described above.

## Patches

No version-specific source patch is declared.

## Declared build arguments

- `-DSQLITE_SOURCE_DIR:PATH={Workspace}`
- `-DBCC64X_EXECUTABLE:FILEPATH={Tool:bcc64x}`
- `-DCMAKE_INSTALL_PREFIX:PATH={BuildRoot}\stage\packages\{LibraryId}\{LibraryVersion}\{Configuration}`
- `-DCMAKE_INSTALL_LIBDIR:STRING=lib\Win64x\{Configuration}`
- `-DCMAKE_INSTALL_BINDIR:STRING=bin\Win64x\{Configuration}`
- `-DCMAKE_BUILD_TYPE:STRING=Release`
- `-DCMAKE_BUILD_TYPE:STRING=Debug`

## Native validation

Run the version-specific BuildEngine lifecycle and inspect source, build, test/validation, installation, metadata, publish, documentation, consumer evidence and ready state. The source review is not a native build result.
