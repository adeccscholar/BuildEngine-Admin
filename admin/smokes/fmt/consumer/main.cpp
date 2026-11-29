#include <fmt/format.h>
#include <print>
int main() {
   bool const bPassed = fmt::format("{}", 42) == "42";
   std::println("SMOKE|CHECK|fmt-format|{}|consumer validated",bPassed?"PASS":"FAIL");
   std::println("SMOKE|RESULT|{}|consumer completed",bPassed?"PASS":"FAIL");
   return bPassed ? 0 : 1;
}
