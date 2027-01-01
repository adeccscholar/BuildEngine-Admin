#include <qwen.h>
#include <iostream>
int main() {
   qt_init_params aInit {};
   qt_tts_params aTts {};
   qt_init_default_params(&aInit);
   qt_tts_default_params(&aTts);
   qt_audio aAudio {};
   qt_audio_free(&aAudio);
   qt_voice_ref aRef {};
   qt_voice_ref_free(&aRef);
   qt_free(nullptr);
   std::cout << qt_version() << '\n';
   return aInit.abi_version == QT_ABI_VERSION && aTts.abi_version == QT_ABI_VERSION ? 0 : 1;
   }
