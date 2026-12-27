#include <stdio.h>

__attribute__((noinline)) unsigned words_before(const unsigned *sizes, int n) {
  unsigned long long before, words = 0;
  unsigned size;
  int i = 0;
  do {
    before = words;
    size = sizes[i];
    words = (size + 3ull) / 4;
  } while (++i < n);
  if (size < 1000)
    return before;
  return 0;
}

int main(void) {
  unsigned sizes[] = {4294967295u, 8};
  printf("%u\n", words_before(sizes, 2)); /* 1073741824 */
}
