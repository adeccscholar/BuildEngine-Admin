# AI model catalog, revision 1

The independent model catalog is `admin/build-ai-models.xml`, with
`admin/schemas/build-ai-models.xsd`. The catalog is initially the supplied
proposal: it describes selectable artifacts, not released inference stacks.
It is not a library build file, is not added to BuildEngine's library FSM,
and has no effect on existing library timestamps or package state.

AIModelComposer in BuildEngine reads the catalog explicitly. VideoDubb and
DeckKernel are consumers of separately installed data and native packages.
The dependency coordinates refer to the current library catalog; they do
not request a library build. Runtime qualification must use the exact
installed Release/Debug package closure and backend (CPU/Vulkan separately).

For an eligible artifact, the composer must require a pinned 40-hex source
revision, at least one artifact, a revision-pinned HTTPS URL, a SHA-256,
and safe relative artifact paths. All files of one model must pass
verification before installation becomes visible. Optional bytes is an
additional integrity constraint. Duplicate identifiers and paths
(including Windows case collisions) are forbidden. Blocked model entries
are informational and must not be downloaded. No automatic download of
all eligible models is implied.

SHA-256 values and licenses are supplied catalog metadata, not proof of
local download or redistribution rights. Runtime status remains pending
or blocked until there is independent native evidence. Even a verified
file does not prove a model can be loaded or used for inference. No model
files, third-party weights, or new license terms are distributed here.

Initial VideoDubb qualification targets: Whisper large-v3-turbo and
Qwen3-4B Q4_K_M. Qwen3-8B and full Whisper large-v3 are reference variants.
DeckKernel image embeddings are prepared, not activated for inference;
preprocessing, operator compatibility and output semantics remain open.
TTS and diarization remain blocked pending native runtime and complete
artifact contracts.
