#include <signalsmith-stretch.h>
#include <print>

int main() {
   signalsmith::stretch::SignalsmithStretch<float> theStretch;
   theStretch.configure(1,256,64);
   bool const bPassed=theStretch.blockSamples()==256 &&
      theStretch.intervalSamples()==64;
   std::println("SMOKE|CHECK|functional|{}|signalsmith-stretch configuration",bPassed?"PASS":"FAIL");
   std::println("SMOKE|RESULT|{}|signalsmith-stretch configuration",bPassed?"PASS":"FAIL");
   return bPassed?0:1;
}
