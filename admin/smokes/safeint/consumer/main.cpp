#include <print>
int Report(bool bPassed) {
   std::println("SMOKE|CHECK|operation|{}|Native header operation", bPassed ? "PASS" : "FAIL");
   std::println("SMOKE|RESULT|{}|safeint consumer", bPassed ? "PASS" : "FAIL");
   return bPassed ? 0 : 1;
   }
#include <SafeInt.hpp>
#include <limits>
int main() { int i{}; bool b = SafeAdd(20,22,i) && i == 42 && !SafeAdd(std::numeric_limits<int>::max(),1,i); return Report(b); }
