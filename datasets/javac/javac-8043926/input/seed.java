interface Iface<T1> {}

class Impl implements Iface<Impl> {}

class Acceptor<T2 extends Iface<T2>> {
    public Acceptor(T2 obj) {}
}

public class Test {
    public static void main(String[] args) {
        Acceptor<?> acceptor = new Acceptor<>(new Impl());
    }
}
