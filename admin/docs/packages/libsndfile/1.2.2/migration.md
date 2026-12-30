# libsndfile 1.2.2 — native package integration

[TOC|Content]

Native PCM/WAV audio read-write basis; optional Xiph and MPEG codecs deliberately disabled pending separately pinned licenses and dependencies.

## Contract

Artifact: shared; license: LGPL-2.1-or-later. BCC64X Win64x, dynamic runtime, managed Ninja, independent Release and Debug.

Source: `<download url="https://github.com/libsndfile/libsndfile/releases/download/1.2.2/libsndfile-1.2.2.tar.xz" archive="libsndfile-1.2.2.tar.xz"/>`. A source tag is not an archive checksum.

## Direct dependencies

None declared.

## Build and consumer parameters

| Exact argument | Purpose |
|---|---|
| `-DCMAKE_TOOLCHAIN_FILE:FILEPATH={BuildFileDir}\cmake\toolchains\bcc64x-buildengine-cxx.cmake` | Explicit catalog binding; consult the upstream option declaration for additional semantics. |
| `-DCMAKE_MAKE_PROGRAM:FILEPATH={Tool:ninja}` | Managed Ninja executable (selected: {Tool:ninja}). |
| `-DCMAKE_INSTALL_PREFIX:PATH={InstallRoot}\packages\{LibraryId}\{LibraryVersion}` | Explicit catalog binding; consult the upstream option declaration for additional semantics. |
| `-DCMAKE_INSTALL_INCLUDEDIR:STRING=include` | Common header destination (selected: include). |
| `-DCMAKE_INSTALL_LIBDIR:STRING=lib/Win64x/{Configuration}` | Variant import library destination (selected: lib/Win64x/{Configuration}). |
| `-DCMAKE_INSTALL_BINDIR:STRING=bin/Win64x/{Configuration}` | Variant DLL destination (selected: bin/Win64x/{Configuration}). |
| `-DCMAKE_POLICY_VERSION_MINIMUM:STRING=3.5` | Legacy upstream policy compatibility with CMake 4 (selected: 3.5). |
| `-DPYTHON_EXECUTABLE:FILEPATH={Tool:python}` | Explicit managed python executable binding; avoids ambient discovery. |
| `-DBUILD_SHARED_LIBS:BOOL=ON` | Shared library products (selected: ON). |
| `-DBUILD_PROGRAMS:BOOL=OFF` | Disable programs in this profile. |
| `-DBUILD_EXAMPLES:BOOL=OFF` | Disable examples in this profile. |
| `-DBUILD_TESTING:BOOL=OFF` | Disable testing in this profile. |
| `-DENABLE_EXTERNAL_LIBS:BOOL=OFF` | Optional external audio codec libraries (selected: OFF). |
| `-DENABLE_MPEG:BOOL=OFF` | MPEG audio support (selected: OFF). |
| `-DENABLE_CPACK:BOOL=OFF` | Upstream CPack packaging (selected: OFF). |
| `-DENABLE_PACKAGE_CONFIG:BOOL=ON` | CMake package configuration installation (selected: ON). |
| `-DENABLE_COMPATIBLE_LIBSNDFILE_NAME:BOOL=OFF` | Alternate compatibility library naming (selected: OFF). |
| `-DCMAKE_BUILD_TYPE:STRING=Release` | Independent build configuration (selected: Release). |
| `-DCMAKE_BUILD_TYPE:STRING=Debug` | Independent build configuration (selected: Debug). |
| `-DLIBSNDFILE_PACKAGE_ROOT:PATH={InstallRoot}\packages\{LibraryId}\{LibraryVersion}` | Explicit managed libsndfile package root binding; avoids ambient discovery. |

## Portability changes

No patch copy declared.

## Required installed artifacts

- `{InstallRoot}\packages\{LibraryId}\{LibraryVersion}\bin\Win64x\{Configuration}\libsndfile.dll`
- `{InstallRoot}\packages\{LibraryId}\{LibraryVersion}\lib\Win64x\{Configuration}\libsndfile.lib`
- `{InstallRoot}\packages\{LibraryId}\{LibraryVersion}\include\sndfile.h`
- `{InstallRoot}\packages\{LibraryId}\{LibraryVersion}\licenses\libsndfile\COPYING`

## Consumer and evidence

Declared package smoke: `smokes\libsndfile\consumer`. See its source for exact assertions.

Operator reported completion in the earlier production run. No model or end-to-end performance result is implied.

[Current catalog](https://github.com/adeccscholar/BuildEngine-Admin/blob/main/admin/build-libraries.xml)
