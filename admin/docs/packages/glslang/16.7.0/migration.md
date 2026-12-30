# glslang 16.7.0 — native package integration

[TOC|Content]

GLSL/HLSL to SPIR-V compiler, validator and libraries

## Contract

Artifact: shared; license: BSD-3-Clause. BCC64X Win64x, dynamic runtime, managed Ninja, independent Release and Debug.

Source: `<download url="https://github.com/KhronosGroup/glslang/archive/refs/tags/16.7.0.tar.gz" archive="glslang-16.7.0.tar.gz"/>`. A source tag is not an archive checksum.

## Direct dependencies

- spirv-tools 2026.4

## Build and consumer parameters

| Exact argument | Purpose |
|---|---|
| `-DPython3_EXECUTABLE:FILEPATH={Tool:python}` | Explicit managed python3 executable binding; avoids ambient discovery. |
| `-DCMAKE_TOOLCHAIN_FILE:FILEPATH={BuildFileDir}\cmake\toolchains\bcc64x-buildengine-cxx.cmake` | Explicit catalog binding; consult the upstream option declaration for additional semantics. |
| `-DCMAKE_MAKE_PROGRAM:FILEPATH={Tool:ninja}` | Managed Ninja executable (selected: {Tool:ninja}). |
| `-DCMAKE_INSTALL_PREFIX:PATH={InstallRoot}\packages\{LibraryId}\{LibraryVersion}` | Explicit catalog binding; consult the upstream option declaration for additional semantics. |
| `-DCMAKE_INSTALL_INCLUDEDIR:STRING=include` | Common header destination (selected: include). |
| `-DCMAKE_INSTALL_LIBDIR:STRING=lib/Win64x/{Configuration}` | Variant import library destination (selected: lib/Win64x/{Configuration}). |
| `-DCMAKE_INSTALL_BINDIR:STRING=bin/Win64x/{Configuration}` | Variant DLL destination (selected: bin/Win64x/{Configuration}). |
| `-DBUILD_SHARED_LIBS:BOOL=ON` | Shared library products (selected: ON). |
| `-DGLSLANG_ENABLE_INSTALL:BOOL=ON` | Install rules (selected: ON). |
| `-DGLSLANG_TESTS:BOOL=OFF` | Disable tests in this profile. |
| `-DENABLE_SPIRV:BOOL=ON` | SPIR-V generation (selected: ON). |
| `-DENABLE_OPT:BOOL=ON` | SPIR-V optimizer integration (selected: ON). |
| `-DALLOW_EXTERNAL_SPIRV_TOOLS:BOOL=ON` | Use external managed SPIRV-Tools (selected: ON). |
| `-DSPIRV-Tools-opt_DIR:PATH={DependencyRoot:spirv-tools}\lib\Win64x\{Configuration}\cmake\SPIRV-Tools-opt` | Explicit managed spirv-tools-opt dir binding; avoids ambient discovery. |
| `-DENABLE_HLSL:BOOL=ON` | HLSL frontend (selected: ON). |
| `-DENABLE_GLSLANG_BINARIES:BOOL=OFF` | Standalone glslang executables (selected: OFF). |
| `-DBUILD_EXTERNAL:BOOL=OFF` | Build bundled external dependencies (selected: OFF). |
| `-DBUILD_WERROR:BOOL=OFF` | Warnings-as-errors policy disabled; diagnostics remain available. |
| `-DENABLE_PCH:BOOL=OFF` | Precompiled headers (selected: OFF). |
| `-DCMAKE_BUILD_TYPE:STRING=Release` | Independent build configuration (selected: Release). |
| `-DCMAKE_BUILD_TYPE:STRING=Debug` | Independent build configuration (selected: Debug). |

## Portability changes

No patch copy declared.

## Required installed artifacts

- `{InstallRoot}\packages\{LibraryId}\{LibraryVersion}\lib\Win64x\{Configuration}`
- `{InstallRoot}\packages\{LibraryId}\{LibraryVersion}\bin\Win64x\{Configuration}`
- `{InstallRoot}\packages\{LibraryId}\{LibraryVersion}\include\glslang\Public\ShaderLang.h`

## Consumer and evidence

No package smoke declared in this entry; publication alone does not prove functional acceptance.

Native completion of this exact contract is not independently verified here. No model or end-to-end performance result is implied.

[Current catalog](https://github.com/adeccscholar/BuildEngine-Admin/blob/main/admin/build-libraries.xml)
