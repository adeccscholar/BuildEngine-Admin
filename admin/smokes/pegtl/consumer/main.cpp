#include <tao/pegtl.hpp>
#include <print>
namespace pegtl = tao::pegtl;
int main() {
   pegtl::memory_input aInput("123", "buildengine-pegtl");
   bool const bPassed = pegtl::parse<pegtl::seq<pegtl::plus<pegtl::digit>, pegtl::eof>>(aInput);
   std::println("SMOKE|CHECK|pegtl-parse|{}",bPassed?"PASS":"FAIL");
   std::println("SMOKE|RESULT|{}",bPassed?"PASS":"FAIL");
   return bPassed ? 0 : 1;
}
