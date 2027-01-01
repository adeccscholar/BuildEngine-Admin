#include <flatbuffers/idl.h>
#include <print>

int main() {
   flatbuffers::Parser aParser;
   bool const bParsed = aParser.Parse("table Record { id:int; } root_type Record;");
   std::println("SMOKE|CHECK|schema|{}|Native FlatBuffers schema parser",
      bParsed ? "PASS" : "FAIL");
   std::println("SMOKE|RESULT|{}|FlatBuffers shared library consumer",
      bParsed ? "PASS" : "FAIL");
   return bParsed ? 0 : 1;
}
