struct A
{
  static void f (int) {} 
  static void f () {};
};

A a; 
void (*p) (int) = a.f;
