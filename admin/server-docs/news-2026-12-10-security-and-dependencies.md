# 10 December 2026 — Beyond package delivery: security, release cadence and the transitive dependency rebuild

[TOC|Content]

The parallel December registrations are now consolidated into a coherent current catalog. This step is not simply an archive refresh: changed dependencies require a reproducible rebuild of their consumers, including indirect dependencies and package extensions. The previous upstream versions remain recorded, marked superseded; no catalog entries are deleted. This report covers the **16 actually registered successor versions** across phases one, two and the completed portion of phase three. It does not claim that the remaining graphics integrations have been completed.

## All registered successor versions

| Phase | Library ID | Previous | Previous upstream release | Successor | Successor upstream release/tag | Release interval | BuildEngine supersession |
| ---: | --- | --- | --- | --- | --- | ---: | --- |
| 1 | `openssl` | 3.5.9 | 2026-09-29 | 3.5.10 | [2026-12-01](https://www.openssl-library.org/news/openssl-3.5-notes/) | 63 days | 2026-12-10 |
| 1 | `curl` | 8.23.0 | 2026-10-14 | 8.24.0 | [2026-12-09](https://curl.se/docs/releases.html) | 56 days | 2026-12-10 |
| 1 | `xz` | 5.8.4 | 2026-09-09 | 5.8.5 | [2026-12-03](https://github.com/tukaani-project/xz/releases/tag/v5.8.5) | 85 days | 2026-12-10 |
| 1 | `libpq` | 18.6 | 2026-08-13 | 18.7 | [2026-11-12](https://www.postgresql.org/docs/18/release-18-7.html) | 91 days | 2026-12-10 |
| 1 | `qpdf` | 12.4.2 | 2026-09-26 | 12.4.3 | [2026-12-05](https://github.com/qpdf/qpdf/blob/main/manual/release-notes.rst) | 70 days | 2026-12-10 |
| 1 | `libdeflate` | 1.26 | 2026-08-22 | 1.27 | [2026-12-01](https://github.com/ebiggers/libdeflate/releases/tag/v1.27) | 101 days | 2026-12-10 |
| 1 | `zstd` | 1.5.7 | 2025-02-19 | 1.6.0 | [2026-11-23](https://github.com/meta/zstd/releases/tag/v1.6.0) | 642 days | 2026-12-10 |
| 1 | `expat` | 2.10.0 | 2026-11-02 | 2.11.0 | [2026-11-23](https://libexpat.github.io/doc/news/) | 21 days | 2026-12-10 |
| 2 | `sqlite` | 3.54.1 | 2026-10-16 | 3.55.0 | [2026-12-07](https://www.sqlite.org/chronology.html) | 52 days | 2026-12-10 |
| 2 | `fmt` | 12.1.0 | 2025-10-29 | 12.2.0 | [2026-06-16](https://github.com/fmtlib/fmt/releases/tag/12.2.0) | 230 days | 2026-12-10 |
| 2 | `poppler` | 26.11.0 | 2026-11-05 | 26.12.0 | [2026-12-03](https://poppler.pages.freedesktop.org/poppler-web-page/) | 28 days | 2026-12-10 |
| 2 | `harfbuzz` | 15.1.0 | 2026-11-04 | 15.2.0 | [2026-11-19](https://github.com/harfbuzz/harfbuzz/releases/tag/15.2.0) | 15 days | 2026-12-10 |
| 2 | `tesseract` | 5.5.4 | 2026-10-28 | 5.5.5 | [2026-11-26](https://github.com/tesseract-ocr/tesseract/releases/tag/5.5.5) | 29 days | 2026-12-10 |
| 3 | `sdl3` | 3.4.20 | 2026-11-03 | 3.4.22 | [2026-12-01](https://github.com/libsdl-org/SDL/releases/tag/release-3.4.22) | 28 days | 2026-12-10 |
| 3 | `vulkan-headers` | 1.4.368 | 2026-11-06 | 1.4.370 | [2026-12-04](https://chromium.googlesource.com/external/github.com/KhronosGroup/Vulkan-Headers/+/refs/tags/v1.4.370) | 28 days | 2026-12-10 |
| 3 | `vulkan-loader` | 1.4.368 | Not verified | 1.4.370 | [2026-12-04](https://chromium.googlesource.com/external/github.com/KhronosGroup/Vulkan-Loader/+/refs/tags/v1.4.370) | Unknown | 2026-12-10 |

The release interval measures the time between upstream publications, not an official end-of-life period. BuildEngine marked the listed predecessors superseded on 10 December; historical artifacts and contracts remain distinguishable from the current selection. The old loader was pinned to a commit rather than a release tag, and its exact publication date is not verified here. For the 15 dated pairs the median interval is **56 days**, ranging from 15 to 642 days. This is a selected maintenance cohort, not a statistical estimate for the entire C++ ecosystem. PostgreSQL 18 itself remains supported; supersession of 18.6 is not end-of-life of the major series.

The catalog retains **126 logical library IDs and 178 versioned integrations**. The C++ PostgreSQL wrapper `libpqxx@8.0.2` is rebuilt against `libpq@18.7` without inventing an additional upstream version.

## One maintenance day, more than one third of the catalog

**44 of 126 logical libraries (34.9%)** are in the selected update and reverse-dependency closure: 16 new upstream coordinates plus 28 additional existing consumers. Twenty-nine existing/current build contracts received a new timestamp, including Poppler's newly registered coordinate. These are engineering scope counts, not a claim that 44 builds have passed or that 44 libraries are vulnerable. The numbers are a snapshot of the consolidated catalog and exclude the six graphics candidates still awaiting integration.

A package can be obsolete for the current stack within weeks of its upstream publication. A periodic collection of downloadable packages cannot by itself decide which build options, ABI contracts, source patches, downstream consumers or security assessments must change. Distribution remains necessary, but it is the output of a continuous maintenance process, not its substitute.

## Why security updates cannot stop at the first package

| Upstream update | Reported CVE count | Evidence and scope |
| --- | ---: | --- |
| OpenSSL 3.5.10 | 5 | Security patch release; highest upstream severity Low. [Release notes](https://www.openssl-library.org/news/openssl-3.5-notes/) |
| curl 8.24.0 | 19 | Release on 9 December; the upstream version page records zero published vulnerabilities for 8.24.0 at the time checked. [Security table](https://curl.se/docs/security.html), [release statistics](https://curl.se/docs/releases.html) |
| Expat 2.11.0 | 3 | Includes CVE-2026-124317, CVE-2026-128241 and CVE-2026-134703. [Maintainer announcement](https://blog.hartwork.org/posts/expat-2-11-0-released/) |
| Zstandard 1.6.0 | 1 | CVE-2026-124851, malformed streaming decompression. [Upstream release](https://github.com/meta/zstd/releases/tag/v1.6.0) |
| PostgreSQL 18.7 | 52 (release series, not libpq count) | Published security total covers the PostgreSQL update as a whole; server, extensions and tools must not be attributed to our client DLL. [Release announcement](https://www.postgresql.org/about/news/postgresql-187-1712-1616-1520-1425-and-19-rc-2-released-3442/), [18.7 notes](https://www.postgresql.org/docs/release/18.7/) |
| XZ 5.8.5 | Not quantified | Security and data-integrity fixes. [Upstream](https://tukaani.org/xz/) |
| QPDF 12.4.3 | Not quantified | Object replacement and numeric parsing correctness; security applicability not established by the cited release notes. [Upstream](https://qpdf.readthedocs.io/en/stable/release-notes.html) |
| SQLite 3.55.0 | Not quantified | Additional denial-of-service hardening and numerous robustness fixes. [Upstream](https://www.sqlite.org/releaselog/3_55_0.html) |
| Poppler 26.12.0 | Not quantified | Includes fixes for crashes on malformed documents. [Upstream](https://poppler.freedesktop.org/releases/) |

Tesseract 5.5.5 additionally reports **nine security advisories** and multiple malformed-input failures ([release](https://github.com/tesseract-ocr/tesseract/releases/tag/5.5.5)). Advisory counts are not automatically CVE counts. XZ 5.8.5 documents at least three distinct GitHub advisory identifiers for corruption, deadlock and encoder reinitialization defects; HarfBuzz documents malformed-font crashes and resource exhaustion. These are actionable maintenance signals even when CVE attribution or native applicability is not yet resolved.

The four individually quantified library releases account for **28 upstream CVE fixes** (5 + 19 + 3 + 1), separate from the 52 security fixes announced for the PostgreSQL release series. These figures are not counts of exploitable findings in the BuildEngine DLLs. Disabled features, the distinction between tools and libraries, source versions, native configuration, and actual artifact evidence all matter. For other releases no reliable release-specific CVE count is established here; unknown is not zero. The live PostgreSQL-backed security inventory and effective-risk assessments are independent evidence and are not available in this repository-only update. No live scan total is asserted.

## Beyond CVE identifiers: the complete maintenance rationale

| Library | Security, robustness or engineering relevance | Source |
| --- | --- | --- |
| `openssl` | TLS/QUIC memory handling, DANE and authenticated encryption; configuration-specific exposure. | [Upstream evidence](https://www.openssl-library.org/news/openssl-3.5-notes/) |
| `curl` | Network protocol security, 448 bug fixes and three changes reported upstream. | [Upstream evidence](https://curl.se/docs/releases.html) |
| `xz` | Encoder corruption, buffer overflow, deadlock and decoder double-free fixes; several advisories, not all scenarios affect every client. | [Upstream evidence](https://github.com/tukaani-project/xz/releases/tag/v5.8.5) |
| `libpq` | Client/server security boundary and database integrity; client DLL applicability requires individual review. | [Upstream evidence](https://www.postgresql.org/docs/18/release-18-7.html) |
| `qpdf` | PDF object replacement correctness and locale-independent numeric parsing; security relevance depends on input and workflow. | [Upstream evidence](https://github.com/qpdf/qpdf/blob/main/manual/release-notes.rst) |
| `libdeflate` | Compression implementation maintenance and downstream OpenEXR compatibility; no confirmed CVE count here. | [Upstream evidence](https://github.com/ebiggers/libdeflate/releases/tag/v1.27) |
| `zstd` | Malformed decompression, memory safety and multithreaded compression correctness. | [Upstream evidence](https://github.com/meta/zstd/releases/tag/v1.6.0) |
| `expat` | XML parser security fixes; relevant to documents and metadata processing. | [Upstream evidence](https://libexpat.github.io/doc/news/) |
| `sqlite` | Robustness and denial-of-service hardening; not every fix applies to the 64-bit build. | [Upstream evidence](https://www.sqlite.org/chronology.html) |
| `fmt` | Formatting correctness, lossless path handling, C/C++ API and module integration; no confirmed CVE count. | [Upstream evidence](https://github.com/fmtlib/fmt/releases/tag/12.2.0) |
| `poppler` | Malformed-document crashes and invalid font names; availability and robustness, not automatically exploitable vulnerabilities. | [Upstream evidence](https://poppler.pages.freedesktop.org/poppler-web-page/) |
| `harfbuzz` | Malformed fonts causing crashes, hangs or excessive memory consumption; shaping correctness and work limits. | [Upstream evidence](https://github.com/harfbuzz/harfbuzz/releases/tag/15.2.0) |
| `tesseract` | Nine security advisories plus crashes, endless loops and timeouts on crafted images or models. | [Upstream evidence](https://github.com/tesseract-ocr/tesseract/releases/tag/5.5.5) |
| `sdl3` | Windows GPU swap chains, Vulkan framebuffer handling, DPI and rare infinite-loop fixes; reliability and interoperability. | [Upstream evidence](https://github.com/libsdl-org/SDL/releases/tag/release-3.4.22) |
| `vulkan-headers` | API registry and generated header synchronization; specification tag, not a full SDK release. | [Upstream evidence](https://chromium.googlesource.com/external/github.com/KhronosGroup/Vulkan-Headers/+/refs/tags/v1.4.370) |
| `vulkan-loader` | Matching generated dispatch and extension tables; native DLL naming and loader/header compatibility. | [Upstream evidence](https://chromium.googlesource.com/external/github.com/KhronosGroup/Vulkan-Loader/+/refs/tags/v1.4.370) |

A crash on crafted input can become an availability problem; incorrect output can threaten integrity; memory access defects can merit investigation before a CVE exists. Conversely a bug in an excluded feature or a server-only component must not be reported as a confirmed vulnerability in our DLL. The infrastructure must record this distinction, retain evidence and reopen assessments when configurations change.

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

## How changes propagate through the native ecosystem

Arrows point from dependency to consumer. Blue nodes identify newly registered versions. Each diagram is generated from selected edges in the actual active XML graph, including extension relationships. Cross-domain edges are intentionally omitted from individual views for readability; the full reverse-closure tables remain authoritative.

### Compression, networking and databases

```mermaid
flowchart LR
   n_libdeflate_1_27["libdeflate@1.27"]
   n_zstd_1_6_0["zstd@1.6.0"]
   n_xz_5_8_5["xz@5.8.5"]
   n_libzip_1_12_1["libzip@1.12.1"]
   n_libarchive_3_8_11["libarchive@3.8.11"]
   n_openssl_3_5_10["openssl@3.5.10"]
   n_curl_8_24_0["curl@8.24.0"]
   n_boost_1_92_0["boost@1.92.0"]
   n_ace_8_0_8["ace@8.0.8"]
   n_tao_4_0_8["tao@4.0.8"]
   n_libpq_18_7["libpq@18.7"]
   n_libpqxx_8_0_2["libpqxx@8.0.2"]
   n_podofo_1_1_2["podofo@1.1.2"]
   n_openxlsx_0_5_1["openxlsx@0.5.1"]
   n_mariadb_connector_c_3_4_11["mariadb-connector-c@3.4.11"]
   n_openexr_3_5_4["openexr@3.5.4"]
   n_cgal_6_2_1["cgal@6.2.1"]
   n_directxtex_2_1_1["directxtex@2.1.1"]
   n_xz_5_8_5 --> n_libzip_1_12_1
   n_zstd_1_6_0 --> n_libzip_1_12_1
   n_xz_5_8_5 --> n_libarchive_3_8_11
   n_zstd_1_6_0 --> n_libarchive_3_8_11
   n_openssl_3_5_10 --> n_libarchive_3_8_11
   n_zstd_1_6_0 --> n_openssl_3_5_10
   n_openssl_3_5_10 --> n_curl_8_24_0
   n_openssl_3_5_10 --> n_boost_1_92_0
   n_openssl_3_5_10 --> n_ace_8_0_8
   n_ace_8_0_8 --> n_tao_4_0_8
   n_openssl_3_5_10 --> n_libpq_18_7
   n_libpq_18_7 --> n_libpqxx_8_0_2
   n_openssl_3_5_10 --> n_podofo_1_1_2
   n_libzip_1_12_1 --> n_openxlsx_0_5_1
   n_boost_1_92_0 --> n_openxlsx_0_5_1
   n_zstd_1_6_0 --> n_mariadb_connector_c_3_4_11
   n_libdeflate_1_27 --> n_openexr_3_5_4
   n_zstd_1_6_0 --> n_openexr_3_5_4
   n_boost_1_92_0 --> n_cgal_6_2_1
   n_openexr_3_5_4 --> n_directxtex_2_1_1
   n_libdeflate_1_27 --> n_directxtex_2_1_1
   n_zstd_1_6_0 --> n_directxtex_2_1_1
   classDef updated fill:#dcecff,stroke:#376ba5,color:#172b45
   class n_libdeflate_1_27,n_zstd_1_6_0,n_xz_5_8_5,n_openssl_3_5_10,n_curl_8_24_0,n_libpq_18_7 updated
```

### Text, document and metadata processing

```mermaid
flowchart LR
   n_vtk_9_7_2["vtk@9.7.2"]
   n_harfbuzz_15_2_0["harfbuzz@15.2.0"]
   n_freetype_2_15_0["freetype@2.15.0"]
   n_xmp_toolkit_7_0_0["xmp-toolkit@7.0.0"]
   n_dng_sdk_1_7_1_2802["dng-sdk@1.7.1.2802"]
   n_skia_153["skia@153"]
   n_expat_2_11_0["expat@2.11.0"]
   n_teckit_2_5_13["teckit@2.5.13"]
   n_podofo_1_1_2["podofo@1.1.2"]
   n_poppler_26_12_0["poppler@26.12.0"]
   n_pdfium_2025_11_19["pdfium@2025.11.19"]
   n_fmt_12_2_0["fmt@12.2.0"]
   n_loguru_2_2_0["loguru@2.2.0"]
   n_loguru_2_2_0 --> n_vtk_9_7_2
   n_fmt_12_2_0 --> n_vtk_9_7_2
   n_freetype_2_15_0 --> n_vtk_9_7_2
   n_harfbuzz_15_2_0 --> n_freetype_2_15_0
   n_expat_2_11_0 --> n_xmp_toolkit_7_0_0
   n_xmp_toolkit_7_0_0 --> n_dng_sdk_1_7_1_2802
   n_expat_2_11_0 --> n_dng_sdk_1_7_1_2802
   n_harfbuzz_15_2_0 --> n_skia_153
   n_freetype_2_15_0 --> n_skia_153
   n_expat_2_11_0 --> n_skia_153
   n_dng_sdk_1_7_1_2802 --> n_skia_153
   n_expat_2_11_0 --> n_teckit_2_5_13
   n_freetype_2_15_0 --> n_podofo_1_1_2
   n_freetype_2_15_0 --> n_poppler_26_12_0
   n_harfbuzz_15_2_0 --> n_poppler_26_12_0
   n_skia_153 --> n_pdfium_2025_11_19
   n_freetype_2_15_0 --> n_pdfium_2025_11_19
   n_fmt_12_2_0 --> n_loguru_2_2_0
   classDef updated fill:#dcecff,stroke:#376ba5,color:#172b45
   class n_harfbuzz_15_2_0,n_expat_2_11_0,n_poppler_26_12_0,n_fmt_12_2_0 updated
```

### Graphics and visualization

```mermaid
flowchart LR
   n_glew_2_3_1["glew@2.3.1"]
   n_opengl_26_2_1["opengl@26.2.1"]
   n_raylib_6_2["raylib@6.2"]
   n_soil2_1_3_0["soil2@1.3.0"]
   n_vtk_9_7_2["vtk@9.7.2"]
   n_skia_153["skia@153"]
   n_pdfium_2025_11_19["pdfium@2025.11.19"]
   n_vulkan_loader_1_4_370["vulkan-loader@1.4.370"]
   n_vulkan_headers_1_4_370["vulkan-headers@1.4.370"]
   n_vulkan_memory_allocator_3_4_0["vulkan-memory-allocator@3.4.0"]
   n_imgui_1_93_0["imgui@1.93.0"]
   n_implot_1_1["implot@1.1"]
   n_raygui_5_0["raygui@5.0"]
   n_opengl_26_2_1 --> n_glew_2_3_1
   n_vulkan_loader_1_4_370 --> n_opengl_26_2_1
   n_vulkan_headers_1_4_370 --> n_opengl_26_2_1
   n_opengl_26_2_1 --> n_raylib_6_2
   n_opengl_26_2_1 --> n_soil2_1_3_0
   n_opengl_26_2_1 --> n_vtk_9_7_2
   n_opengl_26_2_1 --> n_skia_153
   n_vulkan_memory_allocator_3_4_0 --> n_skia_153
   n_skia_153 --> n_pdfium_2025_11_19
   n_vulkan_headers_1_4_370 --> n_vulkan_loader_1_4_370
   n_vulkan_headers_1_4_370 --> n_vulkan_memory_allocator_3_4_0
   n_glew_2_3_1 --> n_imgui_1_93_0
   n_opengl_26_2_1 --> n_imgui_1_93_0
   n_imgui_1_93_0 --> n_implot_1_1
   n_raylib_6_2 --> n_raygui_5_0
   classDef updated fill:#dcecff,stroke:#376ba5,color:#172b45
   class n_vulkan_loader_1_4_370,n_vulkan_headers_1_4_370 updated
```

### From an upstream change to an accepted package

```mermaid
flowchart TD
   A["Upstream releases and advisories"] --> B["Source identity, license and build contract"]
   B --> C["Versioned dependency graph and impact analysis"]
   C --> D["Configuration-aware risk assessment"]
   C --> E["Native BCC64X build and regression tests"]
   D --> F["Review and acceptance gates"]
   E --> F
   F --> G["Artifact hashes, SBOM and package publication"]
   G --> H["StackBuilder resolution and project notifications"]
   H --> A
```

This final diagram represents the maintenance lifecycle, not the execution status of today's builds. A compiler ecosystem benefits when the engineering knowledge needed to reproduce a package remains available between releases: why an option is enabled, which patch is necessary, which native runtime owns a DLL, which dependency version is selected and which tests establish the boundary of confidence. Security monitoring and distribution are then connected to the same evidence rather than operating as disconnected tasks.

## Validation and remaining work

Every declared dependency and extension target exists in the catalog. The current closures were checked for newly introduced multi-version conflicts, cycles and references to the sixteen immediate predecessor versions. Native BCC64X Debug/Release builds, install verification, consumer tests, graphics execution and security assessments remain distinct acceptance gates. Existing upstream version coordinates that receive new dependencies now represent revised build contracts; they are not new upstream releases. No native build success is asserted by this article.

Mesa 26.3.2, Dear ImGui 1.93.1, glslang 16.7.0, DirectX-Headers 1.621.0, DXC 1.10.2611 and the corresponding DXIL validator are still pending independent integration validation. They are not registered or marked superseding in this step. The existing Mesa coordinate is linked to the already registered new Vulkan pair, and its downstream consumers are in the rebuild closure. DXC and DXIL-Validator ownership and dependencies remain unchanged. The additional graphics candidates must pass their own source, patch, ABI and dependency checks before being added.

## The strategic implication for a native C++ ecosystem

The practical challenge for C++Builder is not simply access to more third-party libraries. It is the ability to keep those libraries native, reproducible, compatible and maintainable while upstream development continues. Today's 44-library impact demonstrates why a package catalog must be backed by engineering infrastructure that can react to change, preserve prior evidence and deliver coherent stacks. A well-integrated distribution channel can make the resulting packages accessible; the continuous production and assessment process is what keeps them useful. This is an opportunity to turn the native C++ ecosystem into a sustained capability for industrial, scientific and commercial applications rather than a collection of isolated ports.

[Development news](/news/) · [BuildEngine manual](/manual/buildengine.md)
