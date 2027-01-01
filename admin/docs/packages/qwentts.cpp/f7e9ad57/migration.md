# qwentts.cpp f7e9ad57

Pinned upstream f7e9ad57e01b2fb6a3f55785d683e09a19cc0153. MIT. Snapshot coordinate, not an upstream release.

Fresh source build using BCC64X, Ninja, dynamic runtime and managed GGML 1.3.0 with CPU/Vulkan. No bundled GGML or local application DLL. Release and Debug install qwen.dll, libqwen.lib and qwen.h in the versioned package. No CMake package export is installed or published.

The package consumer explicitly selects Release or Debug and validates version, ABI defaults, invalid initialization, error reporting, synthesis and reference error paths. It emits the required SMOKE CHECK/RESULT protocol and routes expected runtime diagnostics away from stderr. No model is required for this ABI test; actual synthesis remains a separate application qualification.

Operator reported a publish failure; the invalid export mapping was removed. Native rerun and model synthesis qualification remain pending.
