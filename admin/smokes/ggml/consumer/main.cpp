#include <ggml.h>
#include <ggml-alloc.h>
#include <ggml-backend.h>
#include <ggml-cpu.h>
#include <ggml-vulkan.h>
#include <array>
#include <cstdio>
#include <memory>
#include <print>

namespace {
bool CheckBackend(ggml_backend_t aBackend) {
   if (!aBackend) return false;
   std::unique_ptr<ggml_backend, decltype(&ggml_backend_free)> aOwner(aBackend, ggml_backend_free);
   ggml_init_params const theParams{1024U * 1024U, nullptr, true};
   std::unique_ptr<ggml_context, decltype(&ggml_free)> aContext(ggml_init(theParams), ggml_free);
   if (!aContext) return false;
   auto* pLeft = ggml_new_tensor_1d(aContext.get(), GGML_TYPE_F32, 4);
   auto* pRight = ggml_new_tensor_1d(aContext.get(), GGML_TYPE_F32, 4);
   auto* pSum = ggml_add(aContext.get(), pLeft, pRight);
   auto* pGraph = ggml_new_graph(aContext.get());
   ggml_build_forward_expand(pGraph, pSum);
   std::unique_ptr<ggml_backend_buffer, decltype(&ggml_backend_buffer_free)> aBuffer(
      ggml_backend_alloc_ctx_tensors(aContext.get(), aBackend), ggml_backend_buffer_free);
   if (!aBuffer) return false;
   std::array<float, 4> const aLeft{1, 2, 3, 4}, aRight{4, 3, 2, 1}, aExpected{5, 5, 5, 5};
   std::array<float, 4> aActual{};
   ggml_backend_tensor_set(pLeft, aLeft.data(), 0, sizeof(aLeft));
   ggml_backend_tensor_set(pRight, aRight.data(), 0, sizeof(aRight));
   if (ggml_backend_graph_compute(aBackend, pGraph) != GGML_STATUS_SUCCESS) return false;
   ggml_backend_tensor_get(pSum, aActual.data(), 0, sizeof(aActual));
   return aActual == aExpected;
   }
}

int main() {
   ggml_log_set([](ggml_log_level aLevel, char const* szMessage, void*) {
      if (aLevel == GGML_LOG_LEVEL_ERROR || aLevel == GGML_LOG_LEVEL_WARN)
         std::print(stderr, "{}", szMessage);
      }, nullptr);
   bool const bCpu = CheckBackend(ggml_backend_cpu_init());
   std::println("SMOKE|CHECK|cpu|{}|CPU tensor addition", bCpu ? "PASS" : "FAIL");
   int const iDevices = ggml_backend_vk_get_device_count();
   bool bVulkan = true;
   if (iDevices > 0) {
      bVulkan = CheckBackend(ggml_backend_vk_init(0));
      std::println("SMOKE|CHECK|vulkan|{}|Vulkan tensor addition", bVulkan ? "PASS" : "FAIL");
      }
   else {
      std::println("Vulkan device unavailable; CPU remains mandatory");
      }
   bool const bPassed = bCpu && bVulkan;
   std::println("SMOKE|RESULT|{}|ggml backend computation", bPassed ? "PASS" : "FAIL");
   return bPassed ? 0 : 1;
   }
