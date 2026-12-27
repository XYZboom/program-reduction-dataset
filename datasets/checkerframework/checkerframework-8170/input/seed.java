// A qualifier written on the type argument of an *enclosing* type is dropped.  In
// `Gen<@Nullable String>.Inner`, the type variable `T` is instantiated with `@NonNull String`
// instead of `@Nullable String`.

import org.checkerframework.checker.nullness.qual.NonNull;
import org.checkerframework.checker.nullness.qual.Nullable;

public class EnclosingTypeArgAnno {

  void useEnclosingTypeArg(Gen<@Nullable String>.Inner i, @Nullable String nble) {
    // T is @Nullable String, so passing a @Nullable String is legal.
    // The Checker Framework reports a false positive (argument) here.
    i.use(nble);

    @Nullable String s = i.get();

    // T is @Nullable String, so this assignment is illegal.
    // The Checker Framework misses this error.
    // :: error: [assignment]
    @NonNull String t = i.get();
  }

  // For contrast, the same qualifier on the type argument of a non-enclosing type is honored, and
  // both of the diagnostics below are as expected.
  void useOwnTypeArg(Box<@Nullable String> b, @Nullable String nble) {
    b.use(nble);

    @Nullable String s = b.get();

    // :: error: [assignment]
    @NonNull String t = b.get();
  }
}

class Gen<T extends @Nullable Object> {
  class Inner {
    void use(T arg) {}

    T get() {
      throw new AssertionError();
    }
  }
}

class Box<T extends @Nullable Object> {
  void use(T arg) {}

  T get() {
    throw new AssertionError();
  }
}
