# srt 1.5.4 — native package integration

[TOC|Content]

Secure Reliable Transport for live audio and video streams.

## Contract

Artifact: shared; license: MPL-2.0. BCC64X Win64x, dynamic runtime, managed Ninja, independent Release and Debug.

Source: `<download url="https://github.com/Haivision/srt/archive/refs/tags/v1.5.4.tar.gz" archive="srt-1.5.4.tar.gz"/>`. A source tag is not an archive checksum.

## Direct dependencies

- openssl 3.5.10

## Build and consumer parameters

| Exact argument | Purpose |
|---|---|
| `-DGIT_EXECUTABLE:FILEPATH={Tool:git}` | Explicit managed git executable binding; avoids ambient discovery. |
| `-DSOURCE_ROOT:PATH={Workspace}` | Explicit managed source root binding; avoids ambient discovery. |
| `-DPATCH_FILE:FILEPATH={Workspace}\.buildengine\patches\bcc64x-delay-load.patch` | Explicit catalog binding; consult the upstream option declaration for additional semantics. |
| `-DCMAKE_TOOLCHAIN_FILE:FILEPATH={BuildFileDir}\cmake\toolchains\bcc64x-buildengine-cxx.cmake` | Explicit catalog binding; consult the upstream option declaration for additional semantics. |
| `-DCMAKE_MAKE_PROGRAM:FILEPATH={Tool:ninja}` | Managed Ninja executable (selected: {Tool:ninja}). |
| `-DCMAKE_INSTALL_PREFIX:PATH={InstallRoot}\packages\{LibraryId}\{LibraryVersion}` | Explicit catalog binding; consult the upstream option declaration for additional semantics. |
| `-DCMAKE_INSTALL_INCLUDEDIR:STRING=include` | Common header destination (selected: include). |
| `-DCMAKE_INSTALL_LIBDIR:STRING=lib/Win64x/{Configuration}` | Variant import library destination (selected: lib/Win64x/{Configuration}). |
| `-DCMAKE_INSTALL_BINDIR:STRING=bin/Win64x/{Configuration}` | Variant DLL destination (selected: bin/Win64x/{Configuration}). |
| `-DCMAKE_POLICY_VERSION_MINIMUM:STRING=3.5` | Legacy upstream policy compatibility with CMake 4 (selected: 3.5). |
| `-DENABLE_SHARED:BOOL=ON` | Enable shared in this profile. |
| `-DENABLE_STATIC:BOOL=OFF` | Disable static in this profile. |
| `-DENABLE_APPS:BOOL=OFF` | Disable apps in this profile. |
| `-DENABLE_TESTING:BOOL=OFF` | Disable testing in this profile. |
| `-DENABLE_UNITTESTS:BOOL=OFF` | Disable unittests in this profile. |
| `-DENABLE_ENCRYPTION:BOOL=ON` | Enable encryption in this profile. |
| `-DUSE_ENCLIB:STRING=openssl-evp` | OpenSSL EVP encryption implementation (selected: openssl-evp). |
| `-DUSE_OPENSSL_PC:BOOL=OFF` | OpenSSL pkg-config lookup (selected: OFF). |
| `-DOPENSSL_USE_STATIC_LIBS:BOOL=OFF` | Static OpenSSL linkage (selected: OFF). |
| `-DLIB_EAY:FILEPATH={DependencyRoot:openssl}\lib\Win64x\{Configuration}\libcrypto.lib` | Exact libcrypto import library (selected: {DependencyRoot:openssl}\lib\Win64x\{Configuration}\libcrypto.lib). |
| `-DSSL_EAY:FILEPATH={DependencyRoot:openssl}\lib\Win64x\{Configuration}\libssl.lib` | Exact libssl import library (selected: {DependencyRoot:openssl}\lib\Win64x\{Configuration}\libssl.lib). |
| `-DOPENSSL_INCLUDE_DIR:PATH={DependencyRoot:openssl}\include` | Explicit managed openssl include dir binding; avoids ambient discovery. |
| `-DENABLE_STDCXX_SYNC:BOOL=ON` | Standard C++ synchronization (selected: ON). |
| `-DCMAKE_BUILD_TYPE:STRING=Release` | Independent build configuration (selected: Release). |
| `-DCMAKE_BUILD_TYPE:STRING=Debug` | Independent build configuration (selected: Debug). |
| `-DSRT_PACKAGE_ROOT:PATH={InstallRoot}\packages\{LibraryId}\{LibraryVersion}` | Explicit managed srt package root binding; avoids ambient discovery. |

## Portability changes

- `srt\1.5.4\bcc64x-delay-load.patch`

## Required installed artifacts

- `{InstallRoot}\packages\{LibraryId}\{LibraryVersion}\bin\Win64x\{Configuration}\libsrt.dll`
- `{InstallRoot}\packages\{LibraryId}\{LibraryVersion}\lib\Win64x\{Configuration}\libsrt.lib`
- `{InstallRoot}\packages\{LibraryId}\{LibraryVersion}\include\srt\srt.h`
- `{InstallRoot}\packages\{LibraryId}\{LibraryVersion}\licenses\srt\LICENSE`

## Consumer and evidence

Declared package smoke: `smokes\srt\consumer`. See its source for exact assertions.

Native completion of this exact contract is not independently verified here. No model or end-to-end performance result is implied.

[Current catalog](https://github.com/adeccscholar/BuildEngine-Admin/blob/main/admin/build-libraries.xml)
