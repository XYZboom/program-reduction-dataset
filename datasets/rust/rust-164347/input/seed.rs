struct E(Box<E>, &'static ());
struct D(E, #[cfg(bad)] Typo);
trait T: Sync {}
impl T for D {}

