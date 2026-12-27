import java.util.List;

class ArrayInitializerToArray {
  interface I {}

  I[][] m(List<I> list) {
    return new I[][] {list.toArray(new I[0])};
  }
}
