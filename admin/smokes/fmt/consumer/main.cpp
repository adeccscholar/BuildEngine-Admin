#include <fmt/format.h>
#include <print>
int main() {
   bool const bPassed = fmt::format("{}", 42) == "42";
   std::println("SMOKE|CHECK|fmt-format|{}",bPassed?"PASS":"FAIL");
   std::println("SMOKE|RESULT|{}",bPassed?"PASS":"FAIL");
   return bPassed ? 0 : 1;
}
