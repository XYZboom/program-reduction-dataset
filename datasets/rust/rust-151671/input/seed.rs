trait Specializable {}
trait C {
    type Y;
}
impl<'a, A: ?Sized + 'a> Specializable for A
where
    ( C<Y = (A, A)> + 'a): Specializable, 
{}
fn main(){}
