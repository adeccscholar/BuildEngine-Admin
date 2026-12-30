#include <shaderc/shaderc.hpp>
#include <cstdint>
#include <print>

int main() {
   shaderc::Compiler aCompiler;
   auto aResult = aCompiler.CompileGlslToSpv(
      "#version 450\nlayout(local_size_x=1) in; void main() {}",
      shaderc_compute_shader, "smoke.comp");
   bool const bCompiled = aResult.GetCompilationStatus() == shaderc_compilation_status_success;
   std::println("SMOKE|CHECK|compile|{}|GLSL compute shader", bCompiled ? "PASS" : "FAIL");
   if (!bCompiled) {
      std::println("SMOKE|RESULT|FAIL|GLSL compilation failed");
      return 1;
      }
   auto const aBegin = aResult.cbegin();
   bool const bValid = aBegin != aResult.cend() && *aBegin == std::uint32_t{0x07230203};
   std::println("SMOKE|CHECK|spirv|{}|SPIR-V magic word", bValid ? "PASS" : "FAIL");
   std::println("SMOKE|RESULT|{}|Shaderc compute shader", bValid ? "PASS" : "FAIL");
   return bValid ? 0 : 2;
   }
