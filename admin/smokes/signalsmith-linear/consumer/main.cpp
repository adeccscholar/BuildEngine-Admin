#include <signalsmith-linear/stft.h>
#include <print>

int main() {
   signalsmith::linear::DynamicSTFT<float> theTransform;
   theTransform.configure(1U,1U,256U);
   bool const bPassed=theTransform.blockSamples()==256U &&
      theTransform.fftSamples()>=256U;
   std::println("SMOKE|CHECK|functional|{}|signalsmith-linear STFT",bPassed?"PASS":"FAIL");
   std::println("SMOKE|RESULT|{}|signalsmith-linear STFT",bPassed?"PASS":"FAIL");
   return bPassed?0:1;
}
