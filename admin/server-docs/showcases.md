# Showcases and Extended Tests

**Current validation (4 December 2026):** The operator confirms that the showcase applications have been built and tested. Earlier acceptance notes below record their status at the time of the respective changes.

## Central workspace view

The BuildEngine central server exposes **[Showcases & Extended Tests](/showcases/)** alongside Libraries, Tools, Packages and News. Projects are discovered from `<production-root>/tests`; for the active Windows workspace this is `D:\local\embarcadero\test_v3\tests`. No second checkout or GitHub API access is required by the server.

The catalog is grouped by source directory. A project directory is recognized when it contains `Description.md` and either an independent `CMakeLists.txt` or a C++Builder `.cbproj`. Directories `bootstrap`, `cmake`, `cache`, `docs`, build output and Git metadata are excluded from enumeration. The `docu-server` project is included as an independent test application. Nested groups such as `database/mssql` remain visible.

## Complete test metadata

The previously documented **26 standalone BuildEngine-Tests applications** declare a `showcase.json` manifest. Group-only `database/` is not an executable. The `docu-server/` documentation application is included as a standalone extended test. Every manifest provides a concise functional description and a full list of managed package roots referenced by the test, distinguishing `direct: true` for directly consumed APIs from `direct: false` for supporting runtime closure packages.

A manifest may specify `"version": "active"` when its CMake project uses `adecc_package_current_root`. The central server resolves this value against the **unique, non-superseded catalog version on every request**, then displays a version-specific hyperlink. Explicit pinned CMake versions remain pinned. An absent or ambiguous catalog coordinate is reported as unresolved, **never guessed and never linked to a different version**.

External dependencies such as adecc-core-lib, RAD Studio VCL, database servers, ODBC drivers, the Windows OpenGL driver and online weather services are displayed separately because they are not normal BuildEngine package coordinates.

The central showcase detail page embeds the full project's `Description.md`, in addition to links to `build.md`, `SBOM.md` and `LICENSE.md`. Short test descriptions are also present in the source project's own Markdown pages for the independent documentation server.

Temporary source-project provenance was removed from the OpenXlsxGrid, MSSQL and PostgreSQL descriptions; they now document the actual tests and their prerequisites.

## Versioned relationship model

Each project contains a `showcase.json` manifest with the following format:

```json
{
   "schemaVersion": 1,
   "kind": "showcase",
   "title": "ImPlot Signal Theater",
   "summary": "Two 768-point signals from native ImPlot draw lists",
   "dependencies": [
      { "library": "imgui", "version": "1.93.0", "direct": true },
      { "library": "implot", "version": "1.1", "direct": true }
   ],
   "status": "not-verified"
}
```

The central server validates exact `library + version` coordinates against `admin/build-libraries.xml`. It never substitutes the latest available version. A project's declared dependencies are linked to **`/library/<library>/<version>/`**. In the other direction, each matching library version page lists the Showcases and Extended Tests that use that coordinate.

As a fallback for future projects without `showcase.json`, the server recognizes simple literal `adecc_package_root(...)` or `adecc_package_current_root(...)` declarations in CMake. Those mappings are shown as **partial evidence**, not a complete dependency graph. Add a manifest for an exact and comprehensive relationship.

## Independent executables and operator controls

A standalone test directory may contain several separately runnable programs. The manifest's optional `applications[]` identifies each executable by `name`, concise `summary`, exact one-line `command`, and `interactive` status. The central showcase detail page renders **Individual applications and viewers**, distinguishing GUI applications from headless numerical tests and exposing a separate copyable CMD launch command for each.

The Mandelbrot group now distinguishes `openmp_mandelbrot_benchmark.exe` from `openmp_mandelbrot_viewer.exe`. Its viewer documentation explicitly covers Mandelbrot/Julia switching, scheduling, zoom, pan, iteration and OpenMP thread controls. Similarly, the Galaxy group separates benchmark from OpenGL viewer, and Geospatial lists its benchmark, 2D Skia viewer and 3D terrain viewer. Other interactive examples including Earth, Skia, Physics Arena, PDFium SDL2 and VTK likewise describe their own controls and entry points.

The standalone `Description.md` remains the full technical and operational explanation, and `build.md` keeps one complete CMD command per copyable code block. Applications are **metadata for locally built binaries**, not remotely executed commands; the central server does not start executables over HTTP.

## Routes and presentation

| Route | Purpose |
| --- | --- |
| `/showcases/` | Complete grouped showcase and extended-test directory |
| `/showcase/<project-path>/` | Detailed project view with versioned library links |
| `/showcase/<project-path>/Description.md` | Test operation, technical purpose and demonstration |
| `/showcase/<project-path>/build.md` | Reproducible configure, build, CTest, install and run commands |
| `/showcase/<project-path>/SBOM.md` | Declared software inventory |
| `/showcase/<project-path>/LICENSE.md` | Project licensing information |

The separate BuildEngine-Tests documentation server remains available and independent. Both sites render documentation from the same tests workspace. The central server serves only a fixed set of recognized Markdown file names, and only for previously discovered standalone projects. It never executes CMake, projects or test programs via HTTP.

## Native interactive graphics laboratories

The three graphics examples are now native SDL2 applications rather than static SVG-first showcases:

- **Dear ImGui Neon Laboratory:** Four animated procedural scenes, native ImGui sliders/buttons and a real SDL2 renderer that uploads the dynamic ImGui 1.93 font atlas. Text is drawn as textured glyphs rather than exported SVG triangle outlines.
- **ImPlot Real-Time Signal Theater:** Four continuously updated signal models with native ImPlot graphs, axes, legend, signal visibility controls, frequency/amplitude/speed sliders and playback controls.
- **Matplot++ Mathematical Discovery Gallery:** Six selectable native thumbnail scenes, progressive curve animation, zoom and playback controls. Matplot++ provides numeric sample sets; ImGui and SDL2 present them interactively. Optional SVG export remains a separate route for browser or central-server presentation.

Their standalone per-project `build.md` guides use copyable one-line CMake commands and independent Release/Debug build directories. The project manifests and declared CycloneDX inventories now include the respective SDL2 and ImGui runtime dependencies.  The revised GUI execution, frame rate, font quality and rendering output require Windows BCC64X testing before any show-readiness claim.

## New native discovery laboratories (20 November 2026)

Four projects are registered in the existing BuildEngine-Tests tree and are discovered by the **same** `/showcases/` route. They are not browser emulations or static SVG demonstrations. Each project contains an independent CMake target, `showcase.json`, a native interactive executable, a separate `--verify` CTest, `Description.md`, `build.md`, `LICENSE.md` and `SBOM.md`.

| Showcase | Core native algorithm | Interactive experience | Project route |
| --- | --- | --- | --- |
| **Vector Galaxy — The Shape of Similarity** | `hnswlib@0.9.0` HNSW search over 851 3D feature vectors; `libigl@2.6.4` and `eigen@5.0.1` compute actual triangle-mesh normals | Orbiting luminous starfield, highlighted live nearest-neighbour results, query position, neighbour count and zoom | [Open Vector Galaxy](/showcase/graphics/vector-galaxy/) |
| **Barcode Signal Lab — Decode the Invisible** | `zxing-cpp@3.1.1` reader DLL decodes a grayscale EAN-13 barcode independently generated from the published parity/checksum rules | Interactive five-format encode/scan chamber with editable payload and actual decoded output | [Open Barcode Signal Lab](/showcase/graphics/barcode-signal-lab/) |
| **Navigation Reactor — Terrain Intelligence** | `recastnavigation@1.6.0` classifies triangle walkability and rasterizes a real 3D terrain into `rcHeightfield` spans | Turquoise walkable terrain versus magenta blocked slopes, live agent slope and terrain relief controls | [Open Navigation Reactor](/showcase/graphics/navigation-reactor/) |
| **Pulse Engine — The Shape of Sound** | `miniaudio@0.11.26` synthesizes actual PCM samples using native `ma_waveform` and optional `ma_device` playback | Four oscillator shapes, glowing oscilloscope, pitch/gain sliders and sound only after the operator presses Play | [Open Pulse Engine](/showcase/graphics/pulse-engine/) |

These demos use the already managed **SDL2 + Dear ImGui 1.93** native rendering adapter. Native graphics, input and backend DLLs remain explicitly declared in the manifests. No alternative compiler, prebuilt third-party packages or online rendering service is permitted.

### Verification boundary and terminology

The BuildEngine library FSM and the BuildEngine-Tests showcase verification statuses are different evidence domains. Successful source, build, publish and library consumer tests **do not** prove that a newly written interactive showcase compiles or renders. All four new manifests carry `status: "not-verified"` pending actual native CTest and GUI execution. Their detail pages must preserve that status and display exact active version links resolved against the catalog.

The newly registered Jolt Physics 5.7.0 DLL is intentionally **not** presented as a completed showcase: its last operator-provided test ended in a process failure at runtime. A Jolt-dependent scene would need matching ABI feature definitions, passing native runtime tests and stable per-configuration imports before it could honestly be advertised.

The server serves project metadata and Markdown documentation only; launching an executable remains an operator action on the local Windows machine.

## Verified bidirectional library relationships for the new applications

Every new project carries an explicit `dependencies[]` array in `showcase.json`. Both rendering backends must resolve **`active` to exactly one non-superseded catalog version** and must produce real versioned library routes, never `/library/<id>/active/`.

| Showcase | Direct managed library relationships |
| --- | --- |
| [Vector Galaxy](/showcase/graphics/vector-galaxy/) | [hnswlib](/library/hnswlib/0.9.0/), [libigl](/library/libigl/2.6.4/), Eigen, Dear ImGui, SDL2 |
| [Barcode Signal Lab](/showcase/graphics/barcode-signal-lab/) | [ZXing-C++](/library/zxing-cpp/3.1.1/), [Zint](/library/zint/2.16.0/), Dear ImGui, SDL2 |
| [Navigation Reactor](/showcase/graphics/navigation-reactor/) | [Recast Navigation](/library/recastnavigation/1.6.0/), Dear ImGui, SDL2 |
| [Pulse Engine](/showcase/graphics/pulse-engine/) | [miniaudio](/library/miniaudio/0.11.26/), Dear ImGui, SDL2 |
| [Neon Physics Arena](/showcase/neon-physics-arena/) including the differential solver | [Jolt Physics](/library/jolt-physics/5.7.0/), Box2D, SDL3 |

In the showcase detail page, each direct dependency links to its concrete library version. In the reverse direction, that exact library-version page lists all matching showcase projects. The file-backed renderer resolves the manifest against the loaded XML catalog; the PostgreSQL renderer resolves both forward and reverse references via `PostgresCatalogReader::ActiveVersion`. An unresolved or ambiguous active coordinate must remain explicitly unresolved and must not point to an invented version. Persisted showcase cache rows must be refreshed after new manifests are synchronized.

## Validation

The established graphics showcases, four newly registered discovery laboratories, and the standalone documentation-server test have their own versioned manifests in BuildEngine-Tests. The 120 native library FSM integrations are user-confirmed complete;  the newly added graphical demonstrations and central HTTP rendering require Windows host execution after rebuilding BuildEngine-Common and BuildEngine-Server.

## Cross-engine physics laboratory: Jolt Physics versus Box2D

The existing **[Neon Physics Arena](/showcase/neon-physics-arena/)** now declares a third native executable, `neon-physics-duel.exe`, in its `showcase.json` and an additional CTest named `NeonPhysicsDifferential`. This test is intentionally deeper than the single-library consumer smokes: it independently creates and advances Jolt Physics 5.7 (3D) and Box2D 3.2 (2D) worlds, with equivalent sphere-on-floor scenarios at 120 Hz for 720 steps.

Both engines are executed twice from independent initial worlds. Assertions check repeatability **within each engine**, correct gravity and floor behaviour, and finite, bounded trajectories. The program outputs six sampled heights per solver and elapsed runtime metrics. It does not require their numerical trajectories or timing results to match each other: different solvers and dimensions have different contact models. `DUEL|CHECK|...`, `DUEL|METRIC|...` and `DUEL|RESULT|...` are visible in CTest output.

The Jolt DLL ABI is checked before any physics registration, and all third-party dependencies resolve from the active BuildEngine package catalog. The operator has confirmed the 126-library FSM completed successfully; nevertheless,  the newly authored differential application must separately pass native CMake/CTest, DLL-closure inspection and the test's own assertions. The Showcase status must never be marked verified by copying the library FSM status.

## Discovery and synchronization: missing recently added showcases

The server does **not** discover projects directly from GitHub. It reads the production-local `<production-root>/tests` directory; a project needs both `CMakeLists.txt` (or a `.cbproj`) and `Description.md`. New projects created on the BuildEngine-Tests `main` branch must therefore be checked out or updated **in that exact production tests directory**, not only in a separate Git clone.

With PostgreSQL disabled, `DiscoverShowcases` scans that directory on HTTP requests. With PostgreSQL enabled, `/showcases/` uses `buildengine.showcase_cache`, populated by `CatalogDatabase::RefreshPresentationCache` during a BuildEngine run. The cache key is the relative **project directory** (e.g. `graphics/vector-galaxy`), not `graphics/vector-galaxy/showcase.json`; this key was corrected on 20 November 2026. Cache records with unavailable manifests are omitted from the current list.

### Operational recovery

1. Verify `<production-root>/tests/graphics/vector-galaxy/showcase.json` and `Description.md` exist, likewise `barcode-signal-lab`, `navigation-reactor`, and `pulse-engine`, and the updated `neon-physics-arena/showcase.json` exists. Check the actual `BuildEngine-Tests` checkout commit before declaring synchronization successful.
2. If the production `tests` directory is a clean Git checkout, fetch and fast-forward **main** there. Do not use `git reset --hard`, overwrite local changes, or replace the current checkout with unrelated files.
3. Run the BuildEngine catalog/presentation-cache synchronization with its configured PostgreSQL writer. A server restart alone does not copy manifests or populate the PostgreSQL showcase cache.
4. On PostgreSQL, inspect `SELECT showcase_path, is_available FROM buildengine.showcase_cache WHERE showcase_path LIKE 'graphics/%' ORDER BY showcase_path;`. Expected project paths have no trailing `showcase.json` segment. Old incorrectly keyed rows become unavailable after refresh and are not shown.
5. Reload `/showcases/`, the new `/showcase/graphics/.../` paths, and each exact library page's **Extended tests and showcases** section. The reverse link implementation resolves `active` selectors against the unique active catalog version, never as a literal URL segment.

When tests are missing from the local workspace, editing the server renderer or the database alone cannot make an absent project into a valid native showcase. When projects are present but the database cache is old, a new authorized cache refresh is required.

## HDR Photon Observatory — native inverse-light laboratory (21 November 2026)

The independent **[HDR Photon Observatory](/showcase/graphics/hdr-photon-observatory/)** is a native SDL2 / Dear ImGui Windows application built against the unique active [Ceres Solver 2.3.0](/library/ceres-solver/2.3.0/) and independently installed [OpenEXR 3.5.4](/library/openexr/3.5.4/), together with Imath 3.2.3. It generates actual floating-point HDR images, writes and reads real OpenEXR RGBA files, and fits a synthetic nonlinear sensor light profile through Ceres automatic differentiation and `ceres::Solve`. A live exposure tone-map, a measured-versus-fitted response curve, and the actual solver costs show where each numerical library contributes.

Supporting libraries remain correctly represented as dependency closure rather than separately invented effects: Abseil/Eigen support Ceres, OpenJPH/libdeflate/zstd support OpenEXR and SDL2/ImGui provide the native UI. The `showcase.json` manifest binds exact versions or resolves `active` to a unique non-superseded catalog coordinate, so Ceres 2.2.0 is not silently substituted.

A separate headless `--verify` / CTest checks Ceres convergence, OpenEXR half-float file round-trip and retained radiance greater than 1.0.  Native BCC64X compilation, runtime import closure, GUI rendering and verification of this newly authored showcase are outstanding. Successful library FSM consumer smokes are not reused as showcase PASS evidence.

## Curved book-page dewarping in OCR Studio

The existing **[Tesseract OCR Studio](/showcase/graphics/tesseract-ocr-studio/)** now adds an opt-in `cv::remap` stage to unbend a manually estimated symmetric text-line bow. This follows the existing flat-page `warpPerspective` extraction and precedes the Leptonica/Tesseract pipeline, retaining full-resolution pixels and the frozen-camera capture workflow. The signed page-height control is explicit; a single image does not establish a physically correct 3D page surface.

The independent `--verify` now checks a synthetic curved ink baseline is reduced from at least 25 pixels to 4 pixels or less, alongside the original exact OCR, confidence and page-detection regression. It does not pretend to measure unknown real-world OCR accuracy without a photographed book and ground-truth transcript.  Native BCC64X and camera image validation pending.

## Mesa GPU acceleration and independent per-showcase controls (28 November 2026)

Operator-provided native Windows logs now establish successful **DirectX Prism** D3D12 shader execution, 30-frame ImGui/WGL verification and benchmark completion on both Intel UHD and NVIDIA RTX 4000 Ada Generation Laptop GPU. The reproducible managed stack includes Mesa 26.2.1, DirectX-Headers 1.619.1, the independent `dxil-validator@1.9.2609` runtime package and a version-bound Windows DXGI adapter-selection patch.

| DirectX Prism timer-query measurement | Intel UHD | NVIDIA RTX 4000 Ada Laptop |
| --- | ---: | ---: |
| 30-frame verification | PASS | PASS |
| GPU samples | 105 | 210 |
| Median GPU draw pass | 5.062 ms | 0.157 ms |
| P95 GPU draw pass | 5.524 ms | 0.162 ms |

The measured NVIDIA GPU-pass time is 32.24 times shorter by median, and 34.10 times shorter at P95. Those figures are **only** DirectX Prism shader durations, not full FPS, CPU speedup or representative numbers for other showcases.

The separately updated GPU-capable application surfaces include [DirectX Prism](/showcase/graphics/directx-prism/), [Tensor Nebula](/showcase/graphics/tensor-nebula/), [DXC Shader Foundry](/showcase/graphics/dxc-shader-foundry/), [Navigation Reactor](/showcase/graphics/navigation-reactor/), [OpenGL SDL2 Earth](/showcase/opengl-sdl2-earth/), [OpenMP Galaxy](/showcase/openmp-galaxy/), and the terrain executable in [GeoSpatial Skia](/showcase/geospatial-skia/). They provide an explicit backend selector, DXGI device preference and a caption with a live *completed GPU-pass* measurement. The legacy SDL2 applications use native Win32 comboboxes; the official Dear ImGui applications use ImGui comboboxes. A backend change launches a new process so it is not applied to an existing WGL context. Their new UI integrations remain  pending BCC64X builds and individual desktop tests.

VTK Visualization is a separate case: its packaged VTK/OpenGL2 runtime was deliberately configured for system OpenGL, so replacing that with a Mesa provider requires a separate VTK package/build acceptance contract. The project does not pretend to switch VTK GPU drivers through a dropdown when the required DLL runtime is not staged. Mesa **Zink/Vulkan** is similarly not available in the active Mesa 26.2.1 build (`softpipe,d3d12` only) and has **no measured benchmark** yet.

### November 28 managed GPU runtime next stage

The rolling GPU caption averages the last 64 completed passes and resets after every backend restart. `vulkan-loader@1.4.368` is newly declared as a BCC64X dynamic package; Mesa now requests the Zink Gallium driver, but its native compilation and a real NVIDIA Vulkan shader benchmark are . The actual Vulkan GPU cannot be selected with the D3D12 DXGI-name override. The VTK 9.7.2 viewer has an opt-in `VTK_ENABLE_MANAGED_MESA=ON` acceptance path which stages all managed OpenGL runtime modules; its system OpenGL default is unchanged. The numerical Tensor Nebula worker now runs through the managed oneTBB task scheduler, not a dedicated `std::jthread`.
