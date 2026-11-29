#include <loguru/loguru.hpp>
#include <print>
int main() {
   LOG_F(INFO, "BuildEngine Loguru consumer");
   std::println("SMOKE|CHECK|loguru-logging|PASS|message accepted");
   std::println("SMOKE|RESULT|PASS|consumer completed");
   return 0;
}
