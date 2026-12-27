void tick(void);   /* may call exit() */
void a(void); void b(void); void c(void); void d(void);
void f(int k) {
  for (;;) {
    tick();
    switch (k) {
    case 0: a(); break;
    case 1: b(); break;
    case 2: c(); break;
    case 3: d(); break;
    }
  }
}
