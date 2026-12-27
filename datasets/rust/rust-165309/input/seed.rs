#![forbid(unsafe_code)]
pub trait Tr { type A; }
impl<'b> Tr for &'b u8 { type A = u8; }

static EMPTY: Vec<u8> = Vec::new();

#[inline(never)]
fn confuse<'a>(_: &'a u8) -> &'static Vec<u8> where &'a u8: Tr {
    let x: Result<&'static Vec<u8>, &'static [usize; 3]> = const {
        if std::mem::needs_drop::<<&'a u8 as Tr>::A>() { Ok(&EMPTY) } else { Err(&[8, 8, 8]) }
    };
    match x { Ok(v) => v, Err(_) => &EMPTY }
}
fn main() {
    let v: &'static Vec<u8> = confuse(&1);
    println!("len = {}, capacity = {}", v.len(), v.capacity());
    println!("{:?}", v);
}
