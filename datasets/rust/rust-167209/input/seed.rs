use std::arch::asm;

static COND: u64 = 0;

#[inline(never)]
#[cold]
fn cold_path() -> u64 {
    if unsafe { core::ptr::read_volatile(&COND) } != 0 {
        panic!("cold_path panic path");
    }
    7
}

#[inline(never)]
#[no_mangle]
pub fn probe_fault() {
    unsafe {
        asm!(
            "sub rsp, 16",
            "pxor xmm0, xmm0",
            "movaps [rsp], xmm0",
            "add rsp, 16",
            lateout("xmm0") _,
        );
    }
    if unsafe { core::ptr::read_volatile(&COND) } != 0 {
        core::hint::black_box(cold_path());
    }
}

fn main() {
    probe_fault();
    println!("no_fault");
}
