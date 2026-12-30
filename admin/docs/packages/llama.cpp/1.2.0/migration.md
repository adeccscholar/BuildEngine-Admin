# llama.cpp 1.2.0 — native package integration

[TOC|Content]

Native language model inference using the shared ggml package.

## Contract

Artifact: shared; license: MIT. BCC64X Win64x, dynamic runtime, managed Ninja, independent Release and Debug.

Source: `<download url="https://github.com/ggml-org/llama.cpp/archive/refs/tags/v1.2.0.tar.gz" archive="llama.cpp-1.2.0.tar.gz"/>`. A source tag is not an archive checksum.

## Direct dependencies

- ggml 1.3.0

## Build and consumer parameters

| Exact argument | Purpose |
|---|---|
| `-DGIT_EXECUTABLE:FILEPATH={Tool:git}` | Explicit managed git executable binding; avoids ambient discovery. |
| `-DSOURCE_ROOT:PATH={Workspace}` | Explicit managed source root binding; avoids ambient discovery. |
| `-DPATCH_FILE:FILEPATH={Workspace}\.buildengine\patches\bcc64x-complete-kpool-layout.patch` | Explicit catalog binding; consult the upstream option declaration for additional semantics. |
| `-DCMAKE_TOOLCHAIN_FILE:FILEPATH={BuildFileDir}\cmake\toolchains\bcc64x-buildengine-cxx.cmake` | Explicit catalog binding; consult the upstream option declaration for additional semantics. |
| `-DCMAKE_MAKE_PROGRAM:FILEPATH={Tool:ninja}` | Managed Ninja executable (selected: {Tool:ninja}). |
| `-DCMAKE_INSTALL_PREFIX:PATH={InstallRoot}\packages\{LibraryId}\{LibraryVersion}` | Explicit catalog binding; consult the upstream option declaration for additional semantics. |
| `-DCMAKE_INSTALL_INCLUDEDIR:STRING=include` | Common header destination (selected: include). |
| `-DCMAKE_INSTALL_LIBDIR:STRING=lib/Win64x/{Configuration}` | Variant import library destination (selected: lib/Win64x/{Configuration}). |
| `-DCMAKE_INSTALL_BINDIR:STRING=bin/Win64x/{Configuration}` | Variant DLL destination (selected: bin/Win64x/{Configuration}). |
| `-DBUILD_SHARED_LIBS:BOOL=ON` | Shared library products (selected: ON). |
| `-DLLAMA_USE_SYSTEM_GGML:BOOL=ON` | Use exact installed ggml instead of bundled copy (selected: ON). |
| `-Dggml_DIR:PATH={DependencyRoot:ggml}\lib\Win64x\{Configuration}\cmake\ggml` | Explicit managed ggml dir binding; avoids ambient discovery. |
| `-DLLAMA_BUILD_COMMON:BOOL=OFF` | Common application helper targets (selected: OFF). |
| `-DLLAMA_BUILD_TESTS:BOOL=OFF` | Disable tests in this profile. |
| `-DLLAMA_BUILD_TOOLS:BOOL=OFF` | Disable tools in this profile. |
| `-DLLAMA_BUILD_EXAMPLES:BOOL=OFF` | Disable examples in this profile. |
| `-DLLAMA_BUILD_SERVER:BOOL=OFF` | Disable server in this profile. |
| `-DLLAMA_BUILD_APP:BOOL=OFF` | Disable app in this profile. |
| `-DLLAMA_BUILD_UI:BOOL=OFF` | Disable ui in this profile. |
| `-DLLAMA_BUILD_MTMD:BOOL=OFF` | Multimodal helper targets (selected: OFF). |
| `-DLLAMA_OPENSSL:BOOL=OFF` | Disable openssl in this profile. |
| `-DLLAMA_FATAL_WARNINGS:BOOL=OFF` | Warnings-as-errors policy disabled; diagnostics remain available. |
| `-DCMAKE_BUILD_TYPE:STRING=Release` | Independent build configuration (selected: Release). |
| `-DCMAKE_BUILD_TYPE:STRING=Debug` | Independent build configuration (selected: Debug). |

## Portability changes

- `llama.cpp\1.2.0\bcc64x-complete-kpool-layout.patch`

## Required installed artifacts

- `{InstallRoot}\packages\{LibraryId}\{LibraryVersion}\bin\Win64x\{Configuration}\libllama.dll`
- `{InstallRoot}\packages\{LibraryId}\{LibraryVersion}\lib\Win64x\{Configuration}\libllama.lib`
- `{InstallRoot}\packages\{LibraryId}\{LibraryVersion}\include\llama.h`
- `{InstallRoot}\packages\{LibraryId}\{LibraryVersion}\licenses\llama.cpp\LICENSE`

## Consumer and evidence

No package smoke declared in this entry; publication alone does not prove functional acceptance.

Operator confirmed build completion; model-backed translation and current Vulkan closure remain separate gates. No model or end-to-end performance result is implied.

[Current catalog](https://github.com/adeccscholar/BuildEngine-Admin/blob/main/admin/build-libraries.xml)
