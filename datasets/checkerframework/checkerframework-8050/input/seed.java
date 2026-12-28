package beamcrash;

/**
 * An anonymous class created via a qualified class instance creation expression ({@code fn.new
 * Inner() {...}}), returned from a method in an inner class other than the one enclosing {@code
 * fn}, crashed {@code AnnotatedTypeMirror.AnnotatedDeclaredType#getErased()} with a {@code
 * NullPointerException} on {@code thisEnclosing}. Reduced from Apache Beam's {@code
 * DoFnTester.TestStartBundleContext#startBundleContext}, which returns {@code fn.new
 * StartBundleContext() {...}}.
 *
 * <p>{@code getErased()} walks the enclosing-type chains of the erased type and of {@code this}
 * in lockstep, assuming both chains have the same length. For a qualified-new anonymous class
 * returned from a different inner class than the one that owns the qualifying expression, the
 * chains have different depths, so {@code thisEnclosing} becomes null before {@code
 * erasedEnclosing} does.
 */
public class QualifiedNewEnclosingCrash {

  abstract static class Outer {
    abstract class Inner {}
  }

  private Outer fn = makeOuter();

  static native Outer makeOuter();

  class Getter {
    Outer.Inner get() {
      return fn.new Inner() {};
    }
  }
}

