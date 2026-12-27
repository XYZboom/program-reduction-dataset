interface GenDefault<U>  { default U getItems() { return null; } }
interface GenAbstract<U> { U getItems(); }
interface Plain          { default Object getItems() { return null; } }

class Super       { private Super getItems() { return null; } }
class GenSuper<T> { private GenSuper<T> getItems() { return null; } }

abstract class OkParam   extends Super    implements GenDefault<Object> {} // compiles
abstract class BadRawDef extends Super    implements GenDefault {}         // FAILS
abstract class BadRawAbs extends Super    implements GenAbstract {}        // FAILS
abstract class BadRawSup extends GenSuper implements Plain {}              // FAILS
