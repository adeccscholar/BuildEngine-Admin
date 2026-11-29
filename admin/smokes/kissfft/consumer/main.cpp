#include <kissfft/kiss_fft.h>
#include <print>
int main() {
   kiss_fft_cfg const aCfg = kiss_fft_alloc(8, 0, nullptr, nullptr);
   bool const bPassed = aCfg != nullptr;
   if(aCfg) kiss_fft_free(aCfg);
   std::println("SMOKE|CHECK|kissfft-allocate|{}",bPassed?"PASS":"FAIL");
   std::println("SMOKE|RESULT|{}",bPassed?"PASS":"FAIL");
   return bPassed ? 0 : 1;
}
