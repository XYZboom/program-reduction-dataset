int tab[4] = { 1, 2, 3, 4 };

int f (int s, int n)
{
  int r = 0;
  while (1)
    {
      int b[10];
      for (int i = 0; i < n; i++)
        b[i] = 0;
      if (n < 6)
        break;
      r += 1 << s;
      n -= 6;
    }
  return r;
}

void g (void)
{
  int x = f (-1, 2); /* returns 0: 2 < 6, so the shift is never executed */
  __builtin_printf ("%d\n", tab[x]);
}

void (*volatile gp) (void) = g;

int main (void)
{
  gp ();
  return 0;
}
