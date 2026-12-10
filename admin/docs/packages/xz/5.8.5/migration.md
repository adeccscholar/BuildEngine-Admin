# xz 5.8.5: BCC64X migration and integration record

[TOC|Content]

**Contract identity:** `xz@5.8.5` · **Category:** compression · **Target:** RAD Studio 13 / native BCC64X / Win64x.

**Status (10 December 2026):** source-level integration review; native build, archive extraction, upstream test, installation, ABI and consumer smoke results **[not verified]**. No PASS evidence is claimed. This coordinate is added alongside `xz@5.8.4`, whose declaration and dependencies remain unchanged.

## Source and reproducibility

- [Upstream source tree](https://github.com/tukaani-project/xz/tree/v5.8.5)
- [Official source archive](https://github.com/tukaani-project/xz/releases/download/v5.8.5/xz-5.8.5.tar.gz)
- SHA-256: `7393bd41ebac79c9817547f27b599a55db5574978f5902453f5a9e6665fec789`
- [Previous integration guide](/package/xz/5.8.4/migration)

The declared archive extraction root and the following source gates are checked by BuildEngine. Source file positions were inspected in the tagged upstream repository; archive bytes were not downloaded in the review environment.

- `CMakeLists.txt`
- `COPYING`
- `COPYING.0BSD`
- `COPYING.GPLv2`
- `src\liblzma\api\lzma.h`
- `src\liblzma\api\lzma\base.h`
- `src\xz\main.c`
- `tests\tests.cmake`

## Dependencies

**Direct dependencies:** none.

```mermaid
flowchart LR
   N0["xz@5.8.5"]

```

## Build and migration decisions

Native CMake/Ninja shared liblzma and the same CLI/test profile. The windres package-name patch has an unchanged source context; the DLL-name patch is relocated in CMakeLists.txt after the first patch. BUILD_TESTING is supplied by tests/tests.cmake via CTest.

The existing Win64x Debug/Release configuration, BCC64X toolchain, dynamic runtime, install/publish contract and consumer-smoke gates are retained. The XML declaration is the normative integration contract; no existing coordinate is superseded by this registration.

## Version-specific patches and adapters

- `admin/patches/xz/5.8.5/bcc64x-windres-package-name.patch`
- `admin/patches/xz/5.8.5/bcc64x-liblzma-dll-name.patch`

Patch contexts were checked against the new tagged source, with sequential application considered where patches share a file. BuildEngine's `git apply --check` and application gates remain authoritative during execution.

## Declared build arguments

- `-DCMAKE_TOOLCHAIN_FILE:FILEPATH={BuildFileDir}\cmake\toolchains\bcc64x-buildengine-cxx.cmake`
- `-DCMAKE_RC_COMPILER:FILEPATH={Tool:bcc64x-windres}`
- `-DCMAKE_MAKE_PROGRAM:FILEPATH={Tool:ninja}`
- `-DCMAKE_INSTALL_PREFIX:PATH={InstallRoot}\packages\{LibraryId}\{LibraryVersion}`
- `-DCMAKE_INSTALL_INCLUDEDIR:STRING=include`
- `-DBUILD_SHARED_LIBS:BOOL=ON`
- `-DBUILD_TESTING:BOOL={TestsEnabled}`
- `-DXZ_NLS:BOOL=OFF`
- `-DXZ_DOC:BOOL=ON`
- `-DXZ_TOOL_XZ:BOOL=ON`
- `-DXZ_TOOL_XZDEC:BOOL=ON`
- `-DXZ_TOOL_LZMADEC:BOOL=ON`
- `-DXZ_TOOL_LZMAINFO:BOOL=ON`
- `-DXZ_EXTERNAL_SHA256:BOOL=OFF`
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
