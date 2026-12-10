# zstd 1.6.0: BCC64X migration and integration record

[TOC|Content]

**Contract identity:** `zstd@1.6.0` · **Category:** compression · **Target:** RAD Studio 13 / native BCC64X / Win64x.

**Status (10 December 2026):** source-level integration review; native build, archive extraction, upstream test, installation, ABI and consumer smoke results **[not verified]**. No PASS evidence is claimed. This coordinate is added alongside `zstd@1.5.7`, whose declaration and dependencies remain unchanged.

## Source and reproducibility

- [Upstream source tree](https://github.com/meta/zstd/tree/v1.6.0)
- [Official source archive](https://github.com/meta/zstd/releases/download/v1.6.0/zstd-1.6.0.tar.gz)
- SHA-256: `2ba599ae2a257976278e7e71e998433a387bfd18aa7b78678229fd5d84f5e9b8`
- [Previous integration guide](/package/zstd/1.5.7/migration)

The declared archive extraction root and the following source gates are checked by BuildEngine. Source file positions were inspected in the tagged upstream repository; archive bytes were not downloaded in the review environment.

- `LICENSE`
- `COPYING`
- `lib\zstd.h`
- `lib\zstd_errors.h`
- `lib\zdict.h`
- `lib\common\mem.h`
- `programs\zstdcli.c`
- `build\cmake\CMakeLists.txt`
- `build\cmake\CMakeModules\ZstdOptions.cmake`
- `build\cmake\CMakeModules\ZstdDependencies.cmake`
- `build\cmake\CMakeModules\ZstdBuild.cmake`
- `build\cmake\CMakeModules\ZstdPackage.cmake`
- `build\cmake\CMakeModules\ZstdVersion.cmake`
- `build\cmake\CMakeModules\AddZstdCompilationFlags.cmake`
- `build\cmake\lib\CMakeLists.txt`
- `build\cmake\tests\CMakeLists.txt`

## Dependencies

**Direct dependencies:** none.

```mermaid
flowchart LR
   N0["zstd@1.6.0"]

```

## Build and migration decisions

The upstream repository has moved from facebook/zstd to meta/zstd. Use its official SHA-256-pinned gzip source release. The historical build/cmake entry point remains supported; upstream has modularized the configuration into ZstdOptions, ZstdDependencies, ZstdBuild, ZstdPackage and ZstdVersion. Preserve the shared production library and shared-linked CLI; the separate, non-published static validation build remains solely for upstream tests. No source patches are introduced.

The existing Win64x Debug/Release configuration, BCC64X toolchain, dynamic runtime, install/publish contract and consumer-smoke gates are retained. The XML declaration is the normative integration contract; no existing coordinate is superseded by this registration.

## Patches

No version-specific source patches are required by the declared integration profile.

## Declared build arguments

- `-DCMAKE_TOOLCHAIN_FILE:FILEPATH={BuildFileDir}\cmake\toolchains\bcc64x-buildengine-cxx.cmake`
- `-DCMAKE_MAKE_PROGRAM:FILEPATH={Tool:ninja}`
- `-DCMAKE_INSTALL_PREFIX:PATH={InstallRoot}\packages\{LibraryId}\{LibraryVersion}`
- `-DCMAKE_INSTALL_INCLUDEDIR:STRING=include`
- `-DBUILD_SHARED_LIBS:BOOL=ON`
- `-DBUILD_TESTING:BOOL=OFF`
- `-DZSTD_BUILD_SHARED:BOOL=ON`
- `-DZSTD_BUILD_STATIC:BOOL=OFF`
- `-DZSTD_BUILD_PROGRAMS:BOOL=ON`
- `-DZSTD_PROGRAMS_LINK_SHARED:BOOL=ON`
- `-DZSTD_BUILD_TESTS:BOOL=OFF`
- `-DZSTD_BUILD_CONTRIB:BOOL=OFF`
- `-DZSTD_LEGACY_SUPPORT:BOOL=ON`
- `-DZSTD_MULTITHREAD_SUPPORT:BOOL=ON`
- `-DCMAKE_BUILD_TYPE:STRING={Configuration}`
- `-DCMAKE_C_FLAGS_{CMakeConfigUpper}:STRING={ValidationCFlags}`
- `-DCMAKE_CXX_FLAGS_{CMakeConfigUpper}:STRING={ValidationCxxFlags}`
- `-DBUILD_SHARED_LIBS:BOOL=OFF`
- `-DBUILD_TESTING:BOOL=ON`
- `-DZSTD_BUILD_SHARED:BOOL=OFF`
- `-DZSTD_BUILD_STATIC:BOOL=ON`
- `-DZSTD_BUILD_PROGRAMS:BOOL=OFF`
- `-DZSTD_BUILD_TESTS:BOOL=ON`
- `-DCMAKE_BUILD_TYPE:STRING=Release`
- `-DCMAKE_C_FLAGS_RELEASE:STRING=-O2 -DNDEBUG`
- `-DCMAKE_CXX_FLAGS_RELEASE:STRING=-O2 -DNDEBUG`
- `-DCMAKE_INSTALL_LIBDIR:STRING=lib/Win64x/Release`
- `-DCMAKE_INSTALL_BINDIR:STRING=bin/Win64x/Release`
- `-DCMAKE_BUILD_TYPE:STRING=Debug`
- `-DCMAKE_C_FLAGS_DEBUG:STRING=-O0`
- `-DCMAKE_CXX_FLAGS_DEBUG:STRING=-O0`
- `-DCMAKE_INSTALL_LIBDIR:STRING=lib/Win64x/Debug`
- `-DCMAKE_INSTALL_BINDIR:STRING=bin/Win64x/Debug`

## Native validation

Run the normal version-specific BuildEngine lifecycle and inspect source, build, tests, validation, install, metadata, publish, documentation and ready evidence. Verify the dynamic DLL/import-library naming, dependency closure and consumer smokes; do not infer success from the source review.
