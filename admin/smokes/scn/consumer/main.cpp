#include <scn/scan.h>
#include <print>
int main() {
   auto aResult = scn::scan<int>("42", "{}");
   bool const bPassed = aResult && aResult->value() == 42;
   std::println("SMOKE|CHECK|scn-scan-int|{}",bPassed?"PASS":"FAIL");
   std::println("SMOKE|RESULT|{}",bPassed?"PASS":"FAIL");
   return bPassed ? 0 : 1;
}
