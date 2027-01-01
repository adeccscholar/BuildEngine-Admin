#include <google/protobuf/wrappers.pb.h>
#include <print>
#include <string>

int main() {
   google::protobuf::StringValue aValue;
   aValue.set_value("BuildEngine");
   std::string const strEncoded = aValue.SerializeAsString();
   google::protobuf::StringValue aRoundTrip;
   bool const bParsed = aRoundTrip.ParseFromString(strEncoded);
   bool const bPassed = bParsed && aRoundTrip.value() == "BuildEngine";
   std::println("SMOKE|CHECK|serialization|{}|Protobuf shared runtime roundtrip",
      bPassed ? "PASS" : "FAIL");
   std::println("SMOKE|RESULT|{}|Protobuf native C++ consumer",
      bPassed ? "PASS" : "FAIL");
   return bPassed ? 0 : 1;
}
