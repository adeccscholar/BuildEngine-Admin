# libgav1 0.20.0: Native BuildEngine decoder package

[TOC|Content]

## Purpose and ownership

`libgav1@0.20.0` is an independently managed AV1 decoder package. The intended consumer chain is `skia@153 -> libavif@1.4.2 -> libgav1@0.20.0`. Skia also declares libgav1 directly as an FSM install dependency and for its variant-specific DLL runtime environment; it does not build its own libgav1 source.

This guide describes the **declared schema-17 contract**, not an independently verified build result. The earlier operator-confirmed 109/109 FSM result predates this codec integration.

## Source and version identity

- Upstream version: `v0.20.0`
- Source archive: `https://github.com/chromium-full-mirror/codecs_libgav1/archive/refs/tags/v0.20.0.tar.gz`
- Source root: `codecs_libgav1-0.20.0`
- Security source reference: `https://chromium.googlesource.com/codecs/libgav1/`, commit `c05bf9be660cf170d7c26bd06bb42b3322180e58`
- License contract: Apache-2.0; installed original `licenses/libgav1/LICENSE`

The source phase requires the upstream CMake project, install script, decoder header and license. Both patches are version-bound, checked with `git apply --check`, applied, and verified with `git apply --reverse --check`. The install-layout patch was corrected on 16 November 2026 to carry upstream context lines; the prior zero-context hunk failed under standard `git apply` even though the removed lines matched the upstream v0.20.0 file. No `--unidiff-zero` workaround is used.

## Native Windows build and installation

The library is configured with BuildEngine's `bcc64x-buildengine-cxx.cmake` toolchain, managed Ninja and CMake, and the variant-specific package directories. The declared settings are:

```text
-DBUILD_SHARED_LIBS:BOOL=ON
-DLIBGAV1_THREADPOOL_USE_STD_MUTEX:STRING=1
-DLIBGAV1_ENABLE_EXAMPLES:BOOL=OFF
-DLIBGAV1_ENABLE_TESTS:BOOL=OFF
-DCMAKE_INSTALL_INCLUDEDIR:STRING=include
-DCMAKE_INSTALL_LIBDIR:STRING=lib/Win64x/{Configuration}
-DCMAKE_INSTALL_BINDIR:STRING=bin/Win64x/{Configuration}
```

**16 November 2026, install-artifact correction:** The operator confirmed both native build variants PASS (66.8 seconds each), but both install gates failed because `libgav1_shared.lib` was absent in `lib/Win64x/{Configuration}`. The version-specific install patch now explicitly sets `OUTPUT_NAME`, `ARCHIVE_OUTPUT_NAME`, `IMPORT_PREFIX` and `IMPORT_SUFFIX` for the Windows shared target before its `install(TARGETS ...)` declaration. The library XML timestamp was advanced to trigger source re-preparation. The corrected patch passed local `git apply --check`, apply and reverse-check. The actual name, output and installed import library after a new BCC64X run remain **[not verified]**.

The two source patches are:

- `admin/patches/libgav1/0.20.0/bcc64x-winthreads.patch`: select the Windows worker-thread implementation under BCC64X/Win64.
- `admin/patches/libgav1/0.20.0/bcc64x-install-layout.patch`: install the shared library with separate `RUNTIME`, `LIBRARY`, and `ARCHIVE` destinations.

Required installed artifacts for both Release and Debug:

```text
include/gav1/decoder.h
lib/Win64x/{Configuration}/libgav1_shared.lib
bin/Win64x/{Configuration}/libgav1_shared.dll
licenses/libgav1/LICENSE
```

These are declared exact-path install gates, not observed target-machine artifacts. The package publishes headers, the import library, and the runtime DLL to the standard shared consumer tree.

## Consumer relationship and dependency diagram

```mermaid
flowchart LR
   skia["Skia 153"] --> avif["libavif 1.4.2"]
   skia -. "FSM install gate and runtime DLL path" .-> gav1["libgav1 0.20.0"]
   avif --> gav1
   avif --> aom["libaom 3.15.3: encode"]
   avif --> yuv["libyuv r1924: conversion"]
```

libavif declares `AVIF_CODEC_LIBGAV1=SYSTEM`, `AVIF_CODEC_AOM_DECODE=OFF`, `AVIF_CODEC_AOM_ENCODE=ON`, and `AVIF_LIBYUV=SYSTEM`. Its import path is resolved from `{DependencyRoot:libgav1}` with the current `{Configuration}`.

## Verification boundary

**Verified from the operator's 16 November 2026 FSM log:** libgav1 Release and Debug both built successfully. **[not verified]** Their new installed import libraries and DLLs, libavif's effective decoder target resolution, PE import tables, Windows loader closure, and an AVIF decoding consumer smoke still require machine evidence. A valid XML/SBOM dependency declaration alone does not prove an external DLL import.

No library-specific alternate compiler, hidden bundled fallback, or source rewriting during Build is part of this contract. Update this guide only from the current XML and concrete build evidence.

[Skia 153](/package/skia/153/migration) · [libavif 1.4.2](/package/libavif/1.4.2/migration) · [Library catalog](/manual/libraries.md)
