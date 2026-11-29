#include <loguru/loguru.hpp>
#include <print>
int main() {
   LOG_F(INFO, "BuildEngine Loguru consumer");
   std::println("SMOKE|CHECK|loguru-logging|PASS");
   std::println("SMOKE|RESULT|PASS");
   return 0;
}
