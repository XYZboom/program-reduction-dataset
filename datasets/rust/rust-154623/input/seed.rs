pub trait Apply {
    type Output<A>: Apply;
}

pub trait Trait {}

impl<A: Apply> Trait for A where <A as Apply>::Output<A>: Trait {}
