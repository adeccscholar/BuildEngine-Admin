#include <flatbuffers/idl.h>
int main() {
   flatbuffers::Parser aParser;
   return !aParser.Parse("table Record { id:int; } root_type Record;");
}
