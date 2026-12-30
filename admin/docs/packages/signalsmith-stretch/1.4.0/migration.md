# signalsmith-stretch 1.4.0 — native package integration

[TOC|Content]

Header-only pitch-preserving native audio time stretching; pinned upstream tree; requires Signalsmith Linear 0.6.6.

## Contract

Artifact: interface; license: MIT. Header-only; no DLL or static implementation archive.

Source: `<download url="https://github.com/Signalsmith-Audio/signalsmith-stretch/archive/refs/tags/1.4.0.tar.gz" archive="signalsmith-stretch-1.4.0.tar.gz"/>`. A source tag is not an archive checksum.

## Direct dependencies

- signalsmith-linear 0.6.6

## Build and consumer parameters

| Exact argument | Purpose |
|---|---|
| `-DSIGNALSMITH_STRETCH_PACKAGE_ROOT:PATH={InstallRoot}\packages\{LibraryId}\{LibraryVersion}` | Explicit managed signalsmith stretch package root binding; avoids ambient discovery. |
| `-DSIGNALSMITH_LINEAR_PACKAGE_ROOT:PATH={DependencyRoot:signalsmith-linear}` | Explicit managed signalsmith linear package root binding; avoids ambient discovery. |

## Portability changes

No patch copy declared.

## Required installed artifacts

- `{InstallRoot}\packages\{LibraryId}\{LibraryVersion}\include\signalsmith-stretch.h`
- `{InstallRoot}\packages\{LibraryId}\{LibraryVersion}\licenses\signalsmith-stretch\LICENSE.txt`

## Consumer and evidence

Declared package smoke: `smokes\signalsmith-stretch\consumer`. See its source for exact assertions.

Operator reported completion in the earlier production run. No model or end-to-end performance result is implied.

[Current catalog](https://github.com/adeccscholar/BuildEngine-Admin/blob/main/admin/build-libraries.xml)
