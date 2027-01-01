#include <utf8proc.h>
#include <stdio.h>
#include <string.h>

int main(void) {
   utf8proc_uint8_t* pText = utf8proc_NFC((utf8proc_uint8_t const*) "Cafe\xCC\x81");
   int const bAllocated = pText != NULL;
   printf("SMOKE|CHECK|allocation|%s|UTF-8 normalization allocation\n",
      bAllocated ? "PASS" : "FAIL");
   int const bNormalized = bAllocated && strcmp((char const*)pText,"Caf\xC3\xA9") == 0;
   printf("SMOKE|CHECK|normalization|%s|NFC canonical composition\n",
      bNormalized ? "PASS" : "FAIL");
   utf8proc_free(pText);
   int const bPassed = bAllocated && bNormalized;
   printf("SMOKE|RESULT|%s|utf8proc shared library consumer\n",
      bPassed ? "PASS" : "FAIL");
   return bPassed ? 0 : 1;
}
