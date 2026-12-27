fn f<F>(_f: F) where F: for<'a> Fn(&'a ()) -> (dyn Send + 'a) {}
