#include <loguru.hpp>
#include <print>
#include <string_view>

int main() {
   bool bCaptured = false;
   loguru::g_stderr_verbosity = loguru::Verbosity_OFF;

   loguru::add_callback(
      "buildengine-smoke",
      [](void* pUserData, loguru::Message const& aMessage) {
         bool& bObserved = *static_cast<bool*>(pUserData);
         bObserved = bObserved ||
            std::string_view(aMessage.message) == "BuildEngine Loguru consumer";
      },
      &bCaptured,
      loguru::Verbosity_INFO);

   LOG_F(INFO, "BuildEngine Loguru consumer");
   bool const bRemoved = loguru::remove_callback("buildengine-smoke");
   bool const bPassed = bCaptured && bRemoved;

   std::println("SMOKE|CHECK|loguru-logging|{}|callback captured the message and was removed",
      bPassed ? "PASS" : "FAIL");
   std::println("SMOKE|RESULT|{}|consumer completed",
      bPassed ? "PASS" : "FAIL");
   return bPassed ? 0 : 1;
}
