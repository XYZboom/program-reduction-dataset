import java.util.function.Function;
import org.checkerframework.checker.nullness.qual.Nullable;

class Foo {
  interface Bar<T extends @Nullable Object> {
    <U extends @Nullable Object> Bar<U> map(Function<? super T, ? extends U> fn);
  }

  Bar<Bar<Object>> test(Bar<Object> bar) {
    return bar.map(
            x ->
                bar.map(
                    y -> {
                      Object o = new Object();
                      return o;
                    }))
        .map(b -> b);
  }
}
