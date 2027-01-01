#include <qwen.h>
#include <print>
#include <string_view>

int main() {
   bool bPassed = true;
   auto Check = [&bPassed](std::string_view svId, bool bOk, std::string_view svDetail) {
      std::println("SMOKE|CHECK|{}|{}|{}", svId, bOk ? "PASS" : "FAIL", svDetail);
      bPassed = bPassed && bOk;
      };
   qt_log_set([](qt_log_level, char const*, void*) {}, nullptr);
   qt_init_params aInit {};
   qt_tts_params aTts {};
   qt_init_default_params(&aInit);
   qt_tts_default_params(&aTts);
   char const* szVersion = qt_version();
   Check("version", szVersion && *szVersion, "Runtime version available");
   Check("abi", aInit.abi_version == QT_ABI_VERSION && aTts.abi_version == QT_ABI_VERSION, "Public ABI defaults");
   Check("defaults", aTts.max_new_tokens == 2048 && aInit.max_batch == 1 && aInit.codec_chunk_sec > 0.0f, "Upstream defaults");
   auto* pContext = qt_init(nullptr);
   Check("invalid-init", pContext == nullptr, "Missing initialization parameters rejected");
   char const* szError = qt_last_error();
   Check("error", szError && *szError, "Error diagnostic available");
   qt_free(pContext);
   qt_audio aAudio {};
   qt_voice_ref aRef {};
   Check("synthesis", qt_synthesize(nullptr, &aTts, &aAudio) == QT_STATUS_INVALID_PARAMS, "Null synthesis context rejected");
   Check("reference", qt_extract_voice_ref(nullptr, nullptr, 0, &aRef) == QT_STATUS_INVALID_PARAMS, "Null reference context rejected");
   qt_audio_free(&aAudio);
   qt_voice_ref_free(&aRef);
   std::println("SMOKE|RESULT|{}|Qwen native ABI consumer", bPassed ? "PASS" : "FAIL");
   return bPassed ? 0 : 1;
   }
