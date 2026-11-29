#include <scn/scan.h>
int main() { auto aResult = scn::scan<int>("42", "{}"); return aResult && aResult->value() == 42 ? 0 : 1; }
