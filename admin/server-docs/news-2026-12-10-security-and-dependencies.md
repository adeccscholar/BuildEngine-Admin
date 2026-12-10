# 10 December 2026 — Security maintenance and the transitive dependency rebuild

[TOC|Content]

The parallel December registrations are now consolidated into a coherent current catalog. This step is not simply an archive refresh: changed dependencies require a reproducible rebuild of their consumers, including indirect dependencies and package extensions. The previous upstream versions remain recorded, marked superseded; no catalog entries are deleted. This report covers the **16 actually registered successor versions** across phases one, two and the completed portion of phase three. It does not claim that the remaining graphics integrations have been completed.

## All registered successor versions

| Phase | Library ID | Previous | Successor |
| ---: | --- | --- | --- |
| 1 | `openssl` | 3.5.9 | 3.5.10 |
| 1 | `curl` | 8.23.0 | 8.24.0 |
| 1 | `xz` | 5.8.4 | 5.8.5 |
| 1 | `libpq` | 18.6 | 18.7 |
| 1 | `qpdf` | 12.4.2 | 12.4.3 |
| 1 | `libdeflate` | 1.26 | 1.27 |
| 1 | `zstd` | 1.5.7 | 1.6.0 |
| 1 | `expat` | 2.10.0 | 2.11.0 |
| 2 | `sqlite` | 3.54.1 | 3.55.0 |
| 2 | `fmt` | 12.1.0 | 12.2.0 |
| 2 | `poppler` | 26.11.0 | 26.12.0 |
| 2 | `harfbuzz` | 15.1.0 | 15.2.0 |
| 2 | `tesseract` | 5.5.4 | 5.5.5 |
| 3 | `sdl3` | 3.4.20 | 3.4.22 |
| 3 | `vulkan-headers` | 1.4.368 | 1.4.370 |
| 3 | `vulkan-loader` | 1.4.368 | 1.4.370 |

The catalog retains **126 logical library IDs and 178 versioned integrations**. The C++ PostgreSQL wrapper `libpqxx@8.0.2` is rebuilt against `libpq@18.7` without inventing an additional upstream version.

## Why security updates cannot stop at the first package

| Upstream update | Reported CVE count | Evidence and scope |
| --- | ---: | --- |
| OpenSSL 3.5.10 | 5 | Security patch release; highest upstream severity Low. [Release notes](https://www.openssl-library.org/news/openssl-3.5-notes/) |
| curl 8.24.0 | 19 | Release on 9 December; the upstream version page records zero published vulnerabilities for 8.24.0 at the time checked. [Security table](https://curl.se/docs/security.html), [release statistics](https://curl.se/docs/releases.html) |
| Expat 2.11.0 | 3 | Includes CVE-2026-124317, CVE-2026-128241 and CVE-2026-134703. [Maintainer announcement](https://blog.hartwork.org/posts/expat-2-11-0-released/) |
| Zstandard 1.6.0 | 1 | CVE-2026-124851, malformed streaming decompression. [Upstream release](https://github.com/meta/zstd/releases/tag/v1.6.0) |
| PostgreSQL 18.7 | 52 (release series, not libpq count) | Published security total covers the PostgreSQL update as a whole; server, extensions and tools must not be attributed to our client DLL. [Release announcement](https://www.postgresql.org/about/news/postgresql-187-1712-1616-1520-1425-and-19-rc-2-released-3442/), [18.7 notes](https://www.postgresql.org/docs/release/18.7/) |
| XZ 5.8.5 | Not quantified | Security and data-integrity fixes. [Upstream](https://tukaani.org/xz/) |
| QPDF 12.4.3 | Not quantified | Security fixes awaiting CVE assignment in the release notes. [Upstream](https://qpdf.readthedocs.io/en/stable/release-notes.html) |
| SQLite 3.55.0 | Not quantified | Additional denial-of-service hardening and numerous robustness fixes. [Upstream](https://www.sqlite.org/releaselog/3_55_0.html) |
| Poppler 26.12.0 | Not quantified | Includes fixes for crashes on malformed documents. [Upstream](https://poppler.freedesktop.org/releases/) |

The four individually quantified library releases account for **28 upstream CVE fixes** (5 + 19 + 3 + 1), separate from the 52 security fixes announced for the PostgreSQL release series. These figures are not counts of exploitable findings in the BuildEngine DLLs. Disabled features, the distinction between tools and libraries, source versions, native configuration, and actual artifact evidence all matter. For other releases no reliable release-specific CVE count is established here; unknown is not zero. The live PostgreSQL-backed security inventory and effective-risk assessments are independent evidence and are not available in this repository-only update. No live scan total is asserted.

## Complete reverse dependency closure of registered successors

The catalog graph includes both explicit dependency elements and extension producer relationships. The following **28 additional current library coordinates** are reached from the registered successors. A row can have multiple paths; it is counted once in this inventory. A direct version change is shown separately from immediate affected dependencies. These are declared build/package relationships, not claims about binary imports or vulnerability reachability.

| Current consumer | Changed direct version binding | Immediate affected dependencies |
| --- | --- | --- |
| `libzip@1.12.1` | `xz` 5.8.4 → 5.8.5; `zstd` 1.5.7 → 1.6.0 | `xz@5.8.5`, `zstd@1.6.0` |
| `libarchive@3.8.11` | `xz` 5.8.4 → 5.8.5; `zstd` 1.5.7 → 1.6.0; `openssl` 3.5.9 → 3.5.10 | `xz@5.8.5`, `zstd@1.6.0`, `openssl@3.5.10` |
| `boost@1.92.0` | `openssl` 3.5.9 → 3.5.10 | `openssl@3.5.10` |
| `ace@8.0.8` | `openssl` 3.5.9 → 3.5.10 | `openssl@3.5.10` |
| `tao@4.0.8` | No direct version change | `ace@8.0.8` |
| `glew@2.3.1` | No direct version change | `opengl@26.2.1` |
| `opengl@26.2.1` | `vulkan-loader` 1.4.368 → 1.4.370; `vulkan-headers` 1.4.368 → 1.4.370 | `vulkan-loader@1.4.370`, `vulkan-headers@1.4.370` |
| `raylib@6.2` | No direct version change | `opengl@26.2.1` |
| `libpqxx@8.0.2` | No direct version change | `libpq@18.7` |
| `soil2@1.3.0` | No direct version change | `opengl@26.2.1` |
| `vtk@9.7.2` | `fmt` 12.1.0 → 12.2.0; `xz` 5.8.4 → 5.8.5 | `opengl@26.2.1`, `loguru@2.2.0`, `fmt@12.2.0`, `freetype@2.15.0`, `xz@5.8.5` |
| `freetype@2.15.0` | `harfbuzz` 15.1.0 → 15.2.0 | `harfbuzz@15.2.0` |
| `xmp-toolkit@7.0.0` | `expat` 2.10.0 → 2.11.0 | `expat@2.11.0` |
| `dng-sdk@1.7.1.2802` | `expat` 2.10.0 → 2.11.0 | `xmp-toolkit@7.0.0`, `expat@2.11.0` |
| `skia@153` | `harfbuzz` 15.1.0 → 15.2.0; `expat` 2.10.0 → 2.11.0 | `opengl@26.2.1`, `harfbuzz@15.2.0`, `freetype@2.15.0`, `expat@2.11.0`, `dng-sdk@1.7.1.2802`, `vulkan-memory-allocator@3.4.0` |
| `teckit@2.5.13` | `expat` 2.10.0 → 2.11.0 | `expat@2.11.0` |
| `podofo@1.1.2` | `openssl` 3.5.9 → 3.5.10 | `openssl@3.5.10`, `freetype@2.15.0` |
| `openxlsx@0.5.1` | No direct version change | `libzip@1.12.1`, `boost@1.92.0` |
| `pdfium@2025.11.19` | No direct version change | `skia@153`, `freetype@2.15.0` |
| `mariadb-connector-c@3.4.11` | `zstd` 1.5.7 → 1.6.0 | `zstd@1.6.0` |
| `vulkan-memory-allocator@3.4.0` | `vulkan-headers` 1.4.368 → 1.4.370 | `vulkan-headers@1.4.370` |
| `imgui@1.93.0` | No direct version change | `glew@2.3.1`, `opengl@26.2.1` |
| `implot@1.1` | No direct version change | `imgui@1.93.0` |
| `raygui@5.0` | No direct version change | `raylib@6.2` |
| `openexr@3.5.4` | `libdeflate` 1.26 → 1.27; `zstd` 1.5.7 → 1.6.0 | `libdeflate@1.27`, `zstd@1.6.0` |
| `cgal@6.2.1` | No direct version change | `boost@1.92.0` |
| `directxtex@2.1.1` | `libdeflate` 1.26 → 1.27; `zstd` 1.5.7 → 1.6.0 | `openexr@3.5.4`, `libdeflate@1.27`, `zstd@1.6.0` |
| `loguru@2.2.0` | `fmt` 12.1.0 → 12.2.0 | `fmt@12.2.0` |

Poppler 26.12.0 is itself a registered successor and also changes its direct HarfBuzz binding to 15.2.0. Its dependency on FreeType reaches the same version. OpenEXR's exact managed Zstandard CMake version constraint is aligned with the new package. All affected existing consumers receive a new UTC build-contract timestamp, including those whose immediate dependency coordinate is unchanged. Historical superseded entries are not rewritten.

## Complete consumers by updated root

This second view includes **all active consumers** reached from each successor, including other successors. Counts overlap across rows and must not be summed as unique libraries.

| Updated root | Reverse closure count | Current consumers (direct or indirect) |
| --- | ---: | --- |
| `openssl@3.5.10` | 10 | `libarchive@3.8.11`, `curl@8.24.0`, `boost@1.92.0`, `ace@8.0.8`, `tao@4.0.8`, `libpq@18.7`, `libpqxx@8.0.2`, `podofo@1.1.2`, `openxlsx@0.5.1`, `cgal@6.2.1` |
| `curl@8.24.0` | 0 | None declared |
| `xz@5.8.5` | 4 | `libzip@1.12.1`, `libarchive@3.8.11`, `vtk@9.7.2`, `openxlsx@0.5.1` |
| `libpq@18.7` | 1 | `libpqxx@8.0.2` |
| `qpdf@12.4.3` | 0 | None declared |
| `libdeflate@1.27` | 2 | `openexr@3.5.4`, `directxtex@2.1.1` |
| `zstd@1.6.0` | 15 | `libzip@1.12.1`, `libarchive@3.8.11`, `openssl@3.5.10`, `curl@8.24.0`, `boost@1.92.0`, `ace@8.0.8`, `tao@4.0.8`, `libpq@18.7`, `libpqxx@8.0.2`, `podofo@1.1.2`, `openxlsx@0.5.1`, `mariadb-connector-c@3.4.11`, `openexr@3.5.4`, `cgal@6.2.1`, `directxtex@2.1.1` |
| `expat@2.11.0` | 5 | `xmp-toolkit@7.0.0`, `dng-sdk@1.7.1.2802`, `skia@153`, `teckit@2.5.13`, `pdfium@2025.11.19` |
| `sqlite@3.55.0` | 0 | None declared |
| `fmt@12.2.0` | 2 | `vtk@9.7.2`, `loguru@2.2.0` |
| `poppler@26.12.0` | 0 | None declared |
| `harfbuzz@15.2.0` | 6 | `vtk@9.7.2`, `freetype@2.15.0`, `skia@153`, `podofo@1.1.2`, `poppler@26.12.0`, `pdfium@2025.11.19` |
| `tesseract@5.5.5` | 0 | None declared |
| `sdl3@3.4.22` | 0 | None declared |
| `vulkan-headers@1.4.370` | 12 | `glew@2.3.1`, `opengl@26.2.1`, `raylib@6.2`, `soil2@1.3.0`, `vtk@9.7.2`, `skia@153`, `pdfium@2025.11.19`, `vulkan-loader@1.4.370`, `vulkan-memory-allocator@3.4.0`, `imgui@1.93.0`, `implot@1.1`, `raygui@5.0` |
| `vulkan-loader@1.4.370` | 10 | `glew@2.3.1`, `opengl@26.2.1`, `raylib@6.2`, `soil2@1.3.0`, `vtk@9.7.2`, `skia@153`, `pdfium@2025.11.19`, `imgui@1.93.0`, `implot@1.1`, `raygui@5.0` |

## Validation and remaining work

Every declared dependency and extension target exists in the catalog. The current closures were checked for newly introduced multi-version conflicts, cycles and references to the sixteen immediate predecessor versions. Native BCC64X Debug/Release builds, install verification, consumer tests, graphics execution and security assessments remain distinct acceptance gates. Existing upstream version coordinates that receive new dependencies now represent revised build contracts; they are not new upstream releases. No native build success is asserted by this article.

Mesa 26.3.2, Dear ImGui 1.93.1, glslang 16.7.0, DirectX-Headers 1.621.0, DXC 1.10.2611 and the corresponding DXIL validator are still pending independent integration validation. They are not registered or marked superseding in this step. The existing Mesa coordinate is linked to the already registered new Vulkan pair, and its downstream consumers are in the rebuild closure. DXC and DXIL-Validator ownership and dependencies remain unchanged. The additional graphics candidates must pass their own source, patch, ABI and dependency checks before being added.

[Development news](/news/) · [BuildEngine manual](/manual/buildengine.md)
