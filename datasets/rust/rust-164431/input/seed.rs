static mut E: *mut u8 = 0 as *mut u8;

#[inline(never)]
unsafe fn g() -> usize {
    unsafe {
        let p = E;
        std::ptr::write(p.cast::<*mut u8>(), std::ptr::null_mut());
        E as usize
    }
}

fn main() {
    unsafe {
        E = (&raw mut E).cast::<u8>();
        assert_eq!(g(), 0);
    }
}

