use std::mem::MaybeUninit;

#[inline(always)]
fn check<'a>(a: &[u8], b: &'a [MaybeUninit<u8>]) -> &'a [u8] {
    if a.as_ptr() != b.as_ptr().cast::<u8>() || a.len() != b.len() {
        std::process::abort()
    }
    // SAFETY: these point to the same memory, and that memory must be
    // initialized and immutable based on the safety invariant of `a`.
    unsafe { std::mem::transmute(b) }
}

static INIT: [u8; 1024] = [0; _];

pub fn main() {
    let fixed_uninit: &'static [MaybeUninit<u8>; INIT.len()] = const {
        let mut buf = [MaybeUninit::uninit(); _];
        let mut i = 0;
        while i < buf.len() {
            buf[i].write(0);
            i += 2;
        }
        &{ buf }
    };
    // same address, but assertion fails
    assert_eq!(INIT.as_ptr().addr(), fixed_uninit.as_ptr().addr());

    match check(&INIT, fixed_uninit)[1] {
        0 => {},
        1.. => {},
    }
}

