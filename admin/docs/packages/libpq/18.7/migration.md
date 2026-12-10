# libpq 18.7: BCC64X migration and integration record

[TOC|Content]

**Contract identity:** `libpq@18.7` · **Category:** database · **Target:** RAD Studio 13 / native BCC64X / Win64x.

**Status (10 December 2026):** source-level integration review; native build, archive extraction, upstream test, installation, ABI and consumer smoke results **[not verified]**. No PASS evidence is claimed. This coordinate is added alongside `libpq@18.6`, whose declaration and dependencies remain unchanged.

## Source and reproducibility

- [Upstream source tree](https://github.com/postgres/postgres/tree/REL_18_7)
- [Official source archive](https://ftp.postgresql.org/pub/source/v18.7/postgresql-18.7.tar.bz2)
- SHA-256: `441dfae4280cae3e0425e5f876f80559fb0731c140f1aae22b3e5a54d0411bfd`
- [Previous integration guide](/package/libpq/18.6/migration)

The declared archive extraction root and the following source gates are checked by BuildEngine. Source file positions were inspected in the tagged upstream repository; archive bytes were not downloaded in the review environment.

- `COPYRIGHT`
- `meson.build`
- `meson_options.txt`
- `src\interfaces\libpq\libpq-fe.h`
- `src\interfaces\libpq\libpq-events.h`
- `src\interfaces\libpq\meson.build`
- `src\include\postgres_ext.h`

## Dependencies

**Direct dependencies:** `openssl@3.5.10`, `zlib@1.4`.

```mermaid
flowchart LR
   N0["libpq@18.7"]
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

Native PostgreSQL Meson libpq-only build with the existing managed toolchain, OpenSSL 3.5.10 and zlib 1.4. The setjmp/glob, keepalive, SSPI header conflict and WinSock link patches have been checked against REL_18_7. The existing WinSock bridge is unchanged; the version-specific Meson native file still selects bcc64x-windres.exe. The archive digest is published at https://ftp.postgresql.org/pub/latest/postgresql-18.7.tar.bz2.sha256 and also at https://apt.postgresql.org/pub/latest/postgresql-18.7.tar.bz2.sha256.

The existing Win64x Debug/Release configuration, BCC64X toolchain, dynamic runtime, install/publish contract and consumer-smoke gates are retained. The XML declaration is the normative integration contract; no existing coordinate is superseded by this registration.

## Version-specific patches and adapters

- `admin/patches/libpq/18.7/bcc64x-setjmp-glob.patch`
- `admin/patches/libpq/18.7/bcc64x-keepalive-prototype.patch`
- `admin/patches/libpq/18.7/bcc64x-ntsecapi-conflict.patch`
- `admin/patches/libpq/18.7/bcc64x-winsock-link.patch`
- `admin/patches/libpq/18.7/bcc64x-native.ini`

Patch contexts were checked against the new tagged source, with sequential application considered where patches share a file. BuildEngine's `git apply --check` and application gates remain authoritative during execution.

## Declared build arguments

- `-Dssl=openssl`
- `-Dzlib=enabled`
- `-Dreadline=disabled`
- `-Dicu=disabled`
- `-Dldap=disabled`
- `-Dgssapi=disabled`
- `-Dlibcurl=disabled`
- `-Dnls=disabled`
- `-Ddocs=disabled`
- `-Ddocs_pdf=disabled`
- `-Dtap_tests=disabled`
- `-DPERL={Tool:perl}`
- `-Dextra_include_dirs={DependencyRoot:openssl}\include,{DependencyRoot:zlib}\include`
- `-Dextra_lib_dirs={BuildRoot}\packages\{LibraryId}\{LibraryVersion}\{Configuration}\compat-lib,{DependencyRoot:openssl}\lib\Win64x\{Configuration},{DependencyRoot:zlib}\lib\Win64x\{Configuration}`
- `-DPostgreSQL_INCLUDE_DIR:PATH={ConsumerRoot}\include`
- `-DPostgreSQL_LIBRARY:FILEPATH={ConsumerRoot}\lib\libpq.lib`

## Native validation

Run the normal version-specific BuildEngine lifecycle and inspect source, build, tests, validation, install, metadata, publish, documentation and ready evidence. Verify the dynamic DLL/import-library naming, dependency closure and consumer smokes; do not infer success from the source review.
