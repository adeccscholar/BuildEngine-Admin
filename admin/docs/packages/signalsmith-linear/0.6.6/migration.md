# signalsmith-linear 0.6.6 — native package integration

[TOC|Content]

Pinned native Signalsmith FFT/STFT header dependency used by Signalsmith Stretch.

## Contract

Artifact: interface; license: MIT. Header-only; no DLL or static implementation archive.

Source: `<download url="https://github.com/Signalsmith-Audio/linear/archive/refs/tags/0.6.6.tar.gz" archive="signalsmith-linear-0.6.6.tar.gz"/>`. A source tag is not an archive checksum.

## Direct dependencies

None declared.

## Build and consumer parameters

| Exact argument | Purpose |
|---|---|
| `-DSIGNALSMITH_LINEAR_PACKAGE_ROOT:PATH={InstallRoot}\packages\{LibraryId}\{LibraryVersion}` | Explicit managed signalsmith linear package root binding; avoids ambient discovery. |

## Portability changes

No patch copy declared.

## Required installed artifacts

- `{InstallRoot}\packages\{LibraryId}\{LibraryVersion}\include\signalsmith-linear\stft.h`
- `{InstallRoot}\packages\{LibraryId}\{LibraryVersion}\include\signalsmith-linear\fft.h`

## Consumer and evidence

Declared package smoke: `smokes\signalsmith-linear\consumer`. See its source for exact assertions.

Operator reported completion in the earlier production run. No model or end-to-end performance result is implied.

[Current catalog](https://github.com/adeccscholar/BuildEngine-Admin/blob/main/admin/build-libraries.xml)
