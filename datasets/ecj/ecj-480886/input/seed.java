import java.util.function.Function;

public abstract class List2<T> {

  public static void main(String... args) {
    List2.unit(1);
  }

  public static final List2 NIL = new Nil();

  private final int length;
  public final T head;
  public final List2<T> tail;

  protected List2() {
    this.head = null;
    this.tail = null;
    this.length = 0;
  }
  
  private List2(T head, List2<T> tail) {
    this.head = head;
    this.tail = tail;
    this.length = tail.length + 1;
  }

  private static class Nil extends List2 {
    private Nil() {
    }
  }

  private static class Cons<T> extends List2<T> {
    private Cons(T head, List2<T> tail) {
      super(head, tail);
    }
  }

  public static <T> List2<T> unit(T... a) {
    List2<T> n = NIL;
    for (int i = a.length - 1; i >= 0; i--) {
      n = new Cons<>(a[i], n);
    }
    return n;
  }

  public static <T> List2<T> apply(T... a) {
    return unit(a);
  }

  public static <T> List2<T> reverse(List2<T> list) {
    return reverseIterative(list);
  }

  public List2<T> reverse() {
    return reverseIterative(this);
  }

  public static <T> List2<T> cons(T t, List2<T> list) {
    return new Cons<>(t, list);
  }

  public List2<T> cons(T t) {
    return cons(t, this);
  }

  public static <T, U> U reduce(List2<T> list, Function<U, Function<T, U>> f, U seed) {
    U acc = seed;
    List2<T> workList = list;
    while (workList.head != null) {
      acc = f.apply(acc).apply(workList.head);
      workList = workList.tail;
    }
    return acc;
  }

  public <U> U reduce(Function<U, Function<T, U>> f, U seed) {
    return reduce(this, f, seed);
  }

  public List2<T> concat(List2<T> list) {
    return concat(this, list);
  }

  public static <T> List2<T> concat(List2<T> first, List2<T> second) {
    return reverse(first).reduce(t -> t::cons, second);
  }

  public static <T> List2<T> reverseIterative(List2<T> list) {
    List2<T> result = NIL;
    List2<T> workList = list;
    while (workList.head != null) {
      result = new Cons<>(workList.head, result);
      workList = workList.tail;
    }
    return result;
  }
}