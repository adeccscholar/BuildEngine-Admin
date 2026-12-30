#include <sndfile.h>
#include <array>
#include <filesystem>
#include <print>

int main() {
   std::filesystem::path const theFile="buildengine-audio-smoke.wav";
   SF_INFO theInfo{};
   theInfo.samplerate=16000;
   theInfo.channels=1;
   theInfo.format=SF_FORMAT_WAV|SF_FORMAT_PCM_16;
   SNDFILE* const pOutput=sf_open(theFile.string().c_str(),SFM_WRITE,&theInfo);
   if(pOutput==nullptr) {
      std::println("SMOKE|CHECK|wav-create|FAIL|cannot create WAV");
      std::println("SMOKE|RESULT|FAIL|cannot create WAV");
      return 1;
   }
   std::array<short,8> const arrSamples{0,100,200,100,0,-100,-200,-100};
   sf_count_t const iWritten=sf_write_short(pOutput,arrSamples.data(),
      static_cast<sf_count_t>(arrSamples.size()));
   int const iClose=sf_close(pOutput);
   SF_INFO theReadInfo{};
   SNDFILE* const pInput=sf_open(theFile.string().c_str(),SFM_READ,&theReadInfo);
   std::array<short,8> arrRead{};
   sf_count_t const iRead=pInput ?
      sf_read_short(pInput,arrRead.data(),static_cast<sf_count_t>(arrRead.size())) : 0;
   if(pInput) sf_close(pInput);
   std::error_code theError;
   std::filesystem::remove(theFile,theError);
   bool const bPassed=iWritten==8 && iClose==0 && iRead==8 &&
      arrSamples==arrRead && theReadInfo.samplerate==16000;
   std::println("SMOKE|CHECK|functional|{}|libsndfile WAV roundtrip",bPassed?"PASS":"FAIL");
   std::println("SMOKE|RESULT|{}|libsndfile WAV roundtrip",bPassed?"PASS":"FAIL");
   return bPassed?0:1;
}
