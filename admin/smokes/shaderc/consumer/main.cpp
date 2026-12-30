#include <shaderc/shaderc.hpp>
#include <cstdint>

int main() {
   shaderc::Compiler aCompiler;
   auto aResult = aCompiler.CompileGlslToSpv(
      "#version 450\nlayout(local_size_x=1) in; void main() {}",
      shaderc_compute_shader, "smoke.comp");
   if (aResult.GetCompilationStatus() != shaderc_compilation_status_success)
      return 1;
   auto aBegin = aResult.cbegin();
   return aBegin != aResult.cend() && *aBegin == std::uint32_t{0x07230203} ? 0 : 2;
   }
