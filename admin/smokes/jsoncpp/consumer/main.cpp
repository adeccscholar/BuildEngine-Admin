#include <json/json.h>
int main() { Json::Value aValue; aValue["ok"] = 42; return aValue["ok"].asInt() == 42 ? 0 : 1; }
