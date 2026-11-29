#include <tao/pegtl.hpp>
namespace pegtl = tao::pegtl;
int main() { return pegtl::parse<pegtl::plus<pegtl::digit>>(pegtl::memory_input<>("123", "test")) ? 0 : 1; }
