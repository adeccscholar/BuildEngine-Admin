#include <samplerate.h>
#include <array>
#include <cmath>
#include <print>

int main() {
   std::array<float,8> const arrInput{0,1,0,-1,0,1,0,-1};
   std::array<float,16> arrOutput{};
   SRC_DATA theData{};
   theData.data_in=arrInput.data();
   theData.data_out=arrOutput.data();
   theData.input_frames=static_cast<long>(arrInput.size());
   theData.output_frames=static_cast<long>(arrOutput.size());
   theData.src_ratio=2.0;
   theData.end_of_input=1;
   int const iError=src_simple(&theData,SRC_LINEAR,1);
   bool const bPassed=iError==0 && theData.output_frames_gen>0 &&
      std::isfinite(arrOutput[0]);
   std::println("SMOKE|CHECK|functional|{}|libsamplerate native resampling",bPassed?"PASS":"FAIL");
   std::println("SMOKE|RESULT|{}|libsamplerate native resampling",bPassed?"PASS":"FAIL");
   return bPassed?0:1;
}
