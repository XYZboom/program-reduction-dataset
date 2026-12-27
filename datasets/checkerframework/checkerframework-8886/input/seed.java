import java.lang.invoke.MethodHandle;

class InvokeExactPrimitive {
  void m(MethodHandle h, long size) throws Throwable {
    h.invokeExact(size);
  }
}
