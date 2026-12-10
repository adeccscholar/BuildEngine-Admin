# expat 2.11.0: BCC64X migration and integration record

[TOC|Content]

**Contract identity:** `expat@2.11.0` · **Category:** data · **Target:** RAD Studio 13 / native BCC64X / Win64x.

**Status (10 December 2026):** source-level integration review; native build, archive extraction, upstream test, installation, ABI and consumer smoke results **[not verified]**. No PASS evidence is claimed. This coordinate is added alongside `expat@2.10.0`, whose declaration and dependencies remain unchanged.

## Source and reproducibility

- [Upstream source tree](https://github.com/libexpat/libexpat/tree/R_2_11_0/expat)
- [Official source archive](https://github.com/libexpat/libexpat/releases/download/R_2_11_0/expat-2.11.0.tar.xz)
- SHA-256: `61e7614b602201c28a189dafee78f5bceaee192bbde46a930752ff09cf5542fa`
- [Previous integration guide](/package/expat/2.10.0/migration)

The declared archive extraction root and the following source gates are checked by BuildEngine. Source file positions were inspected in the tagged upstream repository; archive bytes were not downloaded in the review environment.

- `CMakeLists.txt`
- `COPYING`
- `lib\expat.h`
- `tests\runtests.c`
- `xmlwf\xmlwf.c`

## Dependencies

**Direct dependencies:** none.

```mermaid
flowchart LR
   N0["expat@2.11.0"]

```

## Build and migration decisions

Native CMake/Ninja shared Expat library, tools, examples and conditional upstream tests. The native Windows test patch is relocated in the expat/CMakeLists.txt source tree (CMakeLists.txt in the release archive). The XML 1.0r5 support and security changes are upstream changes; native compatibility remains subject to validation.

The existing Win64x Debug/Release configuration, BCC64X toolchain, dynamic runtime, install/publish contract and consumer-smoke gates are retained. The XML declaration is the normative integration contract; no existing coordinate is superseded by this registration.

## Version-specific patches and adapters

- `admin/patches/expat/2.11.0/native-windows-tests.patch`

Patch contexts were checked against the new tagged source, with sequential application considered where patches share a file. BuildEngine's `git apply --check` and application gates remain authoritative during execution.

## Declared build arguments

- `-DCMAKE_TOOLCHAIN_FILE:FILEPATH={BuildFileDir}\cmake\toolchains\bcc64x-buildengine-cxx.cmake`
- `-DCMAKE_MAKE_PROGRAM:FILEPATH={Tool:ninja}`
- `-DCMAKE_INSTALL_PREFIX:PATH={InstallRoot}\packages\{LibraryId}\{LibraryVersion}`
- `-DCMAKE_INSTALL_INCLUDEDIR:STRING=include`
- `-DEXPAT_SHARED_LIBS:BOOL=ON`
- `-DEXPAT_BUILD_TESTS:BOOL={TestsEnabled}`
- `-DEXPAT_BUILD_TOOLS:BOOL=ON`
- `-DEXPAT_BUILD_EXAMPLES:BOOL=ON`
- `-DEXPAT_BUILD_DOCS:BOOL=OFF`
- `-DEXPAT_BUILD_PKGCONFIG:BOOL=ON`
- `-DEXPAT_BUILD_FUZZERS:BOOL=OFF`
- `-DEXPAT_ENABLE_INSTALL:BOOL=ON`
- `-DEXPAT_WARNINGS_AS_ERRORS:BOOL=OFF`
- `-DCMAKE_BUILD_TYPE:STRING=Release`
- `-DCMAKE_C_FLAGS_RELEASE:STRING=-O2 -DNDEBUG`
- `-DCMAKE_INSTALL_LIBDIR:STRING=lib/Win64x/Release`
- `-DCMAKE_INSTALL_BINDIR:STRING=bin/Win64x/Release`
- `-DCMAKE_BUILD_TYPE:STRING=Debug`
- `-DCMAKE_C_FLAGS_DEBUG:STRING=-O0`
- `-DCMAKE_INSTALL_LIBDIR:STRING=lib/Win64x/Debug`
- `-DCMAKE_INSTALL_BINDIR:STRING=bin/Win64x/Debug`

## Native validation

Run the normal version-specific BuildEngine lifecycle and inspect source, build, tests, validation, install, metadata, publish, documentation and ready evidence. Verify the dynamic DLL/import-library naming, dependency closure and consumer smokes; do not infer success from the source review.


## Canonical Windows artifact names

Expat 2.11.0 uses libexpat.dll/libexpat.lib (Release) and libexpatd.dll/libexpatd.lib (Debug). The version-specific patch retains the upstream output basename and removes redundant CMake prefixes. Native exports are regenerated; previous variant installation directories are cleaned before install. XMP binds exact import paths, Skia uses the corrected names, and the complete active reverse closure is invalidated. Historical Expat contracts are unchanged. Native build and PE import validation remain pending.
