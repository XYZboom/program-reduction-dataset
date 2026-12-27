template < class > struct S
{
  template < class > struct A
  {
    struct B {};
  };

  template < class X > 
  template < class Y > 
  friend void A < X >::B::operator= (Y);
};

S < int > s;
