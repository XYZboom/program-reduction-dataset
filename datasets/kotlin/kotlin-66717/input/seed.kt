abstract class WithVal {
    abstract val x: Int
    open val y: Int = 42
    final val z: Int = 42
}
abstract class WithVar {
    abstract var x: Int
    open var y: Int = 42
    final var z: Int = 42
}
abstract class WithProtectedVar {
    abstract protected var x: Int
    open protected var y: Int = 42
    final protected var z: Int = 42
}
abstract class WithInternalVar {
    abstract internal var x: Int
    open internal var y: Int = 42
    final internal var z: Int = 42
}
abstract class WithVarInternalSet {
    abstract var x: Int
        internal set
    open var y: Int = 42
        internal set
    final var z: Int = 42
        internal set
}
abstract class WithVarProtectedSet {
    abstract var x: Int
        protected set
    open var y: Int = 42
        protected set
    final var z: Int = 42
        protected set
}
abstract class WithVarPrivateSet {
    abstract var x: Int
        private set
    open var y: Int = 42
        private set
    final var z: Int = 42
        private set
}

interface IVal {
    val x: Int
    val y: Int
    val z: Int
}
interface IVar {
    var x: Int
    var y: Int
    var z: Int
}

interface IValDefault {
    val x: Int get() = 42
}
interface IVarDefault {
    var x: Int
        get() = 42
        set(value) {}
}


class A1 : WithVal(), IVal
class B1 : WithVar(), IVal
class C1 : WithProtectedVar(), IVal
class D1 : WithInternalVar(), IVal
class E1 : WithVarInternalSet(), IVal
class F1 : WithVarProtectedSet(), IVal
class G1 : WithVarPrivateSet(), IVal

class A2 : WithVal(), IVar
class B2 : WithVar(), IVar
class C2 : WithProtectedVar(), IVar
class D2 : WithInternalVar(), IVar
class E2 : WithVarInternalSet(), IVar
class F2 : WithVarProtectedSet(), IVar
class G2 : WithVarPrivateSet(), IVar

class A3 : IVal, WithVal()
class B3 : IVal, WithVar()
class C3 : IVal, WithProtectedVar()
class D3 : IVal, WithInternalVar()
class E3 : IVal, WithVarInternalSet()
class F3 : IVal, WithVarProtectedSet()
class G3 : IVal, WithVarPrivateSet()

class A4 : IVar, WithVal()
class B4 : IVar, WithVar()
class C4 : IVar, WithProtectedVar()
class D4 : IVar, WithInternalVar()
class E4 : IVar, WithVarInternalSet()
class F4 : IVar, WithVarProtectedSet()
class G4 : IVar, WithVarPrivateSet()

class A5 : WithVal(), IValDefault
class B5 : WithVar(), IValDefault
class C5 : WithProtectedVar(), IValDefault
class D5 : WithInternalVar(), IValDefault
class E5 : WithVarInternalSet(), IValDefault
class F5 : WithVarProtectedSet(), IValDefault
class G5 : WithVarPrivateSet(), IValDefault

class A6 : WithVal(), IVarDefault
class B6 : WithVar(), IVarDefault
class C6 : WithProtectedVar(), IVarDefault
class D6 : WithInternalVar(), IVarDefault
class E6 : WithVarInternalSet(), IVarDefault
class F6 : WithVarProtectedSet(), IVarDefault
class G6 : WithVarPrivateSet(), IVarDefault

class A7 : IValDefault, WithVal()
class B7 : IValDefault, WithVar()
class C7 : IValDefault, WithProtectedVar()
class D7 : IValDefault, WithInternalVar()
class E7 : IValDefault, WithVarInternalSet()
class F7 : IValDefault, WithVarProtectedSet()
class G7 : IValDefault, WithVarPrivateSet()

class A8 : IVarDefault, WithVal()
class B8 : IVarDefault, WithVar()
class C8 : IVarDefault, WithProtectedVar()
class D8 : IVarDefault, WithInternalVar()
class E8 : IVarDefault, WithVarInternalSet()
class F8 : IVarDefault, WithVarProtectedSet()
class G8 : IVarDefault, WithVarPrivateSet()
