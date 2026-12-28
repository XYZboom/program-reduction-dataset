use std::path::{Path, PathBuf};
static NAMES: &[&str] = &[
    "README",
    ".README",
    "..README",
    "...README",
    "....README",
    "",
    ".",
    "..",
    "...",
    "....",
    "README.md",
    ".README.md",
    "..README.md",
    "...README.md",
    "....README.md",
    "README.txt",
    ".README.txt",
    "..README.txt",
    "...README.txt",
    "....README.txt",
];

fn setext(path: &Path, ext: &str) -> (PathBuf, bool) {
    let mut path = path.to_path_buf();
    let ret = path.set_extension(ext);
    (path, ret)
}

fn main() {
    println!(
        r#"|`path`|`.file_name()`|`.extension()`|`.set_extension("")`|`.set_extension("txt")`|`.set_extension("md")`|`.with_extension("")`|`.with_extension("txt")`|`.with_extension("md")`|"#
    );
    println!(r#"|-|-|-|-|-|-|-|-|-|"#);
    for name in NAMES {
        let path = Path::new(name);
        let fname = path.file_name();
        let ext = path.extension();
        println!(
            r#"|`{path:?}`|`{fname:?}`|`{ext:?}`|`{:?}`|`{:?}`|`{:?}`|`{:?}`|`{:?}`|`{:?}`|"#,
            setext(path, ""),
            setext(path, "txt"),
            setext(path, "md"),
            path.with_extension(""),
            path.with_extension("txt"),
            path.with_extension("md"),
        );
    }
}
