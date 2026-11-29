#include <verdict.h>
#include <print>
int main() {
   bool const bPassed = VERDICT_VERSION >= 140;
   std::println("SMOKE|CHECK|verdict-version|{}",bPassed?"PASS":"FAIL");
   std::println("SMOKE|RESULT|{}",bPassed?"PASS":"FAIL");
   return bPassed?0:1;
}
