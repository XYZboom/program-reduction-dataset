#![feature(nll)]

use std::ops::{ShrAssign, BitOr, Shl, SubAssign};
use std::mem::swap;

trait HasTrailingZeros {
    #[inline(always)]
    fn trailing_zeros(self) -> u32;
}
impl HasTrailingZeros for u32 {
    #[inline(always)]
    fn trailing_zeros(self) -> u32 { self.trailing_zeros() }
}

fn gcd<T>(mut u: T, mut v: T) -> T
where T: PartialEq +
         Copy +
         From<u8> +
         PartialOrd +
         BitOr<Output=T> +
         Shl<u32, Output=T> +
         ShrAssign<u32> +
         SubAssign +
         HasTrailingZeros {
    if u == 0.into() { return v; }
    if v == 0.into() { return u; }
    let shift = (u | v).trailing_zeros();
    u >>= u.trailing_zeros();
    loop {
        v >>= v.trailing_zeros();
        if u > v {
            swap(&mut u, &mut v);
        }
        v -= u;
        if v == 0.into() { break; }
    }
    u << shift
}

fn main() {
    println!("{}", gcd(20u32, 10u32));
}
