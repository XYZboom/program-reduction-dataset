// compiler-flags: --emit mir
fn main() {
    let _dummy = [(); usize::MAX];
}
