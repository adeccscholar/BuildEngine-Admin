#include <print>
int Report(bool bPassed) {
   std::println("SMOKE|CHECK|operation|{}|Native header operation", bPassed ? "PASS" : "FAIL");
   std::println("SMOKE|RESULT|{}|microsoft-gsl consumer", bPassed ? "PASS" : "FAIL");
   return bPassed ? 0 : 1;
   }
#include <gsl/gsl>
#include <array>
int main() { std::array<int, 3> a{1,2,3}; gsl::span<int> s(a); bool b = s.size() == 3 && s[1] == 2; return Report(b); }
