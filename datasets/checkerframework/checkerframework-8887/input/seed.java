import java.util.List;
import java.util.function.Function;

class LambdaInGenericCall {
  static <F, T> List<T> transform(List<F> from, Function<F, T> f) {
    throw new Error();
  }

  static <C> void g(List<String> list) {}

  void m(List<Function<String, String>> rules) {
    g(transform(rules, rule -> rule.apply("")));
  }
}
