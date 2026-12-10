# harfbuzz 15.2.0: BCC64X migration and integration record

[TOC|Content]

**Contract identity:** `harfbuzz@15.2.0` · **Category:** text · **Target:** RAD Studio 13 / native BCC64X / Win64x.

**Status (10 December 2026):** source-level integration review; native source acquisition, archive extraction, build, install, upstream tests where enabled, consumer smokes and ready state **[not verified]**. No new native PASS evidence is claimed. The previous version `harfbuzz@15.1.0` remains unchanged and is not superseded.

## Source and reproducibility

- [Upstream source and release](https://github.com/harfbuzz/harfbuzz/tree/15.2.0)
- [Official source archive](https://github.com/harfbuzz/harfbuzz/releases/download/15.2.0/harfbuzz-15.2.0.tar.xz)
- SHA-256: `e2ec49090744383cdbe7df808c1cedaafba06a97be8dc4211fe546ba585f12cb`
- [Previous integration guide](/package/harfbuzz/15.1.0/migration)

Source requirements:

- `CMakeLists.txt`
- `meson.build`
- `src\hb.h`
- `src\hb-subset.h`
- `src\hb-subset-serialize.h`
- `src\hb-subset-depend.h`
- `src\harfbuzz-config.cmake.in`
- `COPYING`

## Dependencies and complete transitive closure

**Direct dependencies:** none.

```mermaid
flowchart LR
   N0["harfbuzz@15.2.0"]

```

Each logical library ID resolves to exactly one version in this closure. Existing external stacks and older library contracts are not modified by this registration.

## Build and migration decisions

Retain the dependency-free shared core and subset profile; optional raster, vector, GPU, utilities, FreeType, ICU and other integrations remain disabled. The canonical BCC64X DLL names patch is rebased to the three exact CMake source contexts. CMake continues to install EXPORT harfbuzzConfig; keep the existing version-independent consumer config wrapper and package gates. The new upstream subset_project_headers includes hb-subset-depend.h, so the former manual header-copy workaround is no longer needed. Its installed-header requirement and both consumer smokes remain mandatory.

The existing native BCC64X runtime, Win64x Debug/Release product form, dependency resolution, install/publish contracts and consumer validation are retained unless a version-local change is described above.

## Version-specific patches

- `admin/patches/harfbuzz/15.2.0/bcc64x-canonical-dll-names.patch`

The patch hunks were compared against exact source contexts in the new tagged source. BuildEngine's source application and verification gates remain authoritative during native execution.

## Declared build arguments

- `-DCMAKE_TOOLCHAIN_FILE:FILEPATH={BuildFileDir}\cmake\toolchains\bcc64x-buildengine-cxx.cmake`
- `-DCMAKE_MAKE_PROGRAM:FILEPATH={Tool:ninja}`
- `-DCMAKE_INSTALL_PREFIX:PATH={InstallRoot}\packages\{LibraryId}\{LibraryVersion}`
- `-DCMAKE_INSTALL_INCLUDEDIR:STRING=include`
- `-DBUILD_SHARED_LIBS:BOOL=ON`
- `-DHB_HAVE_FREETYPE:BOOL=OFF`
- `-DHB_HAVE_CAIRO:BOOL=OFF`
- `-DHB_HAVE_GRAPHITE2:BOOL=OFF`
- `-DHB_HAVE_GLIB:BOOL=OFF`
- `-DHB_HAVE_ICU:BOOL=OFF`
- `-DHB_HAVE_GOBJECT:BOOL=OFF`
- `-DHB_HAVE_INTROSPECTION:BOOL=OFF`
- `-DHB_HAVE_UNISCRIBE:BOOL=OFF`
- `-DHB_HAVE_GDI:BOOL=OFF`
- `-DHB_HAVE_DIRECTWRITE:BOOL=OFF`
- `-DHB_BUILD_SUBSET:BOOL=ON`
- `-DHB_BUILD_RASTER:BOOL=OFF`
- `-DHB_BUILD_VECTOR:BOOL=OFF`
- `-DHB_BUILD_GPU:BOOL=OFF`
- `-DHB_BUILD_GPU_DEMO:STRING=OFF`
- `-DHB_BUILD_UTILS:BOOL=OFF`
- `-DCMAKE_BUILD_TYPE:STRING=Release`
- `-DCMAKE_C_FLAGS_RELEASE:STRING=-O2 -DNDEBUG`
- `-DCMAKE_CXX_FLAGS_RELEASE:STRING=-O2 -DNDEBUG`
- `-DCMAKE_INSTALL_LIBDIR:STRING=lib/Win64x/Release`
- `-DCMAKE_INSTALL_BINDIR:STRING=bin/Win64x/Release`
- `-DCMAKE_BUILD_TYPE:STRING=Debug`
- `-DCMAKE_C_FLAGS_DEBUG:STRING=-O0`
- `-DCMAKE_CXX_FLAGS_DEBUG:STRING=-O0`
- `-DCMAKE_DEBUG_POSTFIX:STRING=d`
- `-DCMAKE_INSTALL_LIBDIR:STRING=lib/Win64x/Debug`
- `-DCMAKE_INSTALL_BINDIR:STRING=bin/Win64x/Debug`
- `-Dharfbuzz_DIR:PATH={ConsumerRoot}\lib\Win64x\{Configuration}\cmake\harfbuzz`

## Native validation

Run the version-specific BuildEngine lifecycle and inspect source, build, test/validation, installation, metadata, publish, documentation, consumer evidence and ready state. The source review is not a native build result.
