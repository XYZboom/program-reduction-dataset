use columnar::{
    Borrow, Columnar, FromBytes, Index,
    bytes::{EncodeDecode, Indexed},
};
use criterion::Criterion;

pub fn bench_mk48() {
    let buffer = Vec::default();
    let decoded =
        <<<Updates as Columnar>::Container as Borrow>::Borrowed<'_> as FromBytes>::from_bytes(
            &mut Indexed::decode(&buffer),
        );
    std::hint::black_box(<Updates as Columnar>::into_owned(decoded.get(0)));
}

fn main() {
    bench_mk48();
    let _ = Criterion::default().configure_from_args();
}

#[repr(u8)]
#[derive(Copy, Clone, Debug, PartialEq, Eq, columnar::Columnar)]
pub enum EntityType {
    ArleighBurke,
}

#[derive(Clone, Debug, PartialEq, columnar::Columnar)]
pub struct Contact {
    pub entity_type: Option<EntityType>,
    pub player_id: Option<u16>,
    pub reloads: Vec<bool>,
    pub turret_angles: Vec<u16>,
}

#[derive(Clone, PartialEq, columnar::Columnar)]
pub struct Updates {
    pub updates: Vec<Contact>,
}
