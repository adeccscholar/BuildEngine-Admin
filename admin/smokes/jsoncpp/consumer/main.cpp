#include <json/json.h>
#include <print>
int main() {
   Json::Value aValue;
   aValue["ok"] = 42;
   bool const bPassed = aValue["ok"].asInt() == 42;
   std::println("SMOKE|CHECK|jsoncpp-roundtrip|{}|consumer validated",bPassed?"PASS":"FAIL");
   std::println("SMOKE|RESULT|{}|consumer completed",bPassed?"PASS":"FAIL");
   return bPassed?0:1;
}
