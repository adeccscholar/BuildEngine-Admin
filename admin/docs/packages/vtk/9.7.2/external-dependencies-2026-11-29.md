# VTK 9.7.2 | Historical dependency discovery and integration record

> **Current architecture (30 November 2026):** The seven independent packages `jsoncpp@1.9.6`, `verdict@1.4.5`, `scn@4.0.1`, `kissfft@131.1.0`, `fmt@12.1.0`, `pegtl@2.8.3` and `loguru@2.2.0` are now selected in the VTK producer through the **correct** `VTK_MODULE_USE_EXTERNAL_VTK_<module>=ON` switches. The producer has completed native Debug and Release builds and publication, while four installed-package smokes still require revalidation after the 30 November CMake target-root fix. This 29 November file is historical and deliberately preserves the earlier pre-migration state, including statements that the producer had not yet been switched. For the current normative contract, ABI adapters, verified status and next acceptance gate, read **[VTK migration.md](migration.md)** first. For showcase commands, use **[the VTK Scientific Theater build guide](https://github.com/adeccscholar/BuildEngine-Tests/blob/main/vtk-visualization/build.md)**.

---

## 29 November 2026 — run BuildLog_20261129_183031_971.zip

Direct archive inspection (13 contained logs):

- The user sent Ctrl+C after scn Release CTest remained active for roughly six minutes. The main BuildEngine log ended with `[SHUTDOWN] ... workers stopped; finalizing diagnostics archive`, followed by completed ZIP creation. The code path in `BuildEngine-Common/src/WinProcessRunner.cpp` uses Windows Job Objects with `JOB_OBJECT_LIMIT_KILL_ON_JOB_CLOSE`; on cancellation, it invokes `TerminateJobObject` and waits for the parent. The archive **does not prove the application remained alive after cancellation**.
- The independent scn Debug CTest failed with 22/24 passing. The exact crashing upstream test cases are `ScanTest.CodePoint` and `StringCharacterSetReaderTest/0.LiteralAWithDiaeresis`. The debug output asserts when a literal `ä` is represented by a non-UTF-8 execution byte. A source patch now preserves original Unicode assertions using explicit UTF-8 byte sequences. The scn CTest invocation now uses `--timeout 90 --stop-on-failure` to bound and shorten unsuccessful test runs; this **does not replace the semantic fixes**.
- All new consumer smokes emitted **incorrect field counts**. The validator requires `SMOKE|CHECK|id|PASS-or-FAIL|detail` and `SMOKE|RESULT|PASS-or-FAIL|detail`. All seven independent consumer sources have been corrected without loosening the validator.
- KissFFT Debug and Release C++ builds failed in upstream tests due to `sys/times.h` and `M_PIl`. A new version-bound patch ports `test_real.c` CPU timing to `clock()` under Windows, replaces the nonstandard `M_PIl` in `testcpp.cc` with `acos(-1.0L)`, and excludes only the POSIX-oriented `bm_kiss` and FFTW comparison benchmarks, not the numerical tests or upstream Python/NumPy test.
- fmt Debug and Release still fail 4 of 21 CTest executables (`chrono-test`, `format-test`, `format-impl-test`, `std-test`). Their failure logs include real locale/UTF-8 and floating-point behavior differences. None are marked PASS and none are disabled.

The new source patches and the scn CTest policy are committed, **not verified by a native bcc64x rebuild**. Do not infer a successful shutdown after the archive creation solely from the logged message; the process did report orderly cancellation and archive completion.

---

## Second development-machine run: BuildLog_20261129_145226_303.zip

The archive was opened and its individual producer, CTest and consumer-smoke logs inspected. The following findings are directly supported by that run:

- **jsoncpp and verdict:** Release/Debug producer and consumer execution reached smoke validation, with return code 0 but zero `SMOKE|CHECK` lines. Consumer sources now emit both mandatory `SMOKE|CHECK` and `SMOKE|RESULT` records. The five other newly added consumers (scn, kissfft, fmt, pegtl, loguru) have been audited and corrected proactively for the same protocol violation.
- **kissfft:** `pkg-config-lite` was found but `tools/CMakeLists.txt` required a missing `libpng.pc` module for the optional `psdpng` executable. `KISSFFT_TOOLS=OFF` now skips this optional tool dependency while **KISSFFT_TEST=ON**, native tests and the original Python/NumPy `testkiss.py` remain enabled. The Python test creates `fastfilt-double` through the test directory, not the optional tools subdirectory. No additional libpng dependency is necessary for the FFT library.
- **pegtl:** the package had been configured to install CMake under `lib/win64/<Configuration>/cmake/pegtl`, whereas its consumer erroneously searched `share/pegtl/cmake`. Consumer path corrected.
- **scn:** 16/24 CTest executables failed in Debug; most compile-failure tests correctly rejected invalid code but incorrectly required Clang/GCC diagnostic text that BCC64X renders differently. A version-bound patch retains the **negative compilation checks**, but validates their exit failure rather than exact frontend diagnostic prose when `CB_BCC64X` is set. The run additionally showed byte `0xE4` for source literal `ä`, not UTF-8; Unicode literals were corrected in the direct Unicode test and the producer now requests `-fexec-charset=UTF-8`. The two main runtime test executables exited `0xC0000409` from assertions; this still needs a new native run.
- **fmt:** 17/21 CTest executables passed in both configurations. The remaining failures include UTF-8 vs Windows single-byte locale output, invalid Unicode handling, `std::filesystem::path` replacement behavior and floating-point exception flags. The producer now requests UTF-8 execution encoding explicitly; there is **no claim** that this addresses locale conversion or floating-point exceptions, and failing upstream tests have not been disabled.

**Verification limits:** Static CMake patch-context checks passed. A fresh BCC64X rebuild/CTest is needed. No test was marked PASS based on a code commit alone. Resource compiler path shown in this run is a separate global toolchain concern, not the immediate failure trigger.

---

## 29 November 2026 — BCC64X initial integration log review

Evidence: `BuildLog_20261129_143301_884.zip` supplied by the user, including complete producer errors for Debug and Release.

Seven new independent packages failed for distinct reasons. Source-level corrections on `main`, **not yet verified by a second native Windows run**:

- **fmt 12.1.0:** `ostream-test.exe` failed to resolve `testing::InSequence` and `UntypedFunctionMockerBase`. The managed GTest adapter now links `GTest::gmock` in addition to `GTest::gtest`. Do not delete upstream tests.
- **Loguru 2.2.0:** the first DLL export patch failed at `CMakeLists.txt:90`. Its context and hunk positions were corrected against the exact `v2.2.0` upstream source.
- **KissFFT 131.1.0:** `tools/CMakeLists.txt` requires `pkg-config` for its PNG visualization tool, while upstream `testkiss.py` requires PythonInterp. Both are provisioned by BuildEngine; the producer now passes `{Tool:pkg-config}`, `{Tool:python}`, and managed libpng/zlib dependency roots. The Python test remains enabled. The separate FFTW comparison benchmark is still excluded by the existing narrowly scoped patch, pending an explicit independent FFTW dependency decision.
  **Additional upstream runtime requirement:** `test/testkiss.py` imports `numpy` and invokes the built `fastfilt-double` command. Availability of NumPy in the managed Python tool was not established by this log; retain the test and provision/verify its dependency rather than deleting it.
- **JsonCpp 1.9.6:** 120/122 functional tests passed; failures involved UTF-8 source literals, `parseChineseWithOneError` and `writeEscapeSequence`. The patch expresses the original UTF-8 bytes as C++ byte escapes without changing their expected values or omitting any test.
- **scnlib 4.0.1:** the installed `fast_float` 8.3.3 exposes scoped `chars_format` enumerators; its old `fast_float::fixed` and `fast_float::scientific` references were adapted with explicit casts. The double-wide fill test now uses explicit UTF-8 bytes; the long-double test's expected width now accounts for the compiler's `__LDBL_MANT_DIG__` and `__DBL_MANT_DIG__`. All upstream tests remain registered.
- **Verdict 1.4.5 and PEGTL 2.8.3:** package metadata generation failed because the root-level declared license file had not been copied. All seven new packages now install their declared license into the package root.

All modified upstream patch hunks (fmt, loguru, KissFFT, JsonCpp and scn) were checked programmatically for exact matching source lines and old/new hunk counts against the pinned upstream tags. This establishes **patch-context correctness only**; it is not evidence of a BCC64X compilation, successful CTest or functional GPU runtime.

A separate toolchain warning identifies the Windows SDK `rc.exe` as the active resource compiler. This should be reviewed under BuildEngine's global resource compiler policy, but the supplied new-package build errors were not caused by resource compilation.

---

## 29 November 2026 — correction: upstream Python tools and tests

BuildEngine's **no Python glue** rule prohibits introducing new, assistant-authored Python scripts as an ad-hoc replacement for native CMake/Ninja/CTest workflows. It **does not prohibit** invoking upstream-supplied Python configuration scripts, generators, or tests with the Python installation already provisioned by BuildEngine.

KissFFT 131.1.0's `test/testkiss.py` must remain registered in upstream CTest through `find_package(PythonInterp REQUIRED)`. The earlier source patch mistakenly removed this test. That part of the patch has now been reverted. The patch only removes the FFTW-specific `bm_fftw` comparison setup; whether FFTW should be added as an independent package and restored for benchmark parity is a separate dependency decision, not a Python/toolchain constraint.

KissFFT's remaining native tests and the upstream Python test are **not yet verified** on the reduced Windows server. Do not label the presence of Python scripts itself as a build blocker.

---

## 29 November 2026 — independent package registration (current)

The BuildEngine XML now declares the following additional independent identities on `main`:

| Package | Pinned version | Build contract |
| --- | --- | --- |
| jsoncpp | 1.9.6 | Shared CMake JSON parser, existing upstream test suite |
| verdict | 1.4.5 | Shared mesh quality library, managed GTest 1.18.0 |
| scn | 4.0.1 | Shared scanner, managed fast_float 8.3.3 and managed GTest 1.18.0 |
| kissfft | 131.1.0 | Shared double-precision FFT; native CTest tests and the original upstream Python test retained; version-bound patch currently excludes only the FFTW comparison benchmark |
| fmt | 12.1.0 | Shared fmt DLL; version-bound patch reuses managed GTest 1.18.0 for upstream tests |
| pegtl | 2.8.3 | Header-only interface package, upstream tests and examples |
| loguru | 2.2.0 | Shared logging DLL with explicit Win32 DLL exports and managed fmt 12.1.0; upstream 2.2 CMake declares its tests but does not implement them, so package consumer smoke is the real functional gate |

Each release tag was resolved to an exact upstream Git commit and recorded in `<security><repository ... commit="..."/></security>`. The source archive SHA256 values have not yet been established; tag-based download is not equivalent to byte-level archive integrity verification. No native BCC64X build results have been claimed.

`token` is **not registered** yet: Kitware's project is published at `gitlab.kitware.com/utils/token`, with a known `24.09` release and VTK-specific `for/vtk` branch. Their ABI / CMake install contract and an independently accessible pinned source archive must be verified before selecting one, so it does not poison the otherwise reproducible catalog.

The VTK 9.7.2 producer has **not yet been switched to any new external dependency**. This is deliberate: first validate independent Release+Debug builds, DLL imports and consumer smokes, then wire the actual installed CMake exports into the VTK producer and revisit VTK's internal-only KissFFT/Loguru adapters. Existing VTK package behavior remains unchanged.

---


Date: 2026-11-29. Status: source audit, **not** validated by a native BCC64X rebuild.

## Evidence

The exact upstream `Kitware/VTK` tag `v9.7.2` was inspected under `ThirdParty/<name>/CMakeLists.txt`. VTK supports `VTK_USE_EXTERNAL` and per-module `VTK_MODULE_USE_EXTERNAL_<name>` switches, but only where the module declares an external backend. All package roots and CMake package configuration must be supplied at the first configure. Default system discovery is prohibited in BuildEngine.

## External-capable dependencies and targets

| VTK module | Upstream external package and target | BuildEngine action |
| --- | --- | --- |
| vtkzlib | ZLIB, ZLIB::ZLIB | Reuse existing zlib package |
| vtkpng | PNG, PNG::PNG | Reuse existing libpng package; verify exact module CMake |
| vtktiff | TIFF, TIFF::TIFF | Reuse managed libtiff if independently packaged |
| vtkjpeg | JPEG | Reuse managed libjpeg-turbo; verify exact module CMake |
| vtklz4 | LZ4, LZ4::LZ4 | Reuse existing lz4 package |
| vtklzma | LZMA | Reuse existing xz/liblzma package; verify target |
| vtkjsoncpp | JsonCpp, JsonCpp::JsonCpp (>= 0.7.0) | Confirm catalog identity or package JsonCpp independently |
| vtkverdict | Verdict, Verdict::verdict (>= 1.4.4) | New independently packaged candidate |
| vtkscn | scn, scn::scn (>= 4.0.0) | New independently packaged candidate |
| vtktoken | token, token | New independently packaged candidate, check upstream VTK fork/API |
| vtkfmt | fmt, fmt::fmt (>= 11.0.0) | Check catalog identity and package independently if absent |
| vtknlohmannjson | nlohmann_json, nlohmann_json::nlohmann_json | Check catalog identity |
| vtkpegtl | PEGTL, PEGTL::PEGTL (>= 2.0.0) | Check catalog identity; header-only package is acceptable when upstream is header-only |

The target names and minimum versions for JsonCpp, Verdict, scn, token, fmt, nlohmann_json, PEGTL, ZLIB, LZ4 and TIFF were inspected in the v9.7.2 source. Entries marked 'verify' have not been checked against their complete module CMake or the current BuildEngine XML.

## VTK third-party dependencies without an upstream EXTERNAL path

- `vtkkissfft`: v9.7.2 uses `vtk_module_third_party_internal`; declaring an external package requires a version-bound VTK source adapter, not `VTK_MODULE_USE_EXTERNAL_vtkkissfft=ON` alone.
- `vtkloguru`: likewise internal-only in this version. A pinned independent Loguru package plus tested module adapter is required before VTK's internal build is removed.

Do not misclassify `vtkRenderingOpenGL2`, `vtkRenderingVolumeOpenGL2`, `vtkCommonCore`, or other VTK implementation modules as third-party dependencies. They remain part of VTK.

## Required BuildEngine producer contract

1. Declare each external library as a catalog dependency with the exact installed configuration-specific root. Do not rely on the development machine's SDK, VS, system registries or global CMake package discovery.
2. Configure with `VTK_USE_EXTERNAL=OFF` initially and explicitly enable **only validated packages** using `VTK_MODULE_USE_EXTERNAL_<name>=ON`. This prevents an unrelated dependency being resolved opportunistically when a broad `VTK_USE_EXTERNAL=ON` is used.
3. Supply each approved external package's `*_DIR`, `*_ROOT`, or exact import/header locations before the first VTK CMake configure, consistent with upstream CMake. Match Release/Debug variants.
4. Preserve `BUILD_SHARED_LIBS=ON`, all existing VTK bcc64x patches, managed OpenGL package linkage, and D3D11 WRL interop OFF. Invalidate the VTK source/configure stage with a UTC revision timestamp when the producer declaration is actually changed.
5. Inspect `CMakeCache.txt`, imported VTK targets, staged DLL import closure and the complete installed `vtk-config.cmake` dependency discovery. A missing external package must fail configuration; never silently build bundled fallback copies.
6. Run producer build/install and installed consumers on development and reduced production hosts; run managed Mesa WGL renderer checks separately on a GPU-capable desktop.
7. Record exact library versions, source provenance, license, SBOM components and transitive DLL closure. Removing a `libvtk*.dll` only counts as successful externalization when the resulting external import is verified.

## Showcase

`BuildEngine-Tests/vtk-visualization` now has an opt-in-to-previously-optional managed Mesa runtime enabled by default, two Win32 selectors, process-restart semantics, GL_VENDOR/GL_RENDERER reports and a rolling 64-sample host Render() average. This is not a GPU timer query. Zink retains automatic Vulkan-device choice until device-specific selection is implemented and verified. Selected backend is an intent; GL strings and loaded `opengl32.dll` are evidence.

## Validation status

No VTK XML producer declaration or patch was modified as part of this audit because the full current `admin/build-libraries.xml` content could not be retrieved through the GitHub connector. This must be inspected and modified atomically; do not regenerate an incomplete library catalog from guesswork. No BCC64X build or native Windows graphics test was executed in this audit.
