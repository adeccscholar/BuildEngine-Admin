# libsamplerate 0.2.2 — native package integration

[TOC|Content]

Native sample-rate conversion for VideoDubbing PCM alignment; no optional example or test codecs.

## Contract

Artifact: shared; license: BSD-2-Clause. BCC64X Win64x, dynamic runtime, managed Ninja, independent Release and Debug.

Source: `<download url="https://github.com/libsndfile/libsamplerate/releases/download/0.2.2/libsamplerate-0.2.2.tar.xz" archive="libsamplerate-0.2.2.tar.xz"/>`. A source tag is not an archive checksum.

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
| `-DBUILD_SHARED_LIBS:BOOL=ON` | Shared library products (selected: ON). |
| `-DLIBSAMPLERATE_EXAMPLES:BOOL=OFF` | Disable examples in this profile. |
| `-DLIBSAMPLERATE_INSTALL:BOOL=ON` | Install rules (selected: ON). |
| `-DBUILD_TESTING:BOOL=OFF` | Disable testing in this profile. |
| `-DLIBSAMPLERATE_COMPATIBLE_NAME:BOOL=OFF` | Alternate compatibility library naming (selected: OFF). |
| `-DLIBSAMPLERATE_INSTALL_PKGCONFIG_MODULE:BOOL=OFF` | Install pkg-config module (selected: OFF). |
| `-DCMAKE_BUILD_TYPE:STRING=Release` | Independent build configuration (selected: Release). |
| `-DCMAKE_BUILD_TYPE:STRING=Debug` | Independent build configuration (selected: Debug). |
| `-DLIBSAMPLERATE_PACKAGE_ROOT:PATH={InstallRoot}\packages\{LibraryId}\{LibraryVersion}` | Explicit managed libsamplerate package root binding; avoids ambient discovery. |

## Portability changes

No patch copy declared.

## Required installed artifacts

- `{InstallRoot}\packages\{LibraryId}\{LibraryVersion}\bin\Win64x\{Configuration}\libsamplerate.dll`
- `{InstallRoot}\packages\{LibraryId}\{LibraryVersion}\lib\Win64x\{Configuration}\libsamplerate.lib`
- `{InstallRoot}\packages\{LibraryId}\{LibraryVersion}\include\samplerate.h`
- `{InstallRoot}\packages\{LibraryId}\{LibraryVersion}\licenses\libsamplerate\COPYING`

## Consumer and evidence

Declared package smoke: `smokes\libsamplerate\consumer`. See its source for exact assertions.

Operator reported completion in the earlier production run. No model or end-to-end performance result is implied.

[Current catalog](https://github.com/adeccscholar/BuildEngine-Admin/blob/main/admin/build-libraries.xml)
