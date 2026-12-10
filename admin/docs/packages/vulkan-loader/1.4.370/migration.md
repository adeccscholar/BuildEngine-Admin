# vulkan-loader 1.4.370 — BuildEngine integration

The previous 1.4.368 version is retained with its original build contract and marked superseded by 1.4.370. Existing consumers retain their exact historical dependency coordinates.

The exact upstream loader tag reports 1.4.370. The Windows DLL/import naming patch preimage was checked against the tagged loader/CMakeLists.txt. A separate 1.4.370 CMake package config preserves the previous 1.4.368 contract. The dependency is vulkan-headers@1.4.370.

Native BCC64X source-phase patch execution, Debug/Release build and installation, and applicable consumer validation remain pending. Registration does not certify build success.
