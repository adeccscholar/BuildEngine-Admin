# whisper.cpp 1.9.5 — native package integration

[TOC|Content]

Native speech recognition using the shared ggml package.

## Contract

Artifact: shared; license: MIT. BCC64X Win64x, dynamic runtime, managed Ninja, independent Release and Debug.

Source: `<download url="https://github.com/ggml-org/whisper.cpp/archive/refs/tags/v1.9.5.tar.gz" archive="whisper.cpp-1.9.5.tar.gz"/>`. A source tag is not an archive checksum.

## Direct dependencies

- ggml 1.3.0
- shaderc 2026.4
- glslang 16.7.0
- spirv-tools 2026.4
- vulkan-loader 1.4.370

## Build and consumer parameters

| Exact argument | Purpose |
|---|---|
| `-DCMAKE_TOOLCHAIN_FILE:FILEPATH={BuildFileDir}\cmake\toolchains\bcc64x-buildengine-cxx.cmake` | Explicit catalog binding; consult the upstream option declaration for additional semantics. |
| `-DCMAKE_MAKE_PROGRAM:FILEPATH={Tool:ninja}` | Managed Ninja executable (selected: {Tool:ninja}). |
| `-DCMAKE_INSTALL_PREFIX:PATH={InstallRoot}\packages\{LibraryId}\{LibraryVersion}` | Explicit catalog binding; consult the upstream option declaration for additional semantics. |
| `-DCMAKE_INSTALL_INCLUDEDIR:STRING=include` | Common header destination (selected: include). |
| `-DCMAKE_INSTALL_LIBDIR:STRING=lib/Win64x/{Configuration}` | Variant import library destination (selected: lib/Win64x/{Configuration}). |
| `-DCMAKE_INSTALL_BINDIR:STRING=bin/Win64x/{Configuration}` | Variant DLL destination (selected: bin/Win64x/{Configuration}). |
| `-DBUILD_SHARED_LIBS:BOOL=ON` | Shared library products (selected: ON). |
| `-DWHISPER_USE_SYSTEM_GGML:BOOL=ON` | Use exact installed ggml instead of bundled copy (selected: ON). |
| `-Dggml_DIR:PATH={DependencyRoot:ggml}\lib\Win64x\{Configuration}\cmake\ggml` | Explicit managed ggml dir binding; avoids ambient discovery. |
| `-DWHISPER_BUILD_IS_DEV:BOOL=OFF` | Development build profile (selected: OFF). |
| `-DWHISPER_BUILD_TESTS:BOOL=OFF` | Disable tests in this profile. |
| `-DWHISPER_BUILD_EXAMPLES:BOOL=OFF` | Disable examples in this profile. |
| `-DWHISPER_BUILD_SERVER:BOOL=OFF` | Disable server in this profile. |
| `-DWHISPER_USE_SYSTEM_LLAMA:BOOL=OFF` | External llama package selection (selected: OFF). |
| `-DWHISPER_FATAL_WARNINGS:BOOL=OFF` | Warnings-as-errors policy disabled; diagnostics remain available. |
| `-DCMAKE_BUILD_TYPE:STRING=Release` | Independent build configuration (selected: Release). |
| `-DCMAKE_BUILD_TYPE:STRING=Debug` | Independent build configuration (selected: Debug). |
| `-DWHISPER_PACKAGE_ROOT:PATH={InstallRoot}\packages\{LibraryId}\{LibraryVersion}` | Explicit managed whisper package root binding; avoids ambient discovery. |
| `-DGGML_PACKAGE_ROOT:PATH={DependencyRoot:ggml}` | Explicit managed ggml package root binding; avoids ambient discovery. |

## Portability changes

No patch copy declared.

## Required installed artifacts

- `{InstallRoot}\packages\{LibraryId}\{LibraryVersion}\bin\Win64x\{Configuration}\libwhisper.dll`
- `{InstallRoot}\packages\{LibraryId}\{LibraryVersion}\lib\Win64x\{Configuration}\libwhisper.lib`
- `{InstallRoot}\packages\{LibraryId}\{LibraryVersion}\bin\Win64x\{Configuration}\libparakeet.dll`
- `{InstallRoot}\packages\{LibraryId}\{LibraryVersion}\lib\Win64x\{Configuration}\libparakeet.lib`
- `{InstallRoot}\packages\{LibraryId}\{LibraryVersion}\include\whisper.h`
- `{InstallRoot}\packages\{LibraryId}\{LibraryVersion}\include\parakeet.h`
- `{InstallRoot}\packages\{LibraryId}\{LibraryVersion}\licenses\whisper.cpp\LICENSE`

## Consumer and evidence

Declared package smoke: `smokes\whisper.cpp\consumer`. See its source for exact assertions.

Native completion of this exact contract is not independently verified here. No model or end-to-end performance result is implied.

[Current catalog](https://github.com/adeccscholar/BuildEngine-Admin/blob/main/admin/build-libraries.xml)
