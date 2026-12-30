# Native VideoDubbing: BuildEngine package integration

Source of requirements: [BuildEngine/docs/NATIVE_VIDEO_DUBBING_CONCEPT.md](https://github.com/adeccscholar/BuildEngine/blob/main/docs/NATIVE_VIDEO_DUBBING_CONCEPT.md).

Date: 2026-12-30. These entries are **declared** contracts, not evidence of a successful BCC64X Release/Debug build. Upstream archive SHA-256 values, source download/extraction, native DLL import libraries, and consumer-smoke executions are **[nicht verifiziert]**. No existing package or project stack was modified.

## New independent package coordinates

| Coordinate | Mode | Pinned upstream evidence | Acceptance |
|---|---|---|---|
| pocketfft@2026.04.10 | Header-only | mreineck/pocketfft commit 32424d2067c2e8043dc646a4e49754b2b40cc549, BSD-3-Clause | Impulse FFT smoke |
| signalsmith-linear@0.6.6 | Header-only | Signalsmith-Audio/linear commit 7bb1c8f36794d6980080ce817c91f8da8fe56a66, MIT | Native STFT initialization smoke |
| signalsmith-stretch@1.4.0 | Header-only | Signalsmith-Audio/signalsmith-stretch commit a670068d9aeb64913331d5cc29337b19a457a7df, MIT | Native stretch initialization smoke; direct dependency on signalsmith-linear |
| libsamplerate@0.2.2 | BCC64X DLL | Official upstream tag 0.2.2, BSD-2-Clause | Real resampling, import library, DLL loader |
| libsndfile@1.2.2 | BCC64X DLL | Official upstream tag 1.2.2, LGPL-2.1-or-later | WAV/PCM roundtrip, import library, DLL loader |
| ggml@1.3.0 | BCC64X DLLs, CPU only | ggml-org/ggml v1.3.0, MIT | CPU tensor, three DLLs and import libraries |

**No artificial dependency on an external host compiler, Python runtime, or static library fallback is permitted.** libsndfile's external Xiph and MPEG codecs are intentionally disabled for the isolated WAV/PCM foundation. libsamplerate tests/examples are disabled, while the independent native BuildEngine smoke remains required. ggml is explicitly CPU-only; Vulkan is a separate stage with pinned tools and its own smoke.

## Critical Signalsmith consumer closure

The upstream `signalsmith-stretch.h` includes `signalsmith-linear/stft.h`. The latter includes `./fft.h`. A package containing only Stretch is incomplete. The new `signalsmith-linear` package publishes `include/signalsmith-linear/stft.h` and `fft.h`, and the Stretch contract declares a version-exact direct dependency. This does **not** make either package a DLL.

## ggml source revision comparison

The GitHub Git tree blobs of `include/ggml.h`, `src/ggml-cpu/ggml-cpu.cpp`, and `src/ggml.cpp` were compared at the following tags:

| File | ggml v1.3.0 | llama.cpp v1.2.0 embedded ggml | whisper.cpp v1.9.6 embedded ggml |
|---|---|---|---|
| ggml.h | fd988ce1773b5f5e6997f3df880b76dd6e39fcb2 | identical | 2341fa6c107e84004d2b604d41f632962e9a54f2, different |
| ggml-cpu.cpp | bd05bfbb854d56762147759ba2b5850bd1e0314f | identical | 29783400186d0cc4b4b64ed85cea93e2b4c4ad34, different |
| ggml.cpp | 0d388d45536d1fb6fd39ee35a5b8e0583e212b54 | identical | identical |

These three identical blobs are *not* proof of complete ABI or CMake build compatibility. The ggml CMakeLists.txt files in llama.cpp and the standalone ggml repository also differ. **Do not** automatically force whisper.cpp, llama.cpp or TTS code to link to the new independent ggml DLL or load their same-named embedded ggml DLLs into one process. Their runtime ownership, DLL naming, architecture, provenance, and loader behavior remain a release gate.

## Remaining gated libraries

- **FFmpeg:** Source configuration, external assembler/Make tool provisioning, explicit LGPL-only codec closure, real BCC64X shared ABI, audio/video import and remux smoke unverified. Do not select GPL/nonfree build flags.
- **whisper.cpp v1.9.6:** Bundled ggml differs from the standalone ggml v1.3.0 snapshot. Native ASR DLL, dependency isolation, model availability and timestamped German speech smoke remain unverified.
- **llama.cpp v1.2.0:** Three examined ggml source blobs match standalone ggml, but this does not establish a shared-DLL contract. Native GGUF translation smoke pending.
- **ONNX Runtime v1.32.0:** Build uses a large separate third-party closure and provider/toolchain machinery; native BCC64X DLL, model and provider smoke unverified. No foreign-ABI binaries.
- **sherpa-onnx:** A model-asset release tag is not a suitable native library coordinate. Exact source revision, ONNX Runtime compatibility, speaker diarization model licenses and DLL outputs must be pinned first.
- **Qwen3-TTS:** A model, **not** a BuildEngine library contract. The complete native tokenizer, autoregressive generation and audio decoding stack must be proven before claiming voice cloning.
- **Silero VAD:** An optional model artefact, not a C++ library; model distribution and checksum are separate gates.

## Validation checklist

1. Download archives and independently capture SHA-256 before marking source provenance verified. A Git tag/commit hash is not an archive checksum.
2. Run BuildEngine Admin XSD and contract validation and confirm no changed legacy library timestamps.
3. Build Debug and Release with BCC64X, Ninja, dynamic runtime and independently named import libraries.
4. Execute all declared C++23 consumer smokes; record native results and correct any actual BCC64X failure in the new library's isolated contract only.
5. Verify installed license files, CycloneDX SBOM, artifact inventories, package ZIP format and publication. LGPL distribution obligations and codec patent review remain separate approval gates.
6. Only after these checks decide whether VideoDubbing needs a new StackBuilder selection in BuildEngine-Tests. Existing stacks stay untouched.

## Version normalization

PocketFFT uses the Gentoo snapshot version 2026.04.10 (not an upstream release tag), pinned to original upstream commit 32424d2067c2e8043dc646a4e49754b2b40cc549. Signalsmith uses upstream tags Stretch 1.4.0 and Linear 0.6.6. Stretch upstream specifies Linear 0.6.4; the deliberate selection of 0.6.6 requires native consumer validation.

## Current contract update (30 December 2026)

The earlier CPU-only ggml and candidate sections above are historical. The current catalog declares combined CPU/Vulkan ggml 1.3.0, Shaderc 2026.4, glslang 16.7.0, llama.cpp 1.2.0, whisper.cpp **1.9.5** (not the earlier examined 1.9.6), SRT 1.5.4 and FFmpeg 8.1.4. Both inference libraries select managed ggml. Native ABI, model-backed tests and Vulkan acceptance remain distinct gates. See the [version-specific package index](packages/README.md). The operator reported earlier audio and CPU ggml production completion and llama.cpp build completion; no blanket current Ready claim is made. Wirecast live translation remains a 10–20 second target.
