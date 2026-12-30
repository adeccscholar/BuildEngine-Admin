#include <ggml.h>
#include <print>
#include <string_view>

int main() {
   ggml_init_params const theParams{1024U*1024U,nullptr,false};
   ggml_context* const pContext=ggml_init(theParams);
   if(pContext==nullptr) {
      std::println("SMOKE|CHECK|context|FAIL|cannot initialize ggml context");
      std::println("SMOKE|RESULT|FAIL|cannot initialize ggml context");
      return 1;
   }
   ggml_tensor* const pTensor=ggml_new_tensor_1d(pContext,GGML_TYPE_F32,16);
   bool const bPassed=pTensor!=nullptr && pTensor->ne[0]==16 &&
      std::string_view{ggml_type_name(GGML_TYPE_F32)}=="f32";
   ggml_free(pContext);
   std::println("SMOKE|CHECK|functional|{}|ggml CPU tensor",bPassed?"PASS":"FAIL");
   std::println("SMOKE|RESULT|{}|ggml CPU tensor",bPassed?"PASS":"FAIL");
   return bPassed?0:1;
}
