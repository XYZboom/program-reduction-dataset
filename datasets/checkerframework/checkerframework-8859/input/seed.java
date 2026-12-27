import java.util.List;
import org.checkerframework.checker.nullness.qual.NonNull;
import org.checkerframework.checker.nullness.qual.Nullable;

public class IgnoredEqualTypeVariable {
  static class Box<T extends @Nullable Object> {}

  static <B extends @Nullable Object> List<List<B>> listOfList(Box<@NonNull B> b, B other) {
    throw new RuntimeException();
  }

  static <S extends @Nullable Object> void between(List<? extends S> a, List<? super S> b) {}

  static void string(
      Box<@NonNull String> nonNullString, @NonNull String s, List<List<@Nullable String>> l) {
    between(listOfList(nonNullString, s), l); // OK:  B = @Nullable String
  }

  static <U extends @Nullable Object> void typeVar(
      Box<@NonNull U> nonNullU, @NonNull U nn, List<List<@Nullable U>> l) {
    between(listOfList(nonNullU, nn), l); // false positive:  B = @Nullable U is valid
  }

  static <U extends @Nullable Object> void typeVarExplicit(
      Box<@NonNull U> nonNullU, @NonNull U nn, List<List<@Nullable U>> l) {
    IgnoredEqualTypeVariable.<List<@Nullable U>>between(
        IgnoredEqualTypeVariable.<@Nullable U>listOfList(nonNullU, nn), l);
  }
}
