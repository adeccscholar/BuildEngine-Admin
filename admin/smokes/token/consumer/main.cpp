#include <token/Token.h>
#include <token/json/jsonToken.h>
#include <print>
int main() {
   token_NAMESPACE::Token const aToken {"BuildEngine"};
   nlohmann::json const aJson = aToken;
   auto const aCopy = aJson.get<token_NAMESPACE::Token>();
   bool const bPassed = aToken.valid() && aCopy == aToken && aCopy.data() == "BuildEngine";
   std::println("SMOKE|CHECK|token-json|{}|interning and JSON roundtrip", bPassed ? "PASS" : "FAIL");
   std::println("SMOKE|RESULT|{}|token consumer", bPassed ? "PASS" : "FAIL");
   return bPassed ? 0 : 1;
   }
