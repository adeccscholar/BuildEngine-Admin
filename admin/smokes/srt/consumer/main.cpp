#include <srt/srt.h>
#include <print>

int main() {
   bool const bStartup = srt_startup() == 0;
   bool bSocket = false;
   bool bCleanup = false;
   if (bStartup) {
      auto const aSocket = srt_create_socket();
      if (aSocket != SRT_INVALID_SOCK)
         bSocket = srt_close(aSocket) == 0;
      bCleanup = srt_cleanup() == 0;
      }
   bool const bVersion = srt_getversion() == 0x010504U;
   std::println("SMOKE|CHECK|version|{}|SRT 1.5.4", bVersion ? "PASS" : "FAIL");
   std::println("SMOKE|CHECK|startup|{}|SRT startup", bStartup ? "PASS" : "FAIL");
   std::println("SMOKE|CHECK|socket|{}|SRT socket lifecycle", bSocket ? "PASS" : "FAIL");
   std::println("SMOKE|CHECK|cleanup|{}|SRT cleanup", bCleanup ? "PASS" : "FAIL");
   bool const bPassed = bVersion && bStartup && bSocket && bCleanup;
   std::println("SMOKE|RESULT|{}|SRT consumer", bPassed ? "PASS" : "FAIL");
   return bPassed ? 0 : 1;
   }
