# curl 8.24.0: BCC64X migration and integration record

[TOC|Content]

**Contract identity:** `curl@8.24.0` · **Category:** network · **Target:** RAD Studio 13 / native BCC64X / Win64x.

**Status (10 December 2026):** source-level integration review; native build, archive extraction, upstream test, installation, ABI and consumer smoke results **[not verified]**. No PASS evidence is claimed. This coordinate is added alongside `curl@8.23.0`, whose declaration and dependencies remain unchanged.

## Source and reproducibility

- [Upstream source tree](https://github.com/curl/curl/tree/curl-8_24_0)
- [Official source archive](https://github.com/curl/curl/releases/download/curl-8_24_0/curl-8.24.0.tar.xz)
- SHA-256: `fc2186817a3966cc99567da5d7284bcd5ed0538d654a634f666ebeeeebe4b174`
- [Previous integration guide](/package/curl/8.23.0/migration)

The declared archive extraction root and the following source gates are checked by BuildEngine. Source file positions were inspected in the tagged upstream repository; archive bytes were not downloaded in the review environment.

- `CMakeLists.txt`
- `COPYING`
- `include\curl\curl.h`
- `include\curl\curlver.h`
- `lib\CMakeLists.txt`
- `CMake\curl-config.in.cmake`
- `CMake\FindBrotli.cmake`
- `CMake\FindZstd.cmake`

## Dependencies

**Direct dependencies:** `openssl@3.5.10`, `zlib@1.4`.

```mermaid
flowchart LR
   N0["curl@8.24.0"]
   N1["openssl@3.5.10"]
   N2["zlib@1.4"]
   N3["brotli@1.2.1"]
   N4["zstd@1.6.0"]
   N1 --> N2
   N1 --> N3
   N1 --> N4
   N0 --> N1
   N0 --> N2
```

## Build and migration decisions

CMake/Ninja shared libcurl, with OpenSSL 3.5.10 and zlib 1.4. Brotli, Zstd and alternative TLS/network dependencies remain disabled as in the predecessor. The WinSock compatibility patch context in lib/CMakeLists.txt is unchanged, and the existing shared compatibility source is reused without modification. Upstream removed NTLM support and the OpenSSL certificate common-name fallback; application-level compatibility must be assessed separately.

The existing Win64x Debug/Release configuration, BCC64X toolchain, dynamic runtime, install/publish contract and consumer-smoke gates are retained. The XML declaration is the normative integration contract; no existing coordinate is superseded by this registration.

## Version-specific patches and adapters

- `admin/patches/curl/8.24.0/bcc64x-winsock-inline.patch`

Patch contexts were checked against the new tagged source, with sequential application considered where patches share a file. BuildEngine's `git apply --check` and application gates remain authoritative during execution.

## Declared build arguments

- `-DCMAKE_TOOLCHAIN_FILE:FILEPATH={BuildFileDir}\cmake\toolchains\bcc64x-buildengine-cxx.cmake`
- `-DCMAKE_MAKE_PROGRAM:FILEPATH={Tool:ninja}`
- `-DCMAKE_INSTALL_PREFIX:PATH={InstallRoot}\packages\{LibraryId}\{LibraryVersion}`
- `-DCMAKE_INSTALL_INCLUDEDIR:STRING=include`
- `-DCMAKE_DEBUG_POSTFIX:STRING=d`
- `-DBUILD_SHARED_LIBS:BOOL=ON`
- `-DBUILDENGINE_BCC64X_WINSDK_INLINE:BOOL=ON`
- `-DBUILD_STATIC_LIBS:BOOL=OFF`
- `-DIMPORT_LIB_SUFFIX:STRING=`
- `-DBUILD_CURL_EXE:BOOL=OFF`
- `-DBUILD_EXAMPLES:BOOL=OFF`
- `-DBUILD_TESTING:BOOL=OFF`
- `-DBUILD_LIBCURL_DOCS:BOOL=OFF`
- `-DBUILD_MISC_DOCS:BOOL=OFF`
- `-DENABLE_CURL_MANUAL:BOOL=OFF`
- `-DCURL_ENABLE_EXPORT_TARGET:BOOL=ON`
- `-DCURL_USE_OPENSSL:BOOL=ON`
- `-DCURL_USE_SCHANNEL:BOOL=OFF`
- `-DENABLE_ARES:BOOL=OFF`
- `-DUSE_LIBIDN2:BOOL=OFF`
- `-DCURL_ZLIB:STRING=ON`
- `-DCURL_BROTLI:STRING=OFF`
- `-DCURL_ZSTD:STRING=OFF`
- `-DCURL_USE_PKGCONFIG:BOOL=OFF`
- `-DCURL_USE_CMAKECONFIG:BOOL=OFF`
- `-DCMAKE_FIND_PACKAGE_PREFER_CONFIG:BOOL=OFF`
- `-DOPENSSL_USE_STATIC_LIBS:BOOL=OFF`
- `-DZLIB_USE_STATIC_LIBS:BOOL=OFF`
- `-DCURL_USE_LIBPSL:BOOL=OFF`
- `-DCURL_USE_LIBSSH2:BOOL=OFF`
- `-DCURL_USE_LIBSSH:BOOL=OFF`
- `-DUSE_NGHTTP2:BOOL=OFF`
- `-DUSE_NGTCP2:BOOL=OFF`
- `-DUSE_QUICHE:BOOL=OFF`
- `-DCMAKE_BUILD_TYPE:STRING=Release`
- `-DCMAKE_C_FLAGS_RELEASE:STRING=-O2 -DNDEBUG`
- `-DCMAKE_INSTALL_LIBDIR:STRING=lib/Win64x/Release`
- `-DCMAKE_INSTALL_BINDIR:STRING=bin/Win64x/Release`
- `-DOPENSSL_INCLUDE_DIR:PATH={DependencyRoot:openssl}\include`
- `-DZLIB_INCLUDE_DIR:PATH={DependencyRoot:zlib}\include`
- `-DZLIB_LIBRARY:FILEPATH={DependencyRoot:zlib}\lib\Win64x\Release\libz.lib`
- `-DCMAKE_BUILD_TYPE:STRING=Debug`
- `-DCMAKE_C_FLAGS_DEBUG:STRING=-O0`
- `-DCMAKE_INSTALL_LIBDIR:STRING=lib/Win64x/Debug`
- `-DCMAKE_INSTALL_BINDIR:STRING=bin/Win64x/Debug`
- `-DZLIB_LIBRARY:FILEPATH={DependencyRoot:zlib}\lib\Win64x\Debug\libzd.lib`

## Native validation

Run the normal version-specific BuildEngine lifecycle and inspect source, build, tests, validation, install, metadata, publish, documentation and ready evidence. Verify the dynamic DLL/import-library naming, dependency closure and consumer smokes; do not infer success from the source review.
