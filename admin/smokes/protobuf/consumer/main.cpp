#include <google/protobuf/wrappers.pb.h>
#include <string>
int main() {
   google::protobuf::StringValue aValue;
   aValue.set_value("BuildEngine");
   std::string const strEncoded = aValue.SerializeAsString();
   google::protobuf::StringValue aRoundTrip;
   return !aRoundTrip.ParseFromString(strEncoded) || aRoundTrip.value() != "BuildEngine";
}
