# libdeflate 1.27: BCC64X migration and integration record

[TOC|Content]

**Contract identity:** `libdeflate@1.27` · **Category:** compression · **Target:** RAD Studio 13 / native BCC64X / Win64x.

**Status (10 December 2026):** source-level integration review; native build, archive extraction, upstream test, installation, ABI and consumer smoke results **[not verified]**. No PASS evidence is claimed. This coordinate is added alongside `libdeflate@1.26`, whose declaration and dependencies remain unchanged.

## Source and reproducibility

- [Upstream source tree](https://github.com/ebiggers/libdeflate/tree/v1.27)
- [Official source archive](https://github.com/ebiggers/libdeflate/releases/download/v1.27/libdeflate-1.27.tar.gz)
- SHA-256: `fd87458fadf2cbac51d66762c81f41ed7c7a2bb42047f3c4e6cb74675bae9c72`
- [Previous integration guide](/package/libdeflate/1.26/migration)

The declared archive extraction root and the following source gates are checked by BuildEngine. Source file positions were inspected in the tagged upstream repository; archive bytes were not downloaded in the review environment.

- `CMakeLists.txt`
- `libdeflate.h`
- `COPYING`

## Dependencies

**Direct dependencies:** `zlib@1.4`.

```mermaid
flowchart LR
   N0["libdeflate@1.27"]
   N1["zlib@1.4"]
   N0 --> N1
```

## Build and migration decisions

CMake/Ninja shared libdeflate with managed zlib 1.4 and native upstream tests. The wmain bridge source remains unchanged; the test-target patch is relocated in programs/CMakeLists.txt using the actual matching context.

The existing Win64x Debug/Release configuration, BCC64X toolchain, dynamic runtime, install/publish contract and consumer-smoke gates are retained. The XML declaration is the normative integration contract; no existing coordinate is superseded by this registration.

## Version-specific patches and adapters

- `admin/patches/libdeflate/1.27/bcc64x-wmain-bridge.c`
- `admin/patches/libdeflate/1.27/bcc64x-wmain-tests.patch`

Patch contexts were checked against the new tagged source, with sequential application considered where patches share a file. BuildEngine's `git apply --check` and application gates remain authoritative during execution.

## Declared build arguments

- `-DCMAKE_TOOLCHAIN_FILE:FILEPATH={BuildFileDir}\cmake\toolchains\bcc64x-buildengine-cxx.cmake`
- `-DCMAKE_MAKE_PROGRAM:FILEPATH={Tool:ninja}`
- `-DCMAKE_INSTALL_PREFIX:PATH={InstallRoot}\packages\{LibraryId}\{LibraryVersion}`
- `-DCMAKE_INSTALL_INCLUDEDIR:STRING=include`
- `-DZLIB_INCLUDE_DIR:PATH={DependencyRoot:zlib}\include`
- `-DZLIB_LIBRARY:FILEPATH={DependencyRoot:zlib}\lib\Win64x\{Configuration}\{ZlibImportLibrary}`
- `-DLIBDEFLATE_BUILD_STATIC_LIB:BOOL=OFF`
- `-DLIBDEFLATE_BUILD_SHARED_LIB:BOOL=ON`
- `-DLIBDEFLATE_COMPRESSION_SUPPORT:BOOL=ON`
- `-DLIBDEFLATE_DECOMPRESSION_SUPPORT:BOOL=ON`
- `-DLIBDEFLATE_ZLIB_SUPPORT:BOOL=ON`
- `-DLIBDEFLATE_GZIP_SUPPORT:BOOL=ON`
- `-DLIBDEFLATE_BUILD_GZIP:BOOL=OFF`
- `-DLIBDEFLATE_BUILD_TESTS:BOOL=ON`
- `-DLIBDEFLATE_USE_SHARED_LIB:BOOL=ON`
- `-DLIBDEFLATE_INSTALL:BOOL=ON`
- `-DCMAKE_BUILD_TYPE:STRING=Release`
- `-DCMAKE_C_FLAGS_RELEASE:STRING=-O2 -DNDEBUG`
- `-DCMAKE_DEBUG_POSTFIX:STRING=`
- `-DCMAKE_INSTALL_LIBDIR:STRING=lib/Win64x/Release`
- `-DCMAKE_INSTALL_BINDIR:STRING=bin/Win64x/Release`
- `-DCMAKE_BUILD_TYPE:STRING=Debug`
- `-DCMAKE_C_FLAGS_DEBUG:STRING=-O0`
- `-DCMAKE_DEBUG_POSTFIX:STRING=d`
- `-DCMAKE_INSTALL_LIBDIR:STRING=lib/Win64x/Debug`
- `-DCMAKE_INSTALL_BINDIR:STRING=bin/Win64x/Debug`
- `-Dlibdeflate_DIR:PATH={InstallRoot}\packages\{LibraryId}\{LibraryVersion}\lib\Win64x\Release\cmake\libdeflate`

## Native validation

Run the normal version-specific BuildEngine lifecycle and inspect source, build, tests, validation, install, metadata, publish, documentation and ready evidence. Verify the dynamic DLL/import-library naming, dependency closure and consumer smokes; do not infer success from the source review.
