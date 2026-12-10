# tesseract 5.5.5: BCC64X migration and integration record

[TOC|Content]

**Contract identity:** `tesseract@5.5.5` · **Category:** text · **Target:** RAD Studio 13 / native BCC64X / Win64x.

**Status (10 December 2026):** source-level integration review; native source acquisition, archive extraction, build, install, upstream tests where enabled, consumer smokes and ready state **[not verified]**. No new native PASS evidence is claimed. The previous version `tesseract@5.5.4` remains unchanged and is not superseded.

## Source and reproducibility

- [Upstream source and release](https://github.com/tesseract-ocr/tesseract/tree/5.5.5)
- [Official source archive](https://github.com/tesseract-ocr/tesseract/archive/4292f6890aa86ef64eba32090358f40f69dd6d28.zip)
- Upstream commit: `4292f6890aa86ef64eba32090358f40f69dd6d28`; archive SHA-256 **[not verified]**
- [Previous integration guide](/package/tesseract/5.5.4/migration)

Source requirements:

- `CMakeLists.txt`
- `include\tesseract\baseapi.h`
- `LICENSE`

## Dependencies and complete transitive closure

**Direct dependencies:** `leptonica@1.87.0`.

```mermaid
flowchart LR
   N0["tesseract@5.5.5"]
   N1["leptonica@1.87.0"]
   N2["zlib@1.4"]
   N3["libpng@1.6.59"]
   N4["libjpeg-turbo@3.2.1"]
   N5["libtiff@4.7.2"]
   N1 --> N2
   N3 --> N2
   N1 --> N3
   N1 --> N4
   N5 --> N2
   N5 --> N4
   N1 --> N5
   N0 --> N1
```

Each logical library ID resolves to exactly one version in this closure. Existing external stacks and older library contracts are not modified by this registration.

## Build and migration decisions

Use the immutable commit resolved from the official 5.5.5 release tag, following the prior commit-pinned ZIP convention. The new archive does not have a verified SHA-256 in this review, so no value is invented. Keep Leptonica 1.87.0 and its existing dependency closure, the native CLI/shared-library profile, and the same pinned English and German tessdata_fast sources. The runtime install patch is rebased to the new CMake install statements; optional training, OpenMP, TIFF, archive and curl integration remain disabled as in the predecessor. Keep both consumer and OCR smokes unchanged.

The existing native BCC64X runtime, Win64x Debug/Release product form, dependency resolution, install/publish contracts and consumer validation are retained unless a version-local change is described above.

## Version-specific patches

- `admin/patches/tesseract/5.5.5/bcc64x-runtime-install.patch`

The patch hunks were compared against exact source contexts in the new tagged source. BuildEngine's source application and verification gates remain authoritative during native execution.

## Declared build arguments

- `-DCMAKE_TOOLCHAIN_FILE:FILEPATH={BuildFileDir}\cmake\toolchains\bcc64x-buildengine-cxx.cmake`
- `-DCMAKE_MAKE_PROGRAM:FILEPATH={Tool:ninja}`
- `-DCMAKE_INSTALL_PREFIX:PATH={InstallRoot}\packages\{LibraryId}\{LibraryVersion}`
- `-DCMAKE_INSTALL_BINDIR:STRING=bin/Win64x/{Configuration}`
- `-DBUILD_SHARED_LIBS:BOOL=ON`
- `-DBUILD_TRAINING_TOOLS:BOOL=OFF`
- `-DBUILD_TESTS:BOOL=OFF`
- `-DOPENMP_BUILD:BOOL=OFF`
- `-DENABLE_NATIVE:BOOL=OFF`
- `-DENABLE_PRECOMPILED_HEADERS:BOOL=OFF`
- `-DENABLE_CCACHE:BOOL=OFF`
- `-DDISABLE_TIFF:BOOL=ON`
- `-DDISABLE_ARCHIVE:BOOL=ON`
- `-DDISABLE_CURL:BOOL=ON`
- `-DLeptonica_DIR:PATH={DependencyRoot:leptonica}\lib\Win64x\{Configuration}\cmake\leptonica`
- `-DCMAKE_PREFIX_PATH:PATH={DependencyRoot:leptonica}`
- `-DCMAKE_BUILD_TYPE:STRING=Release`
- `-DCMAKE_CXX_FLAGS_RELEASE:STRING=-O2 -DNDEBUG`
- `-DCMAKE_INSTALL_LIBDIR:STRING=lib/Win64x/Release`
- `-DCMAKE_BUILD_TYPE:STRING=Debug`
- `-DCMAKE_CXX_FLAGS_DEBUG:STRING=-O0`
- `-DCMAKE_INSTALL_LIBDIR:STRING=lib/Win64x/Debug`
- `-DLeptonica_DIR:PATH={DependencyRoot:leptonica}\lib\Win64x\Release\cmake\leptonica`
- `-DTesseract_DIR:PATH={InstallRoot}\packages\{LibraryId}\{LibraryVersion}\lib\Win64x\Release\cmake\tesseract`
- `-DOCR_TESSDATA_DIRECTORY:PATH={InstallRoot}\packages\{LibraryId}\{LibraryVersion}\share\tessdata`

## Native validation

Run the version-specific BuildEngine lifecycle and inspect source, build, test/validation, installation, metadata, publish, documentation, consumer evidence and ready state. The source review is not a native build result.
