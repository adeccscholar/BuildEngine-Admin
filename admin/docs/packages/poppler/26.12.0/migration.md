# poppler 26.12.0: BCC64X migration and integration record

[TOC|Content]

**Contract identity:** `poppler@26.12.0` · **Category:** documentation · **Target:** RAD Studio 13 / native BCC64X / Win64x.

**Status (10 December 2026):** source-level integration review; native source acquisition, archive extraction, build, install, upstream tests where enabled, consumer smokes and ready state **[not verified]**. No new native PASS evidence is claimed. The previous version `poppler@26.11.0` remains unchanged and is not superseded.

## Source and reproducibility

- [Upstream source and release](https://gitlab.freedesktop.org/poppler/poppler/-/tree/poppler-26.12.0)
- [Official source archive](https://poppler.freedesktop.org/poppler-26.12.0.tar.xz)
- SHA-256: `1c15f3b4ce790e30bc3c4d32d98efb068a4d48701820ea377d257ced083be024`
- [Previous integration guide](/package/poppler/26.11.0/migration)

Source requirements:

- `CMakeLists.txt`
- `COPYING`
- `COPYING3`
- `poppler\PDFDoc.h`
- `poppler\GlobalParams.h`
- `splash\Splash.h`

## Dependencies and complete transitive closure

**Direct dependencies:** `zlib@1.4`, `freetype@2.15.0`, `harfbuzz@15.1.0`, `libjpeg-turbo@3.2.1`, `libpng@1.6.59`, `libtiff@4.7.2`, `win-iconv@0.0.8`.

```mermaid
flowchart LR
   N0["poppler@26.12.0"]
   N1["zlib@1.4"]
   N2["freetype@2.15.0"]
   N3["bzip2@1.0.8"]
   N4["brotli@1.2.1"]
   N5["libpng@1.6.59"]
   N6["harfbuzz@15.1.0"]
   N7["libjpeg-turbo@3.2.1"]
   N8["libtiff@4.7.2"]
   N9["win-iconv@0.0.8"]
   N0 --> N1
   N2 --> N1
   N2 --> N3
   N2 --> N4
   N5 --> N1
   N2 --> N5
   N2 --> N6
   N0 --> N2
   N0 --> N6
   N0 --> N7
   N0 --> N5
   N8 --> N1
   N8 --> N7
   N0 --> N8
   N0 --> N9
```

Each logical library ID resolves to exactly one version in this closure. Existing external stacks and older library contracts are not modified by this registration.

## Build and migration decisions

Retain the existing isolated Win32 font configuration, C++ wrapper, shared libraries, and managed dependencies. FreeType 2.15.0 explicitly depends on HarfBuzz 15.1.0, so Poppler must continue using HarfBuzz 15.1.0; selecting 15.2.0 directly would introduce conflicting versions in the closure. No existing FreeType or HarfBuzz version is changed. Both prior patches match the source contexts in the tagged upstream mirror https://github.com/sailfishos-mirror/poppler/tree/poppler-26.12.0. The official source tarball SHA-256 is corroborated by https://fossies.org/linux/misc/poppler-26.12.0.tar.xz/ and https://github.com/flathub/org.kde.okular.kirigami/blob/master/org.kde.okular.kirigami.json. The upstream CMake options for the preserved build profile remain available.

The existing native BCC64X runtime, Win64x Debug/Release product form, dependency resolution, install/publish contracts and consumer validation are retained unless a version-local change is described above.

## Version-specific patches

- `admin/patches/poppler/26.12.0/bcc64x-harfbuzz-cmake-config.patch`
- `admin/patches/poppler/26.12.0/bcc64x-clang-printf-attribute.patch`

The patch hunks were compared against exact source contexts in the new tagged source. BuildEngine's source application and verification gates remain authoritative during native execution.

## Declared build arguments

- `-DCMAKE_TOOLCHAIN_FILE:FILEPATH={BuildFileDir}\cmake\toolchains\bcc64x-buildengine-cxx.cmake`
- `-DCMAKE_MAKE_PROGRAM:FILEPATH={Tool:ninja}`
- `-DCMAKE_INSTALL_PREFIX:PATH={BuildRoot}\stage\packages\{LibraryId}\{LibraryVersion}\{Configuration}`
- `-DCMAKE_INSTALL_INCLUDEDIR:STRING=include`
- `-DCMAKE_INSTALL_LIBDIR:STRING=lib`
- `-DCMAKE_INSTALL_BINDIR:STRING=bin`
- `-DBUILDENGINE_HARFBUZZ_CONFIG_DIR:PATH={DependencyRoot:harfbuzz}\lib\Win64x\{Configuration}\cmake\harfbuzz`
- `-DBUILDENGINE_HARFBUZZ_INCLUDE_DIR:PATH={DependencyRoot:harfbuzz}\include`
- `-DBUILD_SHARED_LIBS:BOOL=ON`
- `-DCMAKE_CXX_SCAN_FOR_MODULES:BOOL=OFF`
- `-DFONT_CONFIGURATION:STRING=win32`
- `-DENABLE_CPP:BOOL=ON`
- `-DENABLE_UNSTABLE_API_ABI_HEADERS:BOOL=ON`
- `-DENABLE_UTILS:BOOL=OFF`
- `-DENABLE_GLIB:BOOL=OFF`
- `-DENABLE_QT5:BOOL=OFF`
- `-DENABLE_QT6:BOOL=OFF`
- `-DENABLE_BOOST:BOOL=OFF`
- `-DENABLE_BROTLI:BOOL=OFF`
- `-DENABLE_LIBOPENJPEG:BOOL=OFF`
- `-DENABLE_LCMS:BOOL=OFF`
- `-DENABLE_LIBCURL:BOOL=OFF`
- `-DENABLE_NSS3:BOOL=OFF`
- `-DENABLE_GPGME:BOOL=OFF`
- `-DENABLE_LIBJPEG:BOOL=ON`
- `-DENABLE_LIBTIFF:BOOL=ON`
- `-DBUILD_GTK_TESTS:BOOL=OFF`
- `-DBUILD_QT5_TESTS:BOOL=OFF`
- `-DBUILD_QT6_TESTS:BOOL=OFF`
- `-DBUILD_CPP_TESTS:BOOL=OFF`
- `-DBUILD_MANUAL_TESTS:BOOL=OFF`
- `-DRUN_GPERF_IF_PRESENT:BOOL=OFF`
- `-DENABLE_RELOCATABLE:BOOL=ON`
- `-DCMAKE_BUILD_TYPE:STRING=Release`
- `-DIconv_INCLUDE_DIR:PATH={DependencyRoot:win-iconv}\include`
- `-DIconv_LIBRARY:FILEPATH={DependencyRoot:win-iconv}\lib\Win64x\Release\libiconv.lib`
- `-DCMAKE_C_FLAGS_RELEASE:STRING=-O2 -DNDEBUG`
- `-DCMAKE_CXX_FLAGS_RELEASE:STRING=-O2 -DNDEBUG`
- `-DCMAKE_BUILD_TYPE:STRING=Debug`
- `-DIconv_LIBRARY:FILEPATH={DependencyRoot:win-iconv}\lib\Win64x\Debug\libiconv.lib`
- `-DCMAKE_C_FLAGS_DEBUG:STRING=-O0`
- `-DCMAKE_CXX_FLAGS_DEBUG:STRING=-O0`

## Native validation

Run the version-specific BuildEngine lifecycle and inspect source, build, test/validation, installation, metadata, publish, documentation, consumer evidence and ready state. The source review is not a native build result.
