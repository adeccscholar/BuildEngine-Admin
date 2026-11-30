# VTK 9.7.2 | Current managed architecture and migration record

**Current state as of 30 November 2026.** This section is normative for the current producer/consumer architecture. Dated sections below record the historical path, including superseded options, investigations and earlier **[not verified]** statements; they must not be read as the latest configuration.

## 30 November 2026 — VTK showcase GPU selection and remaining internal dependencies

The interactive scientific theater has a native Win32 **driver selection** (D3D12 / Zink / Softpipe) and a **D3D12 adapter selector** (automatic / Intel / NVIDIA). The first interactive managed-Mesa launch presents the selector before WGL initialization, and pressing **G** opens it again. Changing the selection restarts the process to avoid an unsupported in-process WGL driver switch. The requested selection is shown separately from `GL_VENDOR`, `GL_RENDERER`, `GL_VERSION` and the actual loaded `opengl32.dll`. If a managed-Mesa build loads Windows System32 OpenGL, its runtime diagnostic now fails instead of reporting a false GPU-selection success.

The showcase's managed-Mesa CMake branch now requires the explicit managed `OpenGL::OpenGL` package and checks `OpenGL_RUNTIME_DLL` and `OpenGL_GALLIUM_DLL`, matching the existing DirectX Prism integration. The managed `Release-Mesa` build is the primary GPU acceptance path; a separate system OpenGL build remains available for comparison. Both native BCC64X compilation and GPU/driver acceptance are **[not verified]** for these new changes.

**Remaining internal VTK third-party libraries:** VTK v9.7.2's upstream CMake modules for freetype, JPEG, LZ4, LZMA, PNG, pugixml, zlib and TIFF each declare an `EXTERNAL` target. Their currently active BuildEngine packages are `freetype@2.15.0`, `libjpeg-turbo@3.2.1`, `lz4@1.11.0`, `xz@5.8.4`, `libpng@1.6.59`, `pugixml@1.16`, `zlib@1.4` and `libtiff@4.7.2`. These eight migrations are **not yet enabled** in the VTK producer. Their imported-library names and per-configuration target exports must be matched explicitly before enabling their cache flags; in particular upstream VTK has custom `FindLZ4.cmake` and `FindLZMA.cmake` creating `LZ4::LZ4` and `LZMA::LZMA`, while BuildEngine exports `LZ4::lz4_shared` and `liblzma::liblzma`. Renaming DLLs or adding a cache switch without resolving the imported target contract would repeat the earlier migration failure.

## Purpose and boundaries

VTK 9.7.2 remains a shared BCC64X/Ninja/CMake product with Win64 Release and Debug packages. VTK's core, filter, imaging, OpenGL2 rendering, volume and interaction modules remain inside VTK. The seven newly externalized *third-party modules* are built once as independent, version-locked BuildEngine packages rather than rebuilt inside VTK. The independent packages retain their own upstream tests, smoke contracts, licenses, SBOM registrations and runtime identity. The BuildEngine scheduler and producer are not replaced or bypassed.

| VTK third-party module | Managed package | Exported target / producer contract |
| --- | --- | --- |
| `VTK::jsoncpp` | `jsoncpp@1.9.6` | `JsonCpp::JsonCpp`, CONFIG discovery |
| `VTK::verdict` | `verdict@1.4.5` | `Verdict::verdict` |
| `VTK::scn` | `scn@4.0.1` | `scn::scn`, depends on `fast_float@8.3.3` |
| `VTK::kissfft` | `kissfft@131.1.0` | `kissfft::kissfft` |
| `VTK::fmt` | `fmt@12.1.0` | `fmt::fmt` |
| `VTK::pegtl` | `pegtl@2.8.3` | `taocpp::pegtl` via VTK adapter, header-only |
| `VTK::loguru` | `loguru@2.2.0` | `loguru::loguru`, depends on fmt |

The other declared direct VTK dependencies remain `onetbb@2023.2.0`, `llvm-openmp@20.1.7`, `opengl@26.2.1`, and the pinned `fast_float` dependency for scn. The export surface must be validated in both Debug and Release.

## Effective producer CMake configuration

```cmake
-DVTK_USE_EXTERNAL:BOOL=OFF
-DVTK_MODULE_USE_EXTERNAL_VTK_jsoncpp:BOOL=ON
-DVTK_MODULE_USE_EXTERNAL_VTK_verdict:BOOL=ON
-DVTK_MODULE_USE_EXTERNAL_VTK_scn:BOOL=ON
-DVTK_MODULE_USE_EXTERNAL_VTK_kissfft:BOOL=ON
-DVTK_MODULE_USE_EXTERNAL_VTK_fmt:BOOL=ON
-DVTK_MODULE_USE_EXTERNAL_VTK_pegtl:BOOL=ON
-DVTK_MODULE_USE_EXTERNAL_VTK_loguru:BOOL=ON
```

The individual cache keys are derived from VTK's `VTK::<module>` names. Earlier settings such as `VTK_MODULE_USE_EXTERNAL_vtkjsoncpp` incorrectly used the *private library name* and had no effect. The `VTK_USE_EXTERNAL=OFF` switch only governs the default; it does not disable explicitly requested modules. The producer specifies exact `kissfft_DIR`, `loguru_DIR`, `fmt_DIR`, `JsonCpp_DIR`, `Verdict_DIR`, `scn_DIR`, `pegtl_DIR` and `FastFloat_DIR` paths under the BuildEngine install tree. No uncontrolled system package discovery is authorized.

## Version-bound adapters and immutable packages

The retained original BCC64X source compatibility patches remain confined to VTK 9.7.2. The external dependency adapters are:

- `managed-kissfft-loguru.patch`: external CMake targets for modules that were internal-only in the pinned VTK source.
- `managed-pegtl-target.patch`: reconcile upstream's `PEGTL::PEGTL` reference with the managed `taocpp::pegtl` target.
- `managed-jsoncpp-loguru-abi.patch`: require CONFIG-mode `JsonCpp` discovery pinned to `1.9.6`; adapt VTK's printf/`va_list` logging to the managed loguru 2.2.0 fmt-mode interface and use compatible format strings.

The corresponding `git apply --check` / `git apply` actions execute inside the source stage. Do not patch global loguru or JsonCpp library packages to hide a VTK-specific mismatch, suppress compilation errors, add MSVC/ATL/WRL tooling, or replace native CMake with Python glue.

## Exported CMake package and runtime validation

Exporting a `VTK::` target that references `fmt::fmt`, `scn::scn` or `kissfft::kissfft` is not sufficient. Every downstream installed-package consumer must also be able to locate its imported CMake target using the exact managed dependency configuration. This includes all four VTK package smoke configurations: consumer/Debug, consumer/Release, rendering/Debug and rendering/Release. All four entries now receive the eight exact package `*_DIR` values listed above.

`BuildEngine-Tests/vtk-visualization` is the full interactive acceptance consumer. It obtains its complete active dependency closure using `adecc_package_dependency_roots(VTK_DEPENDENCY_ROOTS vtk)`, imports only the installed VTK package, and stages the exact recursively resolved PE DLL imports. Its forbidden DLL contract rejects the former VTK-private `libvtkjsoncpp-9.7.dll`, `libvtkverdict-9.7.dll`, `libvtkscn-9.7.dll`, `libvtkkissfft-9.7.dll`, `libvtkfmt-9.7.dll` and `libvtkloguru-9.7.dll`. PEGTL and fast_float are header-only; they do not require corresponding runtime DLLs. Other VTK-private packages, such as PNG, FreeType, image and compression implementations, are **not** part of this seven-module migration.

The VTK producer must publish a consistent Release/Debug package, the four installed-package smokes must compile and run, and the showcase must complete runtime-closure and interactive GPU acceptance. Do not equate a successful VTK producer build alone with a successful consumer integration. Do not manually remove a still-imported DLL. A software OpenGL renderer is a separate GPU/backend concern, unrelated to JsonCpp or loguru provenance.

## Verification status and next acceptance gate

| Evidence | Last inspected result |
| --- | --- |
| Independent packages | Version-pinned and catalog-registered; individual validation documented in their own package histories |
| VTK producer Debug/Release | **PASS** configure, compile, install and publish, 30 November 2026 |
| Source adapters for JsonCpp/loguru | Both compile in the inspected successful producer build |
| Four installed VTK smoke configurations | **FAIL** in last inspected native run: absent external CMake target discovery; configuration subsequently corrected |
| Retested smokes with the eight explicit package roots | **[not verified]** |
| Showcase's 7-package external runtime closure and graphics rendering | **[not verified]** |
| Distinct Windows system GL vs managed Mesa/Intel/NVIDIA/Zink | **[not verified]** for this VTK showcase |

This document preserves historical changes, including the incorrect option names and temporary failures, for reproducibility. **The current catalog and newest entries above take precedence over historical narrative.** See the showcase's [Build and acceptance guide](https://github.com/adeccscholar/BuildEngine-Tests/blob/main/vtk-visualization/build.md) for copy-ready individual one-line CMake, CTest, install, renderer diagnostic and application commands.

---

## Historical migration notes (chronological records, may contain superseded configuration)

## 10 November 2026 — Rendering smoke: concrete GPU mapper factory type

The installed-package rendering smoke reached runtime with VTK 9.7.2, the OpenGL2 renderer, and the interaction/axes/text/PNG checks passing; the `volume` check alone failed (three checks passed, one failed, process exit 1, no stderr). The smoke compared `vtkGPUVolumeRayCastMapper::New()`'s runtime class name against `vtkGPUVolumeRayCastMapper`. In upstream VTK 9.7.2 this is an abstract object-factory creation path: `RenderingVolumeOpenGL2` registers `vtkOpenGLGPUVolumeRayCastMapper` as the concrete backend override. Therefore the previous exact base-class name comparison was not an appropriate success condition for OpenGL GPU volume rendering.

The rendering smoke now checks `theRayCaster->IsA("vtkOpenGLGPUVolumeRayCastMapper") != 0` and includes `theRayCaster->GetClassName()` in the check detail. This asserts selection of the OpenGL-specific mapper and preserves the existing installed-package linkage test. No library source, build profile, module configuration, or revision timestamp changes are required; this is a smoke-only correction. The real GPU rendering and screenshot test remains separate from this no-graphics-context smoke.

**Evidence:** The supplied smoke-validation log recorded `version=PASS`, `opengl2=PASS`, `volume=FAIL`, `ui-image=PASS`. Runtime confirmation of the corrected smoke remains **[not verified]** until the next Windows/BCC64X run.

---

## 10 November 2026 — Optional Direct3D interoperability for Win32 OpenGL2

The native BCC64X Release log successfully linked `vtkCommonCore` and `vtkIOXML`. Its remaining compilation failure was `vtkWin32OpenGLDXRenderWindow.cxx` at build step 2202/2459 because `winrt/wrl/def.h` rejected the compiler with `WRL requires compiler version 16.00 or greater`. This is the optional OpenGL/Direct3D 11 interop window, not the ordinary Windows WGL renderer.

The VTK 9.7.2 version-bound patch `bcc64x-opengl-dx-interop.patch` introduces `VTK_USE_WIN32_OPENGL_DX_INTEROP` as a dependent CMake option with an upstream-compatible default of `ON`. It conditionally registers the interop class, its DirectX D3D11/DXGI linkage, and its dedicated test. The BCC64X build explicitly configures `-DVTK_USE_WIN32_OPENGL_DX_INTEROP:BOOL=OFF`. `VTK_USE_WIN32_OPENGL`, `RenderingOpenGL2`, `RenderingVolume`, and `RenderingVolumeOpenGL2` remain enabled. The existing SDK WRL include-path patch is now conditional on interop as well; a regular Win32 OpenGL renderer does not require the WinRT WRL headers. No simulated MSVC version or global compiler workaround is used.

The source stage copies the patch from `admin/patches/vtk/9.7.2/`, checks it using `git apply --check`, and then applies it after the three existing BCC64X VTK patches. The VTK library revision timestamp was advanced to `2026-11-10T13:35:00Z` to invalidate the previous source stage for Debug and Release. Source-level CMake anchors were inspected against the VTK v9.7.2 tag. Native Windows/BCC64X compilation, linking, installed-package smokes, and actual GPU volume rendering remain **[not verified]** until subsequent build and runtime evidence is available.

---

## Updated BuildEngine contract (10 November 2026)

**Declared configuration; no new test PASS.**

### Complete transitive dependencies

```mermaid
flowchart LR
   N0["vtk 9.7.2"]
   N1["onetbb 2023.2.0"]
   N2["llvm-openmp 20.1.7"]
   N0 --> N1
   N0 --> N2
```

Direct: `onetbb@2023.2.0`, `llvm-openmp@20.1.7`

### Current configuration

- `-DCMAKE_TOOLCHAIN_FILE:FILEPATH={BuildFileDir}\cmake\toolchains\bcc64x-buildengine-cxx.cmake`
- `-DCMAKE_MAKE_PROGRAM:FILEPATH={Tool:ninja}`
- `-DCMAKE_INSTALL_PREFIX:PATH={BuildRoot}\stage\packages\{LibraryId}\{LibraryVersion}\{Configuration}`
- `-DCMAKE_INSTALL_INCLUDEDIR:STRING=include`
- `-DCMAKE_INSTALL_LIBDIR:STRING=lib/win64/{Configuration}`
- `-DCMAKE_INSTALL_BINDIR:STRING=bin/win64/{Configuration}`
- `-DBUILD_SHARED_LIBS:BOOL=ON`
- `-DVTK_BUILD_TESTING:BOOL=OFF`
- `-DVTK_USE_PCH:BOOL=OFF`
- `-DVTK_GROUP_ENABLE_StandAlone:STRING=DONT_WANT`
- `-DVTK_GROUP_ENABLE_Rendering:STRING=DONT_WANT`
- `-DVTK_GROUP_ENABLE_Web:STRING=DONT_WANT`
- `-DVTK_GROUP_ENABLE_MPI:STRING=DONT_WANT`
- `-DVTK_MODULE_ENABLE_VTK_CommonCore:STRING=YES`
- `-DVTK_MODULE_ENABLE_VTK_CommonDataModel:STRING=YES`
- `-DVTK_MODULE_ENABLE_VTK_FiltersCore:STRING=YES`
- `-DVTK_SMP_IMPLEMENTATION_TYPE:STRING=TBB`
- `-DVTK_SMP_ENABLE_TBB:BOOL=ON`
- `-DVTK_SMP_ENABLE_OPENMP:BOOL=ON`
- `-DTBB_DIR:PATH={DependencyRoot:onetbb}\lib\win64\{Configuration}\cmake\TBB`
- `-DCMAKE_PREFIX_PATH:PATH={DependencyRoot:onetbb}`
- `-DOpenMP_CXX_FLAGS:STRING=-fopenmp`
- `-DOpenMP_CXX_LIB_NAMES:STRING=omp`
- `-DOpenMP_omp_LIBRARY:FILEPATH={DependencyRoot:llvm-openmp}\lib\win64\{Configuration}\libomp.lib`
- `-DVTK_WRAP_PYTHON:BOOL=OFF`
- `-DVTK_WRAP_JAVA:BOOL=OFF`
- `-DCMAKE_BUILD_TYPE:STRING=Release`
- `-DCMAKE_C_FLAGS_RELEASE:STRING=-O2 -DNDEBUG`
- `-DCMAKE_CXX_FLAGS_RELEASE:STRING=-O2 -DNDEBUG`
- `-DCMAKE_BUILD_TYPE:STRING=Debug`
- `-DCMAKE_C_FLAGS_DEBUG:STRING=-O0`
- `-DCMAKE_CXX_FLAGS_DEBUG:STRING=-O0`
- `-DVTK_DIR:PATH={InstallRoot}\packages\{LibraryId}\{LibraryVersion}\lib\win64\{Configuration}\cmake\vtk-9.7`
- `-DVTK_DIR:PATH={InstallRoot}\packages\{LibraryId}\{LibraryVersion}\lib\win64\{Configuration}\cmake\vtk-9.7`

---

## 10 November 2026 — Installed consumer CMake dependency discovery

The installed VTK 9.7.2 Release consumer reached CMake configuration but failed before building: the exported `vtk-9.7/FindTBB.cmake` reported `Could NOT find TBB (missing: TBB_DIR)` and `Required library TBB not found`. The smoke already supplied `VTK_DIR` and managed dependency roots in `CMAKE_PREFIX_PATH`, but the oneTBB package uses the configuration-specific `lib/win64/<Configuration>/cmake/TBB` directory rather than an ordinary default CMake package layout. VTK's own producer configuration and the oneTBB consumer already specify this exact `TBB_DIR` path.

Both VTK 9.7.2 package smokes (Release and Debug) now pass the managed `TBB_DIR` using `{DependencyRoot:onetbb}` and `{Configuration}`. They also forward the same OpenMP C++ discovery settings as the VTK producer (`OpenMP_CXX_FLAGS=-fopenmp`, `OpenMP_CXX_LIB_NAMES=omp`, and `OpenMP_omp_LIBRARY` pointing to the matching `llvm-openmp` runtime). No installed package, compiler, library source, module selection, or global CMake search path is changed.

**Scope evidence:** This is a smoke-only configuration fix. The library revision timestamp is intentionally unchanged so completed VTK source/build/install work can be reused; the failed consumer smoke has no successful completion evidence and is eligible for retry. The updated Release/Debug smoke outcome is **[not verified]** until the Windows run completes.

## 10 November 2026 — OpenGL2 and volume-rendering expansion

The BuildEngine 9.7.2 profile was expanded from a headless-only core subset to a genuine Windows WGL rendering profile. Enabled modules explicitly include `RenderingCore`, `RenderingOpenGL2`, `RenderingFreeType`, `RenderingVolume`, `RenderingVolumeOpenGL2`, `RenderingAnnotation`, `InteractionStyle`, `FiltersSources`, `IOImage` and `ImagingCore`. Required companion modules are resolved through VTK's native module dependency graph, while Web, MPI, and unnecessary full-group enablement remain disabled.

Direct BuildEngine dependencies: `onetbb@2023.2.0`, `llvm-openmp@20.1.7`, `opengl@26.2.1`. The installed Mesa 26.2.1 package supplies a pinned Windows WGL OpenGL import library through `OPENGL_gl_LIBRARY`; it is a software-rasterizer distribution, **not proof of hardware-accelerated rendering**. VTK 9.7.2's OpenGL2 modules internally use GLAD, so GLEW is not a VTK producer dependency. For the native interactive application the locally deployed Mesa `opengl32.dll` must be excluded if the system ICD/GPU is intended; an explicit optional software-Mesa deployment remains available for diagnostics. No untracked SDK import library is introduced.

For both Debug and Release, installation now requires the OpenGL2, volume, interaction, PNG I/O, filtering, text, and annotation module DLLs and import libraries. Dedicated installed-package `rendering` smokes resolve the same exact oneTBB, OpenMP, OpenGL and VTK paths as the producer and validate construction and linkage of the rendering components without requiring a graphics desktop. The separate `BuildEngine-Tests/vtk-visualization` project covers actual interactive rendering, PNG capture, analytic surface validation, multiple SMP backends and configurable load tests.

The library revision timestamp advanced from `2026-11-10T02:11:05Z` to `2026-11-10T02:45:00Z` so the FSM rebuilds both variants with new module targets. All native BCC64X rendering/link/runtime results remain **[not verified]** until a Windows run and actual GPU screenshots are obtained.

## 10 November 2026 — Bundled Verdict and implicit-array template exports

Debug failed linking `FiltersVerdict` with the missing `vtkverdict::tri_area(int, double const (*)[3])` symbol; Release failed linking `IOXML` with the missing `vtkAffineArray<long long>::NewInstance() const` symbol. Both failures arise at DLL/module boundaries after enabling additional VTK rendering dependencies.

The bundled Verdict header selects `dllexport` based on `verdict_EXPORTS`, while its CMake target is named `vtkverdict`. The version-bound patch adds `vtk_module_compile_definitions(VTK::verdict PRIVATE verdict_EXPORTS)` only for Windows shared builds so the Verdict producer exports its complete public API rather than individual patched functions.

`vtkImplicitArrayTypeMacro` creates an inline `NewInstance()` accessor returning `vtkAOSDataArrayTemplate<ValueType>*`. The patch introduces dedicated out-of-line macro variants in `vtkSetGet.h` and `vtkImplicitArray.h` and selects them only for `vtkAffineArray`, `vtkConstantArray`, and `vtkStructuredPointArray`. These classes define the member outside the class, retaining the same AOS-array semantics while allowing the CommonCore explicit template instantiation to export its symbol. Other VTK classes and type macros remain unchanged. This is applied after the existing FastDownCast patch.

Source checks: six source files are structurally checked against upstream VTK v9.7.2 and the prior FastDownCast patch. The VTK source revision advances from `2026-11-10T02:45:00Z` to `2026-11-10T04:55:00Z` so the FSM re-extracts before rebuilding Debug and Release. No global warning flags or alternate toolchains are added. Native BCC64X compilation, DLL exports, and downstream links remain **[not verified]**.

## 10 November 2026 — Correct invalid Verdict patch EOF context

The previous `bcc64x-verdict-newinstance.patch` erroneously used the Verdict `vtkverdict/CMakeLists.txt` hunk range `@@ -25,5 +25,10 @@`, including a nonexistent blank context line after the source's last newline. Upstream VTK 9.7.2 ends the file at line 28 (`HEADERS_SUBDIR "vtkverdict")`). BuildEngine therefore stopped at `verdict-newinstance-patch-check` before any compile step.

The hunk is now `@@ -25,4 +25,9 @@` without the trailing phantom context line. The actual `verdict_EXPORTS` CMake change and every other patch hunk remain unchanged. The failing original patch and corrected hunk were both exercised with real `git apply --check --no-index --whitespace=nowarn` against the original 28-line VTK CMake file: original **FAIL**, corrected **PASS**. The VTK library revision advances from `2026-11-10T04:55:00Z` to `2026-11-10T04:56:00Z` to invalidate the source scope.

The complete VTK source/build and native Windows/BCC64X compiler and linker outcomes remain **[not verified]**.

## 10 November 2026 — Fix unsupported Verdict CMake function

The VTK 9.7.2 Release and Debug configurations stopped at `ThirdParty/verdict/vtkverdict/CMakeLists.txt:32`. The source patch had introduced `vtk_module_compile_definitions(VTK::verdict PRIVATE verdict_EXPORTS)`, but upstream VTK 9.7.2 provides **`vtk_module_definitions`**, not `vtk_module_compile_definitions`. This was an error in the previous integration patch, before compilation could begin.

The Verdict patch now calls `vtk_module_definitions(VTK::verdict PRIVATE verdict_EXPORTS)`, the actual VTK 9.7.2 API, which forwards private compile definitions to the underlying module target. This retains the intended producer `dllexport` behavior without modifying the Verdict implementation or any compiler-wide setting. The upstream `CMake/vtkModule.cmake` signature and its `target_compile_definitions` delegation were inspected; full Windows BCC64X configure/build/link remains **[not verified]**.

The VTK source revision advances from `2026-11-10T04:56:00Z` to `2026-11-10T04:57:00Z` to invalidate the previous source-stage evidence and reapply the corrected patch. No unrelated packages are invalidated.

## 10 November 2026 — NewInstance return type correction

The native BCC64X Debug and Release builds failed with `E4010` in `vtkArrayBulkInstantiate_vtkIdType.cxx`. The out-of-class `NewInstance()` implementation returned `vtkAOSDataArrayTemplate<ValueType>*`, while the expanded declaration used the dependent type `vtkAOSDataArrayTemplate<typename SelfType::ValueType>*`. Merely substituting a typedef in the method definition does not guarantee the same dependent declaration in Clang.

The VTK-specific `vtkImplicitArrayTypeMacroOutOfLine` now has a third `valueType` argument. The three affected classes (`vtkAffineArray`, `vtkConstantArray`, `vtkStructuredPointArray`) pass `ValueTypeT`, ensuring both the member declaration and out-of-line definition have exactly the same `vtkAOSDataArrayTemplate<ValueTypeT>*` return type. The internal `NewInstanceInternal()` also uses the same type. All other VTK macros, FastDownCast and Verdict exports remain unchanged.

An isolated reproduction of the previous mismatch fails Clang and GCC, and the corrected three-class VTK-style macro example passes Clang (Linux and Windows-MSVC target) and GCC. Native BCC64X compilation and DLL linking remain **[not verified]**. The library revision changes from `2026-11-10T04:57:00Z` to `2026-11-10T04:58:00Z` to invalidate the source scope.

## 10 November 2026 — IndexedArray exports and managed Windows SDK WRL

Debug failed linking `FiltersHyperTree` due to the missing `vtkIndexedArray<double>::SafeDownCast(vtkObjectBase*)` export; Release failed compiling `vtkWin32OpenGLDXRenderWindow.cxx` because `wrl/client.h` was not on the BCC64X C++ include path.

The new VTK source patch moves `SafeDownCast` out of the specialized template macro and supplies out-of-line definitions for `vtkAffineArray`, `vtkConstantArray`, and `vtkStructuredPointArray`. It also converts `vtkIndexedArray` to the existing out-of-line macro variant and supplies `SafeDownCast`, `NewInstance` and `FastDownCast` definitions so their explicit CommonCore instantiations can export the methods. The original type checks and AOS array semantics are retained.

For OpenGL2, the patch derives the registered Windows SDK location from BuildEngine's `CB_WINDOWS_RC`, validates `Include/<version>/winrt/wrl/client.h` and adds that WinRT directory privately to `VTK::RenderingOpenGL2` using `vtk_module_include`, which is present in upstream VTK 9.7.2. Win32 OpenGL2/WGL, DirectX interoperability, and volume ray casting remain enabled; no hard-coded SDK path or compiler-wide workaround is introduced.

The new patch is applied in the source phase after both previously integrated VTK patches. The six edited files and their hunks were structurally replayed against the exact upstream v9.7.2 file contents with preceding patches applied. This is not native BCC64X validation. The VTK revision advances from `2026-11-10T04:58:00Z` to `2026-11-10T05:54:00Z`. **Native compilation, DLL exports, and final links remain [not verified].**

## Historical integration notes

# vtk 9.7.2: BCC64X migration and integration record

[TOC|Content]

**Contract identity:** `vtk@9.7.2` · **Category:** graphics · **Target:** RAD Studio 13 Florence / BCC64X 20.1.7 / Windows x64.

**Verification boundary:** Registration in `admin/build-libraries.xml` is not evidence of successful compilation, installation or consumer execution. All Windows-specific outcomes below remain **[not verified]** until the BuildEngine FSM and logs report them.

## 10 November 2026 — BCC64X FastDownCast producer patch

**FSM source invalidation:** the library contract revision timestamp was advanced from `2026-11-10T00:31:00Z` to `2026-11-10T01:43:00Z`. The BuildEngine `ScopeStateStore` persists the library timestamp for each successful scope; `LibraryProgressEvaluator::ScopeCompletedAt` rejects older timestamps. This invalidates existing VTK 9.7.2 source, build and downstream evidence on the next run, allowing extraction and `git apply --check` / `git apply` to run before CMake configure/build for Release and Debug. No cache wipe or force rebuilding of unrelated libraries is required.



The VTK 9.7.2-specific source patch `admin/patches/vtk/9.7.2/bcc64x-fastdowncast-exports.patch` moves the `FastDownCast` definitions in `vtkAffineArray.h`, `vtkStructuredPointArray.h` and `vtkConstantArray.h` from the class body to out-of-class template definitions. The methods remain callable for other template arguments; explicit instantiation in `CommonCore` now sees an out-of-class definition rather than a class-body inline definition. The patch is applied at source preparation with `git apply --check` followed by `git apply`. No global warning suppression or compiler/runtime replacement is introduced.

The four previously unresolved `FastDownCast` instantiations are the regression target. The source-level change is committed, but rebuilt DLL export tables, import libraries and Release/Debug link results are **[not verified]** until the Windows BCC64X run completes. Inspect exports first and then confirm `CommonDataModel` and the package consumer for each configuration.

### 10 November 2026 — E4010 compiler correction

The initial out-of-class definition incorrectly replaced the declaration's dependent `ValueType` alias with the template parameter `ValueTypeT` in the return type. Native BCC64X rejected this with `E4010` while compiling `vtkArrayBulkInstantiate_vtkIdType.cxx` in both configurations. Preserve the exact declared return type through a trailing return type: `auto vtkAffineArray<ValueTypeT>::FastDownCast(vtkAbstractArray*) -> vtkAffineArray<ValueType>*` (and the same transformation for `vtkStructuredPointArray` and `vtkConstantArray`). The cast in the body uses `ValueType` as in the original upstream definition. An isolated C++23 test reproduces the initial Clang type-mismatch diagnostic and accepts the new form, including a Windows-target Clang syntax check. **Native BCC64X Release/Debug compilation and resulting DLL exports remain [not verified].**

The library revision was advanced from `2026-11-10T01:43:00Z` to `2026-11-10T02:11:05Z` to invalidate the completed source scope and force clean re-extraction and patch application. BuildEngine's extraction stage creates a new temporary tree and replaces the target tree, so previously patched headers do not persist into the new source scope.

## 10 November 2026 — Debug linker diagnosis

The native BCC64X Debug build compiled and linked numerous VTK modules successfully before the **589/835** link step failed for `libvtkCommonDataModel-9.7d.dll`. The link command used the expected **dynamic BCC64X runtime** (`-tR`) and the managed UCRT compatibility archive. The failure is isolated to four unresolved methods:

```text
vtkAffineArray<int>::FastDownCast(vtkAbstractArray*)
vtkAffineArray<long long>::FastDownCast(vtkAbstractArray*)
vtkStructuredPointArray<double>::FastDownCast(vtkAbstractArray*)
vtkConstantArray<unsigned char>::FastDownCast(vtkAbstractArray*)
```

These methods have inline definitions in their respective VTK 9.7.2 `Common/Core` headers, while the same template classes use extern-template declarations with `VTKCOMMONCORE_EXPORT`. VTK generates class template instantiations in `vtkArrayBulkInstantiate_<type>.cxx` and provides them through `vtkCommonCore`. The evidence is consistent with the BCC64X compiler not emitting or exporting the four static inline instantiations expected by the `CommonDataModel` consumer. Confirm the exact producer symbol table before creating any patch.

The log contains **11,033 warnings**: `W6679` 10,949 (ignored `dllimport` on redeclared inline methods), `W6398` 78 (ignored import/export attributes on inline functions), `W6645` 5 (deprecated `GetVersionEx`) and `W6701` 1 (redundant equality parentheses in `vtkSocket.cxx`). Many arise repeatedly through common VTK header inclusion; they are not 11,033 independent defects.

**Recommended investigation:** inspect `libvtkCommonCore-9.7d.dll` exports and the corresponding import library for the four exact `FastDownCast` symbols. If absent, construct a minimal **VTK 9.7.2-specific** source patch that forces the required methods to be emitted from the `CommonCore` producer with correct DLL visibility; build the producer first, then relink `CommonDataModel` before proceeding to the remaining modules. Do not globally disable `-Wignored-attributes`, and do not switch away from BCC64X. This document records the diagnosis only; it does not introduce an untested upstream patch or alter BuildEngine XML.

## Source provenance

- Official release: VTK 9.7.2 (Kitware, November 5, 2026).
- Release download: `https://vtk.org/files/release/9.7/VTK-9.7.2.tar.gz`.
- Official SHA-256: `fecef55df5caec6298ce190024060a90ce3bb515033c0f18968b9ab5c12bf796`.
- Release tag: `v9.7.2`; corresponding commit `0558d4d4e4bc86c4b4bf7af2f2488011a4de9e0f`.
- Extracted root: `VTK-9.7.2`; required: `CMakeLists.txt`, `Copyright.txt`, `Common/Core/vtkVersion.h`, `Common/DataModel/CMakeLists.txt`, `Filters/Core/CMakeLists.txt`.

## Integration intent

VTK 9.7.2 is a parallel, separately versioned BuildEngine library. VTK 9.6.2 stays unmodified and is **not** marked superseded until the 9.7.2 Release and Debug variants and consumers pass.

The initial module boundary remains `VTK::CommonCore`, `VTK::CommonDataModel` and `VTK::FiltersCore`; `VTK::CommonCache` is a newly introduced private dependency of `VTK::FiltersCore` in upstream 9.7.2. No additional rendering, web, MPI or language wrapping is enabled.

## Direct BuildEngine dependencies

| Library | Version | Usage |
| --- | --- | --- |
| onetbb | 2023.2.0 | VTK native TBB SMP backend |
| llvm-openmp | 20.1.7 | VTK native OpenMP SMP backend |

VTK may build additional bundled third-party components through its own CMake module graph. These are not independent BuildEngine package dependencies in this profile.

## Build flags

```cmake
-DBUILD_SHARED_LIBS:BOOL=ON
-DVTK_USE_PCH:BOOL=OFF
-DVTK_BUILD_TESTING:BOOL=OFF
-DVTK_GROUP_ENABLE_StandAlone:STRING=DONT_WANT
-DVTK_GROUP_ENABLE_Rendering:STRING=DONT_WANT
-DVTK_GROUP_ENABLE_Web:STRING=DONT_WANT
-DVTK_GROUP_ENABLE_MPI:STRING=DONT_WANT
-DVTK_MODULE_ENABLE_VTK_CommonCore:STRING=YES
-DVTK_MODULE_ENABLE_VTK_CommonDataModel:STRING=YES
-DVTK_MODULE_ENABLE_VTK_FiltersCore:STRING=YES
-DVTK_SMP_IMPLEMENTATION_TYPE:STRING=TBB
-DVTK_SMP_ENABLE_TBB:BOOL=ON
-DVTK_SMP_ENABLE_OPENMP:BOOL=ON
-DVTK_WRAP_PYTHON:BOOL=OFF
-DVTK_WRAP_JAVA:BOOL=OFF
```

The version-specific PCH setting avoids introducing a new compiler-compatibility variable during the initial BCC64X upgrade. The project CMake minimum requirement and SMP selection module remain compatible with the existing CMake 4.1.1 / oneTBB / OpenMP contract by source inspection; actual configuration is **[not verified]**.

## Expected installed artifacts

The existing versioned installation and Debug postfix conventions predict:

| Module | Release DLL | Debug DLL |
| --- | --- | --- |
| CommonCore | `libvtkCommonCore-9.7.dll` | `libvtkCommonCore-9.7d.dll` |
| CommonDataModel | `libvtkCommonDataModel-9.7.dll` | `libvtkCommonDataModel-9.7d.dll` |
| FiltersCore | `libvtkFiltersCore-9.7.dll` | `libvtkFiltersCore-9.7d.dll` |
| CommonCache | `libvtkCommonCache-9.7.dll` | `libvtkCommonCache-9.7d.dll` |

Import libraries have the corresponding `.lib` names. Install validation requires each expected file. Shared headers are installed under `include/vtk-9.7`.

## Consumer verification

Source: `admin/smokes/vtk/9.7.2/consumer`. Separate `scope=package` smokes for **Release** and **Debug** use the installed version 9.7.2 and transitive runtime dependency closure.

Checks:

1. `find_package(VTK 9.7.2 EXACT CONFIG REQUIRED COMPONENTS CommonCore CommonDataModel FiltersCore CommonCache)`.
2. Imported target linking and a two-point `vtkElevationFilter` pipeline.
3. Instantiate `vtkDataObjectMeshCache` and invoke its class metadata.
4. `VTK_SMP_ENABLE_TBB` and `VTK_SMP_ENABLE_OPENMP` are both set.
5. Runtime version is exactly `9.7.2`.

The smoke emits `SMOKE|CHECK` lines and a single `SMOKE|RESULT` line; nonzero return on any failed check.

## Evidence gates

| Gate | Evidence |
| --- | --- |
| Source tag and archive checksum | Official release metadata inspected |
| XML coordinate and source pin | Registered, SHA-256 configured |
| Release compilation and DLLs | [not verified] |
| Debug compilation and DLLs | [not verified] |
| Runtime TBB + OpenMP | [not verified] |
| Installed package smoke: Release | [not verified] |
| Installed package smoke: Debug | [not verified] |
| Metadata / SBOM | [not verified] |
| Supersession of 9.6.2 | Not performed |

**Do not report PASS without an actual corresponding BuildEngine log.**

## Maintained references

- `admin/build-libraries.xml`
- `admin/smokes/vtk/9.7.2/consumer/CMakeLists.txt`
- `admin/smokes/vtk/9.7.2/consumer/main.cpp`
- Upstream VTK `v9.7.2`: `Common/Core/vtk.module`, `Common/DataModel/vtk.module`, `Common/Cache/vtk.module`, `Filters/Core/vtk.module`, `CMake/vtkModule.cmake`.


## 29 November 2026 — managed KissFFT and loguru VTK source adapter

VTK 9.7.2's internal-only `vtkkissfft` and `vtkloguru` modules are adapted through a version-bound patch. The adapter uses VTK's existing `vtk_module_third_party(INTERNAL ... EXTERNAL ...)` mechanism with `kissfft::kissfft` (SHARED/double) and `loguru::loguru`; `vtkFFT.h` resolves the external `kiss_fftr.h` rather than the VTK-bundled `tools/kiss_fftr.h` path. The VTK producer specifies configuration-specific `kissfft_DIR`, `loguru_DIR`, and `fmt_DIR` and declares all package dependencies. Broad external discovery remains disabled.

The original four bcc64x source patches and existing rendering/SMP settings are retained. Source staging runs `git apply --check` before applying the version-bound adapter. Revision UTC: `2026-11-29T22:20:00Z`.

**Validation status:** Source audit completed, but native BCC64X Release/Debug configure, compile, installed CMake exports, DLL import closure, and consumer/runtime smokes are **[not verified]**. A commit alone must not be treated as a successful integration. In particular, external loguru's VTK logger ABI and shared/double KissFFT header propagation require actual compiler verification.


## 29 November 2026 — complete new-package dependency integration

VTK 9.7.2 now declares **all seven independently packaged libraries from 29 November 2026** as BuildEngine dependencies: `jsoncpp@1.9.6`, `verdict@1.4.5`, `scn@4.0.1`, `kissfft@131.1.0`, `fmt@12.1.0`, `pegtl@2.8.3`, and `loguru@2.2.0`. `fast_float@8.3.3` is explicitly declared for deterministic scn package-config discovery. Existing managed OpenGL, oneTBB, and LLVM OpenMP dependencies are retained.

VTK's external toggles are explicitly enabled for `vtkjsoncpp`, `vtkverdict`, `vtkscn`, `vtkfmt`, `vtkpegtl`, `vtkkissfft`, and `vtkloguru`. Their CMake package directories are provided from BuildEngine's exact configuration-specific dependency roots. Broad `VTK_USE_EXTERNAL` remains OFF, avoiding opportunistic system discovery.

The version-bound source adapter `managed-pegtl-target.patch` reconciles VTK's expected `PEGTL::PEGTL` with the actual managed package export `taocpp::pegtl`, by selecting CMake package `pegtl` and the actual exported target. This must be source-checked and validated by a native build. Earlier VTK patches and the KissFFT/loguru adapter are preserved. Revision: `2026-11-29T22:50:00Z`.

Validation remains **[not verified]** for bcc64x Release/Debug builds, external dependency CMake exports, package transitive dependencies, PE DLL closure and consumer smokes. In particular, ensure `JsonCpp_INCLUDE_DIR`, `vtk_jsoncpp.h` forwarding, `fast_float` discovery, and the shared-library ABI match the packaged versions.


## 30 November 2026 — corrected actual CMake external option names

VTK 9.7.2 derives the CMake cache option for third-party modules from `_vtk_build_module_safe`, replacing `::` in the module name. For example `VTK::jsoncpp` maps to `VTK_MODULE_USE_EXTERNAL_VTK_jsoncpp`, **not** `VTK_MODULE_USE_EXTERNAL_vtkjsoncpp`. The old switches were ineffective, leaving the bundled DLLs built. The options have been corrected for all seven modules: jsoncpp, verdict, scn, kissfft, fmt, pegtl and loguru. `VTK_USE_EXTERNAL=OFF` remains the default-only setting, and does not suppress explicitly enabled per-module options. No source adapter or other configuration is changed. Revision: `2026-11-30T02:45:00Z`.

**Verification gate:** On fresh producer CMake configure, verify the exact seven `VTK_MODULE_USE_EXTERNAL_VTK_*=ON` entries in its `CMakeCache.txt`; inspect generated installed VTK targets and DLL imports. Expect no producer-created `libvtkjsoncpp`, `libvtkverdict`, `libvtkscn`, `libvtkkissfft`, `libvtkfmt` or `libvtkloguru` DLL in the newly built artifact set. Native BCC64X results remain **[not verified]**.


## 30 November 2026 — external JsonCpp discovery and loguru printf ABI

The native run `BuildLog_20261130_025853_632.zip` confirms that the corrected seven VTK external-option names are active. Debug configure failed on `Could NOT find JsonCpp (missing: JsonCpp_LIBRARY)` despite version 1.9.6 being found, because VTK used the legacy FindJsonCpp module; the version-bound VTK adapter now adds `CONFIG_MODE` to the existing `JsonCpp::JsonCpp` external target declaration. The installed jsoncpp consumer already uses CONFIG discovery.

Release compilation failed at three `loguru::vstrprintf` call sites in `Common/Core/vtkLogger.cxx`. Managed loguru 2.2.0 enables `LOGURU_USE_FMTLIB=ON`, while the requested `va_list` overload is not available in that configuration. The VTK-specific compatibility adapter formats the existing printf-style public VTK arguments with `std::vsnprintf` and routes the resulting string to loguru. Direct loguru calls use `LOGURU_FMT(s)` so their format argument matches the managed fmt selection. The managed loguru producer itself is unchanged. Source patch: `managed-jsoncpp-loguru-abi.patch`.

All existing VTK patches, managed package roots and explicit external options are retained. Source contract timestamp advanced to `2026-11-30T02:50:00Z`.

**Evidence:** Nine unified-diff hunks were checked for original VTK v9.7.2 context and old/new line counts. Native BCC64X Debug configure, Release compilation, DLL import closure and installed smoke tests remain **[not verified]** until the next run. Do not mark the VTK migration PASS based solely on this source patch.


## 30 November 2026 — JsonCpp CMake package compatibility

The 03:13 native run (`BuildLog_20261130_031317_156.zip`) confirms that both Debug and Release find `JsonCppConfig.cmake` in the managed `jsoncpp/1.9.6` package, but the CONFIG-mode version check rejects the upstream VTK `VERSION 0.7.0` request as incompatible with the installed package's declared version `1.9.6`. This is different from the earlier missing `JsonCpp_LIBRARY` error: package location and CONFIG discovery are now correct.

The VTK 9.7.2 version-specific adapter explicitly requests `VERSION 1.9.6` while preserving `CONFIG_MODE` and `TARGETS JsonCpp::JsonCpp`. The dependency was already pinned to jsoncpp 1.9.6 in the BuildEngine library catalog; this change makes the VTK CMake package contract consistent with that pin. No change to the jsoncpp producer or other VTK dependencies. Source revision: `2026-11-30T04:55:00Z`. Native configure/build **[not verified]** after this adjustment.


## 30 November 2026 — VTK installed-package consumer dependency closure

The native log `BuildLog_20261130_045316_766.zip` verifies successful Debug/Release VTK 9.7.2 configure, build, installation and publication after the JsonCpp/loguru fixes. All four installed-package smoke configurations failed during CMake generation because the published `VTK::fmt`, `VTK::scn` and `VTK::kissfft` interface targets reference externally supplied targets that were not discovered by their smoke consumers. Warnings also report missing `loguru`, `JsonCpp`, `Verdict` and `pegtl` package configurations. This is a downstream installed-CMake-target closure failure, not a VTK source or linker failure.

The four existing VTK smoke entries now pass the same exact managed CMake package directories as the VTK producer: `kissfft_DIR`, `loguru_DIR`, `fmt_DIR`, `JsonCpp_DIR`, `Verdict_DIR`, `scn_DIR`, `pegtl_DIR` and `FastFloat_DIR`. The package IDs, installed versions, existing smoke sources and VTK source adapters remain unchanged. VTK contract timestamp: `2026-11-30T11:20:00Z`.

The change was checked against the catalog source and the four VTK smoke records. Native BCC64X smoke configuration, compilation, execution and showcase PE-import acceptance after this change remain **[not verified]**.
