#![feature(min_specialization)]

trait Specialized {
    fn specialized(self, _: Self);
}
impl<T> Specialized for T {
    default fn specialized(self, _: Self) {
        unreachable!();
    }
}
impl<T: Copy, F: FnOnce(T)> Specialized for Q<T, F> {
    fn specialized(self, other: Self) {
        self.1(other.0);
    }
}

struct Q<T: Copy, F: FnOnce(T)>(T, F);

type Payload = Vec<Vec<i32>>;

trait Trait {
    fn method(self);
}
impl<T, F: FnOnce() -> [T; 2]> Trait for F {
    fn method(self) {
        let [x, y] = self();
        x.specialized(y);
    }
}

fn main() {
    let payload = vec![vec![1]];
    let closure = || {
        // item type is Q<&'local T, fn(&'static T)>, which is ill-formed
        // LocalKind::ReturnPointer
        return [
            Q(
                Box::leak(Box::new(Payload::new())) as &'static Payload,
                (|s: &Payload| {
                    std::thread::spawn(move || {
                        println!("{s:?}");
                    });
                }) as fn(&'static Payload),
            ),
            Q(&payload, (|_: &Payload| {}) as fn(&Payload)),
        ];
    };
    closure.method();
    drop(payload);
    std::thread::sleep(std::time::Duration::from_secs(1));
}
