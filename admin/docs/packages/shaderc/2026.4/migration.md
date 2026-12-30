# shaderc 2026.4 — native package integration

[TOC|Content]

GLSL to SPIR-V shader compilation library

## Contract

Artifact: shared; license: Apache-2.0. BCC64X Win64x, dynamic runtime, managed Ninja, independent Release and Debug.

Source: `<download url="https://codeload.github.com/google/shaderc/tar.gz/b64fd42c4a2a9d501c47aca5d3571f7673a5e9cc" archive="shaderc-2026.4.tar.gz" sha256="b0f73c2f50df5f24e78fae6d04f1e95131c65ea3ea13fd8998a317a5d632a51f"/>`. A source tag is not an archive checksum.

## Direct dependencies

- glslang 16.7.0
- spirv-tools 2026.4
- spirv-headers v1.202609.0

## Build and consumer parameters

| Exact argument | Purpose |
|---|---|
| `-DGIT_EXECUTABLE:FILEPATH={Tool:git}` | Explicit managed git executable binding; avoids ambient discovery. |
| `-DSOURCE_ROOT:PATH={Workspace}` | Explicit managed source root binding; avoids ambient discovery. |
| `-DPATCH_FILE:FILEPATH={Workspace}\.buildengine\patches\managed-dependencies.patch` | Explicit catalog binding; consult the upstream option declaration for additional semantics. |
| `-DCMAKE_TOOLCHAIN_FILE:FILEPATH={BuildFileDir}\cmake\toolchains\bcc64x-buildengine-cxx.cmake` | Explicit catalog binding; consult the upstream option declaration for additional semantics. |
| `-DCMAKE_MAKE_PROGRAM:FILEPATH={Tool:ninja}` | Managed Ninja executable (selected: {Tool:ninja}). |
| `-DCMAKE_INSTALL_PREFIX:PATH={InstallRoot}\packages\{LibraryId}\{LibraryVersion}` | Explicit catalog binding; consult the upstream option declaration for additional semantics. |
| `-DCMAKE_INSTALL_INCLUDEDIR:STRING=include` | Common header destination (selected: include). |
| `-DCMAKE_INSTALL_LIBDIR:STRING=lib/Win64x/{Configuration}` | Variant import library destination (selected: lib/Win64x/{Configuration}). |
| `-DCMAKE_INSTALL_BINDIR:STRING=bin/Win64x/{Configuration}` | Variant DLL destination (selected: bin/Win64x/{Configuration}). |
| `-DBUILD_SHARED_LIBS:BOOL=ON` | Shared library products (selected: ON). |
| `-DPython_EXECUTABLE:FILEPATH={Tool:python}` | Explicit managed python executable binding; avoids ambient discovery. |
| `-Dglslang_DIR:PATH={DependencyRoot:glslang}\lib\Win64x\{Configuration}\cmake\glslang` | Explicit managed glslang dir binding; avoids ambient discovery. |
| `-DBUILDENGINE_SPIRV_TOOLS_ROOT:PATH={DependencyRoot:spirv-tools}` | Explicit managed buildengine spirv tools root binding; avoids ambient discovery. |
| `-DBUILDENGINE_GLSLANG_INCLUDE:PATH={DependencyRoot:glslang}\include` | Explicit managed buildengine glslang include binding; avoids ambient discovery. |
| `-DBUILDENGINE_SPIRV_HEADERS_ROOT:PATH={DependencyRoot:spirv-headers}` | Explicit managed buildengine spirv headers root binding; avoids ambient discovery. |
| `-DSHADERC_SKIP_TESTS:BOOL=ON` | Omit upstream tests targets. |
| `-DSHADERC_SKIP_EXAMPLES:BOOL=ON` | Omit upstream examples targets. |
| `-DSHADERC_SKIP_EXECUTABLES:BOOL=ON` | Omit upstream executables targets. |
| `-DSHADERC_SKIP_COPYRIGHT_CHECK:BOOL=ON` | Skip upstream build-time copyright checker; license obligations remain (selected: ON). |
| `-DSHADERC_ENABLE_HLSL:BOOL=OFF` | Disable hlsl in this profile. |
| `-DSHADERC_ENABLE_WERROR_COMPILE:BOOL=OFF` | Warnings-as-errors policy disabled; diagnostics remain available. |
| `-DCMAKE_BUILD_TYPE:STRING=Release` | Independent build configuration (selected: Release). |
| `-DCMAKE_BUILD_TYPE:STRING=Debug` | Independent build configuration (selected: Debug). |
| `-DSHADERC_PACKAGE_ROOT:PATH={InstallRoot}\packages\{LibraryId}\{LibraryVersion}` | Explicit managed shaderc package root binding; avoids ambient discovery. |

## Portability changes

- `shaderc\2026.4\managed-dependencies.patch`

## Required installed artifacts

- `{InstallRoot}\packages\{LibraryId}\{LibraryVersion}\bin\Win64x\{Configuration}\libshaderc_shared.dll`
- `{InstallRoot}\packages\{LibraryId}\{LibraryVersion}\lib\Win64x\{Configuration}\libshaderc_shared.lib`
- `{InstallRoot}\packages\{LibraryId}\{LibraryVersion}\include\shaderc\shaderc.h`

## Consumer and evidence

Declared package smoke: `smokes\shaderc\consumer`. See its source for exact assertions.

Native completion of this exact contract is not independently verified here. No model or end-to-end performance result is implied.

[Current catalog](https://github.com/adeccscholar/BuildEngine-Admin/blob/main/admin/build-libraries.xml)
