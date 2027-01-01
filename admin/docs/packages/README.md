# BuildEngine Package Migration and Consumer Documentation

[TOC|Content]

This catalog contains **177 version-specific migration guides** from the public BuildEngine Administration repository. The complete library catalog and configuration are determined by the current `admin/build-libraries.xml`; a documentation page may describe a superseded version or a configuration that has not yet passed native BCC64X builds.

Each versioned guide documents the intended native C++Builder 13/BCC64X build profile, upstream integration, chosen dependencies, CMake or other build settings, patch decisions, installation artifacts, runtime boundaries and consumer evidence. **The contract describes what should happen, not proof that it happened successfully.**

The XML catalog of 10 December 2026 contained 175 version records; ten then-registered coordinates did not have a version-specific guide in this index. All thirteen new registrations of 10 December 2026 have version-specific guides; the libpqxx 8.0.2 guide records its explicitly requested rebuild against libpq 18.7 and preserves historical notes.

## Versioned package guides

### ai

- [qwentts.cpp f7e9ad57](/package/qwentts.cpp/f7e9ad57/migration)

### archive

- [libarchive 3.8.10](/package/libarchive/3.8.10/migration)
- [libarchive 3.8.11](/package/libarchive/3.8.11/migration)
- [libarchive 3.8.9](/package/libarchive/3.8.9/migration)
- [libzip 1.11.4](/package/libzip/1.11.4/migration)
- [libzip 1.12.1](/package/libzip/1.12.1/migration)
### compression

- [brotli 1.2.0](/package/brotli/1.2.0/migration)
- [brotli 1.2.1](/package/brotli/1.2.1/migration)
- [bzip2 1.0.8](/package/bzip2/1.0.8/migration)
- [directstorage-gdeflate 9352da00](/package/directstorage-gdeflate/9352da00/migration)
- [libdeflate 1.26](/package/libdeflate/1.26/migration)
- [libdeflate 1.27](/package/libdeflate/1.27/migration)
- [libdeflate-gdeflate 1.8-8ba9502f](/package/libdeflate-gdeflate/1.8-8ba9502f/migration)
- [lz4 1.10.0](/package/lz4/1.10.0/migration)
- [lz4 1.11.0](/package/lz4/1.11.0/migration)
- [xz 5.8.3](/package/xz/5.8.3/migration)
- [xz 5.8.4](/package/xz/5.8.4/migration)
- [xz 5.8.5](/package/xz/5.8.5/migration)
- [zlib 1.3.2](/package/zlib/1.3.2/migration)
- [zlib 1.4](/package/zlib/1.4/migration)
- [zstd 1.5.7](/package/zstd/1.5.7/migration)
- [zstd 1.6.0](/package/zstd/1.6.0/migration)
### concurrency

- [llvm-openmp 20.1.7](/package/llvm-openmp/20.1.7/migration)
- [onetbb 2023.1.0](/package/onetbb/2023.1.0/migration)
- [onetbb 2023.2.0](/package/onetbb/2023.2.0/migration)
### core

- [abseil 20260817.0](/package/abseil/20260817.0/migration)
### data

- [expat 2.10.0](/package/expat/2.10.0/migration)
- [expat 2.11.0](/package/expat/2.11.0/migration)
- [expat 2.8.4](/package/expat/2.8.4/migration)
- [expat 2.9.0](/package/expat/2.9.0/migration)
- [fast_float 8.2.3](/package/fast_float/8.2.3/migration)
- [fast_float 8.3.3](/package/fast_float/8.3.3/migration)
- [fmt 12.2.0](/package/fmt/12.2.0/migration)
- [libxml2 2.15.3](/package/libxml2/2.15.3/migration)
- [libxml2 2.15.4](/package/libxml2/2.15.4/migration)
- [nlohmann-json 3.12.0](/package/nlohmann-json/3.12.0/migration)
- [openxlsx 0.5.1](/package/openxlsx/0.5.1/migration)
- [pugixml 1.16](/package/pugixml/1.16/migration)
- [xerces-c 3.3.0](/package/xerces-c/3.3.0/migration)
- [xmp-toolkit 7.0.0](/package/xmp-toolkit/7.0.0/migration)
### database

- [libpq 18.6](/package/libpq/18.6/migration)
- [libpq 18.7](/package/libpq/18.7/migration)
- [libpqxx 8.0.2](/package/libpqxx/8.0.2/migration)
- [mariadb-connector-c 3.4.11](/package/mariadb-connector-c/3.4.11/migration)
- [sqlite 3.53.4](/package/sqlite/3.53.4/migration)
- [sqlite 3.54.1](/package/sqlite/3.54.1/migration)
- [sqlite 3.55.0](/package/sqlite/3.55.0/migration)
### documentation

- [cmark-gfm 0.29.0.gfm.13](/package/cmark-gfm/0.29.0.gfm.13/migration)
- [pdfium 2025.11.19](/package/pdfium/2025.11.19/migration)
- [podofo 1.1.1](/package/podofo/1.1.1/migration)
- [podofo 1.1.2](/package/podofo/1.1.2/migration)
- [poppler 26.09.0](/package/poppler/26.09.0/migration)
- [poppler 26.11.0](/package/poppler/26.11.0/migration)
- [poppler 26.12.0](/package/poppler/26.12.0/migration)
- [qpdf 12.4.1](/package/qpdf/12.4.1/migration)
- [qpdf 12.4.2](/package/qpdf/12.4.2/migration)
- [qpdf 12.4.3](/package/qpdf/12.4.3/migration)
### foundation

- [boost 1.92.0](/package/boost/1.92.0/migration)
- [cppwinrt 3.0.260818.1](/package/cppwinrt/3.0.260818.1/migration)
- [gflags 2.3.1](/package/gflags/2.3.1/migration)
- [glog 0.7.1](/package/glog/0.7.1/migration)
- [wil 1.0.260126.7](/package/wil/1.0.260126.7/migration)
- [winmd 0f1eae3b](/package/winmd/0f1eae3b/migration)
- [xtl 0.8.0](/package/xtl/0.8.0/migration)
### graphics

- [glslang 16.7.0](/package/glslang/16.7.0/migration)

- [shaderc 2026.4](/package/shaderc/2026.4/migration)

- [agg 2.6](/package/agg/2.6/migration)
- [assimp 6.0.6](/package/assimp/6.0.6/migration)
- [bitmapplusplus 1.1.1](/package/bitmapplusplus/1.1.1/migration)
- [box2d 3.2.0](/package/box2d/3.2.0/migration)
- [directx-headers 1.619.1](/package/directx-headers/1.619.1/migration)
- [directxmesh 1.7.2](/package/directxmesh/1.7.2/migration)
- [directxtk12 1.6.6](/package/directxtk12/1.6.6/migration)
- [dng-sdk 1.7.1.2802](/package/dng-sdk/1.7.1.2802/migration)
- [dxc 1.9.2609](/package/dxc/1.9.2609/migration)
- [glew 2.3.1](/package/glew/2.3.1/migration)
- [glslang 16.6.0](/package/glslang/16.6.0/migration)
- [imgui 1.93.0](/package/imgui/1.93.0/migration)
- [implot 1.1](/package/implot/1.1/migration)
- [jolt-physics 5.7.0](/package/jolt-physics/5.7.0/migration)
- [lcms2 2.19.1](/package/lcms2/2.19.1/migration)
- [lcms2 2.20](/package/lcms2/2.20/migration)
- [libaom 3.15.1](/package/libaom/3.15.1/migration)
- [libaom 3.15.3](/package/libaom/3.15.3/migration)
- [libavif 1.4.2](/package/libavif/1.4.2/migration)
- [libgav1 0.20.0](/package/libgav1/0.20.0/migration)
- [libjxl 0.13.0](/package/libjxl/0.13.0/migration)
- [libwebp 1.6.0](/package/libwebp/1.6.0/migration)
- [libyuv r1924](/package/libyuv/r1924/migration)
- [miniaudio 0.11.26](/package/miniaudio/0.11.26/migration)
- [openal-soft 1.25.2](/package/openal-soft/1.25.2/migration)
- [opencv 5.0.0](/package/opencv/5.0.0/migration)
- [opencv 5.1.0](/package/opencv/5.1.0/migration)
- [opengl 26.2.1](/package/opengl/26.2.1/migration)
- [openjpeg 2.5.4](/package/openjpeg/2.5.4/migration)
- [piex 0.27](/package/piex/0.27/migration)
- [raygui 5.0](/package/raygui/5.0/migration)
- [raylib 6.0](/package/raylib/6.0/migration)
- [raylib 6.2](/package/raylib/6.2/migration)
- [recastnavigation 1.6.0](/package/recastnavigation/1.6.0/migration)
- [sdl2 2.32.10](/package/sdl2/2.32.10/migration)
- [sdl3 3.4.20](/package/sdl3/3.4.20/migration)
- [skia 144](/package/skia/144/migration)
- [skia 153](/package/skia/153/migration)
- [soil2 1.3.0](/package/soil2/1.3.0/migration)
- [spirv-cross vulkan-sdk-1.4.363.0](/package/spirv-cross/vulkan-sdk-1.4.363.0/migration)
- [spirv-headers v1.202609.0](/package/spirv-headers/v1.202609.0/migration)
- [spirv-tools 2026.4](/package/spirv-tools/2026.4/migration)
- [vtk 9.6.2](/package/vtk/9.6.2/migration)
- [vtk 9.7.2](/package/vtk/9.7.2/migration)
- [vulkan-headers 1.4.368](/package/vulkan-headers/1.4.368/migration)
- [vulkan-memory-allocator 3.4.0](/package/vulkan-memory-allocator/3.4.0/migration)
- [wuffs 0.3](/package/wuffs/0.3/migration)
- [zxing-cpp 3.1.1](/package/zxing-cpp/3.1.1/migration)
### image

- [directxtex 2.1.1](/package/directxtex/2.1.1/migration)
- [imath 3.2.3](/package/imath/3.2.3/migration)
- [leptonica 1.87.0](/package/leptonica/1.87.0/migration)
- [libjpeg-turbo 3.2.0](/package/libjpeg-turbo/3.2.0/migration)
- [libjpeg-turbo 3.2.1](/package/libjpeg-turbo/3.2.1/migration)
- [libpng 1.6.58](/package/libpng/1.6.58/migration)
- [libpng 1.6.59](/package/libpng/1.6.59/migration)
- [libtiff 4.7.2](/package/libtiff/4.7.2/migration)
- [openexr 3.5.4](/package/openexr/3.5.4/migration)
- [openjph 0.33.0](/package/openjph/0.33.0/migration)
- [zint 2.16.0](/package/zint/2.16.0/migration)
### math

- [ceres-solver 2.2.0](/package/ceres-solver/2.2.0/migration)
- [ceres-solver 2.3.0](/package/ceres-solver/2.3.0/migration)
- [cgal 6.2.1](/package/cgal/6.2.1/migration)
- [directxmath 3.21](/package/directxmath/3.21/migration)
- [eigen 5.0.1](/package/eigen/5.0.1/migration)
- [highway 1.4.0](/package/highway/1.4.0/migration)
- [hnswlib 0.9.0](/package/hnswlib/0.9.0/migration)
- [libigl 2.6.4](/package/libigl/2.6.4/migration)
- [matplotplusplus 1.2.2](/package/matplotplusplus/1.2.2/migration)
- [xsimd 13.2.0](/package/xsimd/13.2.0/migration)
- [xtensor 0.27.1](/package/xtensor/0.27.1/migration)
### middleware

- [ace 8.0.6](/package/ace/8.0.6/migration)
- [ace 8.0.8](/package/ace/8.0.8/migration)
- [tao 4.0.6](/package/tao/4.0.6/migration)
- [tao 4.0.8](/package/tao/4.0.8/migration)
### multimedia

- [srt 1.5.4](/package/srt/1.5.4/migration)

- [ffmpeg 8.1.4](/package/ffmpeg/8.1.4/migration)

### network

- [curl 8.21.0](/package/curl/8.21.0/migration)
- [curl 8.23.0](/package/curl/8.23.0/migration)
- [curl 8.24.0](/package/curl/8.24.0/migration)
### security

- [openssl 3.5.8](/package/openssl/3.5.8/migration)
- [openssl 3.5.9](/package/openssl/3.5.9/migration)
- [openssl 3.5.10](/package/openssl/3.5.10/migration)
### systems

- [detours 4.0.1](/package/detours/4.0.1/migration)
### testing

- [catch2 3.16.0](/package/catch2/3.16.0/migration)
- [catch2 3.16.1](/package/catch2/3.16.1/migration)
- [doctest 2.4.12](/package/doctest/2.4.12/migration)
- [google-benchmark 1.10.0](/package/google-benchmark/1.10.0/migration)
- [googletest 1.17.0](/package/googletest/1.17.0/migration)
- [googletest 1.18.0](/package/googletest/1.18.0/migration)
### text

- [freetype 2.14.3](/package/freetype/2.14.3/migration)
- [freetype 2.15.0](/package/freetype/2.15.0/migration)
- [graphite2 1.3.15](/package/graphite2/1.3.15/migration)
- [harfbuzz 14.4.0](/package/harfbuzz/14.4.0/migration)
- [harfbuzz 15.1.0](/package/harfbuzz/15.1.0/migration)
- [harfbuzz 15.2.0](/package/harfbuzz/15.2.0/migration)
- [icu 78.3](/package/icu/78.3/migration)
- [icu 79.1](/package/icu/79.1/migration)
- [simdutf 9.3.0](/package/simdutf/9.3.0/migration)
- [simdutf 9.3.3](/package/simdutf/9.3.3/migration)
- [teckit 2.5.13](/package/teckit/2.5.13/migration)
- [tesseract 5.5.3](/package/tesseract/5.5.3/migration)
- [tesseract 5.5.4](/package/tesseract/5.5.4/migration)
- [tesseract 5.5.5](/package/tesseract/5.5.5/migration)
- [win-iconv 0.0.8](/package/win-iconv/0.0.8/migration)

## Legacy, non-versioned notes

- `mariadb-connector-c/migration.md`

These legacy notes are retained for provenance and are not a substitute for version-specific contracts.

## Evidence and language requirements

A declared XML setting is not a passing build. A patch is evidence of a deliberate adaptation, not proof that every downstream target succeeded. PASS claims must refer to the exact source version, BCC64X build variant, installation and matching FSM/consumer evidence. Where that evidence is missing, use **[not verified]**.

All public server documentation, package migrations, news items and integration instructions are written in English. Keep original technical flags, path names, symbols and version identifiers unchanged when editing prose.

[Library catalog](/manual/libraries.md) · [Development news](/news/) · [Project story](/manual/story.md)

## Microsoft integration retrospective (28 November 2026)

The latest XML catalog declares 116 distinct library IDs and 152 retained versions. The guides above include the new Microsoft native packages, independent GDeflate fork, and DXC / C++/WinRT portability history. Full developer and reduced Windows Server 2025 completion was **operator-reported**; GPU showcase acceptance is a separate verification activity. [Read the engineering retrospective](/news/2026-11-28/).

### audio

- [libsndfile 1.2.2](/package/libsndfile/1.2.2/migration)

- [libsamplerate 0.2.2](/package/libsamplerate/0.2.2/migration)

- [signalsmith-stretch 1.4.0](/package/signalsmith-stretch/1.4.0/migration)

- [signalsmith-linear 0.6.6](/package/signalsmith-linear/0.6.6/migration)

- [pocketfft 2026.04.10](/package/pocketfft/2026.04.10/migration)

### ai

- [whisper.cpp 1.9.5](/package/whisper.cpp/1.9.5/migration)

- [llama.cpp 1.2.0](/package/llama.cpp/1.2.0/migration)

- [ggml 1.3.0](/package/ggml/1.3.0/migration)
