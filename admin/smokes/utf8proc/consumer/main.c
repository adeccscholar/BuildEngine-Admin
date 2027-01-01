#include <utf8proc.h>
#include <string.h>
int main(void) {
   utf8proc_uint8_t* pText = utf8proc_NFC((utf8proc_uint8_t const*) "Cafe\xCC\x81");
   if(!pText) return 1;
   int const iResult = strcmp((char const*)pText,"Caf\xC3\xA9");
   utf8proc_free(pText);
   return iResult != 0;
}
