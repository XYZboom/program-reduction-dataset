enum E { e };

struct A
{
  template < E > void foo () {};
};

template < class T > void bar (T *tp)
{
  tp->A::foo < e > ();
} 

void baz (A *ap)
{
  bar < A > (ap);
}
