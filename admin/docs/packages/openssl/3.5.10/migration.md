# openssl 3.5.10: BCC64X migration and integration record

[TOC|Content]

**Contract identity:** `openssl@3.5.10` · **Category:** security · **Target:** RAD Studio 13 / native BCC64X / Win64x.

**Status (10 December 2026):** source-level integration review; native build, archive extraction, upstream test, installation, ABI and consumer smoke results **[not verified]**. No PASS evidence is claimed. This coordinate is added alongside `openssl@3.5.9`, whose declaration and dependencies remain unchanged.

## Source and reproducibility

- [Upstream source tree](https://github.com/openssl/openssl/tree/openssl-3.5.10)
- [Official source archive](https://github.com/openssl/openssl/releases/download/openssl-3.5.10/openssl-3.5.10.tar.gz)
- SHA-256: `809c73022dfbda5dc7c6c6908cb838d59cbbace61c02f4e6b5cbf0b3c456ca03`
- [Previous integration guide](/package/openssl/3.5.9/migration)

The declared archive extraction root and the following source gates are checked by BuildEngine. Source file positions were inspected in the tagged upstream repository; archive bytes were not downloaded in the review environment.

- `Configure`
- `LICENSE.txt`
- `Configurations\10-main.conf`
- `Configurations\shared-info.pl`
- `Configurations\windows-makefile.tmpl`

## Dependencies

**Direct dependencies:** `zlib@1.4`, `brotli@1.2.1`, `zstd@1.6.0`.

```mermaid
flowchart LR
   N0["openssl@3.5.10"]
   N1["zlib@1.4"]
   N2["brotli@1.2.1"]
   N3["zstd@1.6.0"]
   N0 --> N1
   N0 --> N2
   N0 --> N3
```

## Build and migration decisions

Native Perl Configure and JOM; BC-64X platform, shared/no-asm build, dynamic runtime and managed compression libraries. Five version-specific patches remain necessary for the Windows memory fence, linker response paths, external library names, QUIC WinSock declarations and PDB platform. The response-path and memory-barrier hunks have been located in the new source; the other contexts remain unchanged. The new OpenSSL coordinate consumes zstd 1.6.0; older OpenSSL coordinates are untouched.

The existing Win64x Debug/Release configuration, BCC64X toolchain, dynamic runtime, install/publish contract and consumer-smoke gates are retained. The XML declaration is the normative integration contract; no existing coordinate is superseded by this registration.

## Version-specific patches and adapters

- `admin/patches/openssl/3.5.10/bcc64x-memory-barrier.patch`
- `admin/patches/openssl/3.5.10/bcc64x-linker-response-paths.patch`
- `admin/patches/openssl/3.5.10/bcc64x-linker-external-libs.patch`
- `admin/patches/openssl/3.5.10/bcc64x-quic-winsock-inline.patch`
- `admin/patches/openssl/3.5.10/bcc64x-pdb-platform.patch`

Patch contexts were checked against the new tagged source, with sequential application considered where patches share a file. BuildEngine's `git apply --check` and application gates remain authoritative during execution.

## Native validation

Run the normal version-specific BuildEngine lifecycle and inspect source, build, tests, validation, install, metadata, publish, documentation and ready evidence. Verify the dynamic DLL/import-library naming, dependency closure and consumer smokes; do not infer success from the source review.
