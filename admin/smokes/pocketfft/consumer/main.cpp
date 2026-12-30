#include <pocketfft_hdronly.h>
#include <algorithm>
#include <array>
#include <ranges>
#include <cmath>
#include <complex>
#include <print>

int main() {
   std::array<double,8> const arrSamples{1,0,0,0,0,0,0,0};
   std::array<std::complex<double>,5> arrSpectrum{};
   pocketfft::r2c(pocketfft::shape_t{arrSamples.size()},
      pocketfft::stride_t{sizeof(double)},
      pocketfft::stride_t{sizeof(std::complex<double>)},
      0U,true,arrSamples.data(),arrSpectrum.data(),1.0,1U);
   bool const bPassed=std::ranges::all_of(arrSpectrum,[](std::complex<double> const& theValue) {
      return std::abs(theValue-std::complex<double>{1.0,0.0})<1e-10;
   });
   std::println("SMOKE|CHECK|functional|{}|pocketfft impulse FFT",bPassed?"PASS":"FAIL");
   std::println("SMOKE|RESULT|{}|pocketfft impulse FFT",bPassed?"PASS":"FAIL");
   return bPassed?0:1;
}
