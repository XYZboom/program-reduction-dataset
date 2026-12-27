#![feature(asm_goto_with_outputs)]
#![feature(asm_unwind)]

use core::arch::asm;
use core::future::Future;
use core::task::{Context, Poll};
use std::hint::black_box;

#[inline(never)]
fn mix(mut x: u64) -> u64 {
    x = x.wrapping_mul(0xff51afd7ed558ccd);
    x
}

fn block_on<F: Future>(fut: F) -> F::Output {
    let mut fut = core::pin::pin!(fut);
    let waker = core::task::Waker::noop();
    let mut cx = Context::from_waker(waker);
    match fut.as_mut().poll(&mut cx) {
        Poll::Ready(value) => value,
        Poll::Pending => panic!("pending"),
    }
}

async fn f0(n: u64) -> u64 {
    let mut v0: i16 = black_box(8i16);
    let v1: u32 = black_box(8u32);
    let mut v2: i32 = black_box(1i32);
    let mut v3: i8 = black_box(7i8);
    let mut v4: u32 = black_box(4u32);
    let mut h: u64 = mix(black_box(n) ^ 0x141846ef1a80e00d);
    unsafe {
        asm!(
            "/* {1} {2:e} */",
            "test {0:e}, {0:e}",
            "jnz {3}",
            "jz {4}",
            inout(reg) v4,
            inout(reg_byte) v3,
            inout(reg) v2,
            label {},
            label {},
        );
    }
    let ex = black_box(2u32);
    h = mix(h ^ (ex as u64));
    let before = black_box(5u32);
    unsafe {
        asm!("/* {0:x} */", inout(reg) v0, options(may_unwind));
    }
    h = mix(h ^ before as u64);
    h = mix(h ^ ((v0 as i64) as u64));
    h = mix(h ^ (v1 as u64));
    h = mix(h ^ ((v2 as i64) as u64));
    h = mix(h ^ ((v3 as i64) as u64));
    h = mix(h ^ (v4 as u64));
    h
}

fn main() {
    let value = block_on(f0(black_box(3)));
    println!("{:016x}", mix(value));
}
