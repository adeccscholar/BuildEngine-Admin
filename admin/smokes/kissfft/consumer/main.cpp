#include <kissfft/kiss_fft.h>
int main() { kiss_fft_cfg aCfg = kiss_fft_alloc(8, 0, nullptr, nullptr); if(!aCfg) return 1; kiss_fft_free(aCfg); return 0; }
