fn fwd_ancestors(path: &Path) -> Vec<&Path> {
    let mut ancestors = vec![];
    let mut components = path.components();
    loop {
        ancestors.push(components.as_path());
        match components.next_back() {
            Some(Component::RootDir) => {
                break;
            }
            None => {
                break;
            }
            _ => {}
        }
    }
    ancestors
}

fn rev_ancestors(path: &Path) -> Vec<&Path> {
    let mut ancestors = vec![];
    let mut components = path.components();
    let trimmed_path = path.components().as_path();
    loop {
        let current_suffix = components.as_path();
        match components.next() {
            Some(Component::RootDir) => {
                // do nothing
            }
            _ => {
                let prefix = strip_delimited_suffix(trimmed_path, current_suffix);
                ancestors.push(prefix);
            }
        }
        if component.is_none() {
            break;
        }
    }
    ancestors
}

// Will panic if `suffix` is not actually a suffix of `path`.
//
// Will also panic if boundary in `path` between itself and `suffix` doesn't respect the conditions
// in OsStr::slice_encoded_bytes. Any `Component` boundary should be sufficient to satisfy that
// condition (TODO: verify that claim).
fn strip_delimited_suffix<'a>(path: &'a Path, suffix: &'a Path) -> &'a Path {
    let path_bytes = path.as_os_str().as_encoded_bytes();
    let suffix_bytes = suffix.as_os_str().as_encoded_bytes();
    let stripped = path_bytes
        .strip_suffix(suffix_bytes)
        .expect("suffix is suffix of path");
    Path::new(path.as_os_str().slice_encoded_bytes(..stripped.len()))
}
