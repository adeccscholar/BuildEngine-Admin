#include <verdict.h>
#include <print>
int main() {
   bool const bPassed = VERDICT_VERSION >= 140;
   std::println("SMOKE|CHECK|verdict-version|{}|consumer validated",bPassed?"PASS":"FAIL");
   std::println("SMOKE|RESULT|{}|consumer completed",bPassed?"PASS":"FAIL");
   return bPassed?0:1;
}
