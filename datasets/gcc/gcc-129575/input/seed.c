typedef int Fn(void);
int f(Fn * restrict p) { return 0; }
