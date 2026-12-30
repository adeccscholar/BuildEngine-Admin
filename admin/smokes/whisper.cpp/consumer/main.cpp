#include <whisper.h>
#include <print>
#include <string_view>

int main() {
   char const* szVersion = whisper_version();
   bool const bVersion = szVersion && std::string_view(szVersion) == "1.9.5";
   auto const theParams = whisper_full_default_params(WHISPER_SAMPLING_GREEDY);
   bool const bParams = theParams.strategy == WHISPER_SAMPLING_GREEDY;
   std::println("SMOKE|CHECK|version|{}|Whisper 1.9.5", bVersion ? "PASS" : "FAIL");
   std::println("SMOKE|CHECK|params|{}|Native inference defaults", bParams ? "PASS" : "FAIL");
   bool const bPassed = bVersion && bParams;
   std::println("SMOKE|RESULT|{}|Whisper consumer", bPassed ? "PASS" : "FAIL");
   return bPassed ? 0 : 1;
   }
