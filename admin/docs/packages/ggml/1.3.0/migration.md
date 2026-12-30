# ggml 1.3.0 — native package integration

[TOC|Content]

Native tensor inference with CPU and Vulkan backends and managed shared shader dependencies.

## Contract

Artifact: shared; license: MIT. BCC64X Win64x, dynamic runtime, managed Ninja, independent Release and Debug.

Source: `<download url="https://github.com/ggml-org/ggml/archive/refs/tags/v1.3.0.tar.gz" archive="ggml-1.3.0.tar.gz"/>`. A source tag is not an archive checksum.

## Direct dependencies

- shaderc 2026.4
- glslang 16.7.0
- spirv-tools 2026.4
- spirv-headers v1.202609.0
- vulkan-loader 1.4.370
- vulkan-headers 1.4.370

## Build and consumer parameters

| Exact argument | Purpose |
|---|---|
| `-DGIT_EXECUTABLE:FILEPATH={Tool:git}` | Explicit managed git executable binding; avoids ambient discovery. |
| `-DSOURCE_ROOT:PATH={Workspace}` | Explicit managed source root binding; avoids ambient discovery. |
| `-DPATCH_FILE:FILEPATH={Workspace}\.buildengine\patches\managed-vulkan.patch` | Explicit catalog binding; consult the upstream option declaration for additional semantics. |
| `-DCMAKE_TOOLCHAIN_FILE:FILEPATH={BuildFileDir}\cmake\toolchains\bcc64x-buildengine-cxx.cmake` | Explicit catalog binding; consult the upstream option declaration for additional semantics. |
| `-DCMAKE_MAKE_PROGRAM:FILEPATH={Tool:ninja}` | Managed Ninja executable (selected: {Tool:ninja}). |
| `-DCMAKE_INSTALL_PREFIX:PATH={InstallRoot}\packages\{LibraryId}\{LibraryVersion}` | Explicit catalog binding; consult the upstream option declaration for additional semantics. |
| `-DCMAKE_INSTALL_INCLUDEDIR:STRING=include` | Common header destination (selected: include). |
| `-DCMAKE_INSTALL_LIBDIR:STRING=lib/Win64x/{Configuration}` | Variant import library destination (selected: lib/Win64x/{Configuration}). |
| `-DCMAKE_INSTALL_BINDIR:STRING=bin/Win64x/{Configuration}` | Variant DLL destination (selected: bin/Win64x/{Configuration}). |
| `-DBUILD_SHARED_LIBS:BOOL=ON` | Shared library products (selected: ON). |
| `-DGGML_NATIVE:BOOL=OFF` | Host-specific CPU tuning disabled for portability (selected: OFF). |
| `-DGGML_CPU:BOOL=ON` | Enable cpu in this profile. |
| `-DGGML_VULKAN:BOOL=ON` | Enable vulkan in this profile. |
| `-DGGML_VULKAN_SHADERC_SHARED:BOOL=OFF` | Upstream shared Shaderc selection disabled; managed patch controls shader-tool linkage (selected: OFF). |
| `-DBUILDENGINE_SHADERC_ROOT:PATH={DependencyRoot:shaderc}` | Explicit managed buildengine shaderc root binding; avoids ambient discovery. |
| `-DBUILDENGINE_SPIRV_TOOLS_ROOT:PATH={DependencyRoot:spirv-tools}` | Explicit managed buildengine spirv tools root binding; avoids ambient discovery. |
| `-DBUILDENGINE_SPIRV_HEADERS_ROOT:PATH={DependencyRoot:spirv-headers}` | Explicit managed buildengine spirv headers root binding; avoids ambient discovery. |
| `-DVulkan_INCLUDE_DIR:PATH={DependencyRoot:vulkan-headers}\include` | Explicit managed vulkan include dir binding; avoids ambient discovery. |
| `-DVulkan_LIBRARY:FILEPATH={DependencyRoot:vulkan-loader}\lib\Win64x\{Configuration}\vulkan-1.lib` | Explicit managed vulkan library binding; avoids ambient discovery. |
| `-DGGML_CUDA:BOOL=OFF` | Disable cuda in this profile. |
| `-DGGML_OPENMP:BOOL=OFF` | Disable openmp in this profile. |
| `-DGGML_OPENMP_FETCH:BOOL=OFF` | Automatic OpenMP fetching (selected: OFF). |
| `-DGGML_BLAS:BOOL=OFF` | Disable blas in this profile. |
| `-DGGML_BACKEND_DL:BOOL=OFF` | Runtime discovery of backend plugins (selected: OFF). |
| `-DGGML_CCACHE:BOOL=OFF` | Compiler cache (selected: OFF). |
| `-DGGML_BUILD_TESTS:BOOL=OFF` | Disable tests in this profile. |
| `-DGGML_BUILD_EXAMPLES:BOOL=OFF` | Disable examples in this profile. |
| `-DGGML_FATAL_WARNINGS:BOOL=OFF` | Warnings-as-errors policy disabled; diagnostics remain available. |
| `-DCMAKE_BUILD_TYPE:STRING=Release` | Independent build configuration (selected: Release). |
| `-DCMAKE_BUILD_TYPE:STRING=Debug` | Independent build configuration (selected: Debug). |
| `-DGGML_PACKAGE_ROOT:PATH={InstallRoot}\packages\{LibraryId}\{LibraryVersion}` | Explicit managed ggml package root binding; avoids ambient discovery. |

## Portability changes

- `ggml\1.3.0\managed-vulkan.patch`

## Required installed artifacts

- `{InstallRoot}\packages\{LibraryId}\{LibraryVersion}\bin\Win64x\{Configuration}\ggml.dll`
- `{InstallRoot}\packages\{LibraryId}\{LibraryVersion}\bin\Win64x\{Configuration}\ggml-base.dll`
- `{InstallRoot}\packages\{LibraryId}\{LibraryVersion}\bin\Win64x\{Configuration}\ggml-cpu.dll`
- `{InstallRoot}\packages\{LibraryId}\{LibraryVersion}\bin\Win64x\{Configuration}\ggml-vulkan.dll`
- `{InstallRoot}\packages\{LibraryId}\{LibraryVersion}\lib\Win64x\{Configuration}\libggml-vulkan.lib`
- `{InstallRoot}\packages\{LibraryId}\{LibraryVersion}\lib\Win64x\{Configuration}\libggml-base.lib`
- `{InstallRoot}\packages\{LibraryId}\{LibraryVersion}\lib\Win64x\{Configuration}\libggml.lib`
- `{InstallRoot}\packages\{LibraryId}\{LibraryVersion}\lib\Win64x\{Configuration}\libggml-cpu.lib`
- `{InstallRoot}\packages\{LibraryId}\{LibraryVersion}\include\ggml.h`
- `{InstallRoot}\packages\{LibraryId}\{LibraryVersion}\licenses\ggml\LICENSE`

## Consumer and evidence

Declared package smoke: `smokes\ggml\consumer`. See its source for exact assertions.

Earlier CPU-only build completed according to the operator; combined CPU/Vulkan contract needs separate evidence. No model or end-to-end performance result is implied.

[Current catalog](https://github.com/adeccscholar/BuildEngine-Admin/blob/main/admin/build-libraries.xml)
