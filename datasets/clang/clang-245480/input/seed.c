int printf(const char *, ...);
__attribute__((noinline)) unsigned long long k0(unsigned long long p) {
  unsigned s0 = (unsigned)p, s2 = 0;
  unsigned char A1[64];
  for (unsigned i = 0; i < 64; i++) A1[i] = (unsigned char)i;
  for (unsigned i = 0; i < 31u; i++) {
    static void *const T0[] = {&&L0, &&L1, &&L2};
    goto *T0[(s0 - i) % 3u];
  L0: s0 += 1u;
  L1:
  L2: s2 = A1[2];
  }
  return (unsigned long long)s0 * s2;
}
int main(void) { printf("%llx\n", k0(0x7fffffffffffffffull)); return 0; }
