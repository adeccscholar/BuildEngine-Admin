# Native Unicode and serialization libraries — 2027-01-01

## Scope and invariants

Three new, isolated Schema-17 entries have been added to `admin/build-libraries.xml`. No pre-existing library, version, dependency edge, managed package, patch or Smoke Test was modified. BCC64X on Win64x, Ninja, original upstream CMake files, Release and Debug, and **dynamic native libraries only** remain mandatory. External libraries must not be silently switched to static linkage and native runtime `-tR` enforcement remains in effect.

| Package | Source identity | Artifact archive SHA-256 | Dependency |
| --- | --- | --- | --- |
| utf8proc 2.12.0 | JuliaStrings/utf8proc `v2.12.0` | `f564011d38b2888d583d510b08e69ffa15aa117155db1b9b49ef1dfe1fa25111` | none |
| protobuf 37.0 | protocolbuffers/protobuf `v37.0` official release ZIP | `8d4bc3e917d6a11ffe29a59d6e36a25d1b85326efa6006c64181c4bb89005fd5` | existing Abseil 20260817.0 |
| flatbuffers 26.12.11 | google/flatbuffers `v26.12.11` tag archive | `e08a67d118193cde575ad720f8c153984cfa2309971343cf7196612e689cb301` | none |

The first two checksums are from publicly published source package metadata; the FlatBuffers checksum refers to the versioned GitHub tag archive indexed by Fossies. The BuildEngine source download step is responsible for enforcing all three checksums. **No source download or local BCC64X build has been executed in this session.**

## Producer contracts

- **utf8proc**: upstream CMake `BUILD_SHARED_LIBS=ON`, `UTF8PROC_INSTALL=ON`; native public C header `utf8proc.h`; MIT and Unicode terms preserved under `licenses/utf8proc/LICENSE.md`. A C consumer tests normalization and the upstream `utf8proc_free` function introduced by 2.12.0.
- **protobuf**: upstream `protobuf_BUILD_SHARED_LIBS=ON`, compiler `protoc.exe`, C++ runtime, explicitly shared; `protobuf_LOCAL_DEPENDENCIES_ONLY=ON`, fetch dependencies forbidden, use previously installed Abseil. The source release contains additional utf8-range/upb components whose build and license ownership must be inspected after actual configuration. **Do not declare a passing dynamic-only release if embedded static libraries remain.** An isolated consumer round-trips a Protobuf string message and links the upstream CMake package. No downstream OpenCV contract was changed.
- **flatbuffers**: upstream `FLATBUFFERS_BUILD_FLATLIB=OFF` to avoid its static library, `FLATBUFFERS_BUILD_SHAREDLIB=ON` for the shared native library, `FLATBUFFERS_BUILD_FLATC=ON` for the compiler, tests disabled during producer compilation. A native C++ consumer parses a schema and links the produced shared-library import library.

All three publish the upstream-installed headers, import libraries, runtime DLLs and any upstream CMake package files. The initial `require` checks intentionally validate installed directories, public headers and actual compiler executables rather than guessing every DLL or import-library name before the first BCC64X build. The consumer smokes then require a loadable link/runtime closure.

## Native qualification gates

1. BuildEngine XML/schema validation and source-archive SHA-256 checks.
2. Fresh BCC64X Release **and** Debug CMake configure, native DLL-only build and install; inspect actual DLL/import names and their PE dependencies.
3. Check that install paths and publish CMake files match the *actual* producer artifact contract, not assumed Windows naming.
4. Execute both native consumer smoke configurations for all three libraries; ensure runtime DLL closure is complete and no static fallback or embedded conflicting Abseil is present.
5. For Protobuf, verify `protoc.exe` matches the runtime and verify managed Abseil and utf8-range linkage; add a separate upstream package only where the actual build demonstrates that one is needed.
6. Record upstream test feasibility, license/SBOM evidence, warnings and CVEs; documentation warnings are never build abort conditions.

**Qualification status:** Contract entries and smoke source files committed. No native compiler run, PE import audit, source checksum enforcement, upstream test, consumer smoke PASS, publish PASS, or installation PASS was observed. Treat all three new entries as *build pending*, not production-qualified.
