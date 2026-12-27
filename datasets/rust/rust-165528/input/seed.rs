use std::cmp::Ordering::{self, *};
use std::hint::black_box;

// An interval [lo, hi] (A, C) or [lo, hi) (B, D). C and D are never built,
// but four variants are needed for the bug to appear.
#[allow(dead_code)]
enum Iv {
    A(u8, u8),
    B(u8, u8),
    C(u8, u8),
    D(u8, u8),
}

impl Iv {
    fn lower(&self) -> u8 {
        match self {
            Iv::A(l, _) | Iv::B(l, _) | Iv::C(l, _) | Iv::D(l, _) => *l,
        }
    }

    fn upper(&self) -> (u8, bool) {
        match self {
            Iv::A(_, h) => (*h, true),
            Iv::B(_, h) => (*h, false),
            Iv::C(_, h) => (*h, true),
            Iv::D(_, h) => (*h, false),
        }
    }

    fn cmp(&self, other: &Iv) -> Ordering {
        let (su, si) = self.upper();
        let (ou, oi) = other.upper();
        match (self.lower().cmp(&ou), su.cmp(&other.lower())) {
            (Less, Equal) => if si { Equal } else { Less },
            (Less, _) => Less,
            (Equal, _) => if oi { Equal } else { Greater },
            (Greater, _) => Greater,
        }
    }
}

#[inline(never)]
fn search(items: &[Iv], key: &Iv) -> bool {
    for item in items {
        match key.cmp(item) {
            Greater => {}
            Equal => return true,
            Less => return false,
        }
    }
    false
}

fn main() {
    // key = [1, 2), item = [2, 2]. lower 1 < 2, and key's exclusive upper bound
    // 2 == item's lower 2, so key.cmp(item) is Less and search returns false.
    let items = [Iv::A(2, 2)];
    let key = Iv::B(1, 2);
    println!("{}", search(black_box(&items), black_box(&key)));
}
