# pocketfft 2026.04.10 — native package integration

[TOC|Content]

Header-only multidimensional FFT for native VideoDubbing audio analysis; Gentoo snapshot version 2026.04.10; pinned original upstream source.

## Contract

Artifact: interface; license: BSD-3-Clause. Header-only; no DLL or static implementation archive.

Source: `<download url="https://github.com/mreineck/pocketfft/archive/32424d2067c2e8043dc646a4e49754b2b40cc549.tar.gz" archive="pocketfft-2026.04.10.tar.gz"/>`. A source tag is not an archive checksum.

## Direct dependencies

None declared.

## Build and consumer parameters

| Exact argument | Purpose |
|---|---|
| `-DPOCKETFFT_PACKAGE_ROOT:PATH={InstallRoot}\packages\{LibraryId}\{LibraryVersion}` | Explicit managed pocketfft package root binding; avoids ambient discovery. |

## Portability changes

No patch copy declared.

## Required installed artifacts

- `{InstallRoot}\packages\{LibraryId}\{LibraryVersion}\include\pocketfft_hdronly.h`
- `{InstallRoot}\packages\{LibraryId}\{LibraryVersion}\licenses\pocketfft\LICENSE.md`

## Consumer and evidence

Declared package smoke: `smokes\pocketfft\consumer`. See its source for exact assertions.

Operator reported completion in the earlier production run. No model or end-to-end performance result is implied.

[Current catalog](https://github.com/adeccscholar/BuildEngine-Admin/blob/main/admin/build-libraries.xml)
