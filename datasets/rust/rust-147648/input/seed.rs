#![warn(unused)]

use miette::{Diagnostic, NamedSource, SourceSpan};

#[derive(Debug, thiserror::Error, Diagnostic)]
enum MyError {
    #[error("malformed input")]
    Example {
        #[source_code]
        source_code: NamedSource<String>, // WARNING: value assigned to `source_code` is never read
        #[label]
        span: SourceSpan, // WARNING: value assigned to `span` is never read
    },
}

fn main() {
    let _error = MyError::Example {
        source_code: NamedSource::new("example", "fn main() {}".to_owned()),
        span: SourceSpan::from((0, 5)),
    };
}
