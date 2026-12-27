import java.io.ByteArrayInputStream;
import java.io.ByteArrayOutputStream;
import java.io.ObjectInputStream;
import java.io.ObjectOutputStream;
import java.io.Serializable;

public class CollisionRoundTrip {
    @FunctionalInterface
    public interface F extends Serializable {
        int get();
    }

    public static int Aa() {
        return 1;
    }

    public static int BB() {
        return 2;
    }

    public static F roundTrip(F value) throws Exception {
        ByteArrayOutputStream bytes = new ByteArrayOutputStream();
        try (ObjectOutputStream out = new ObjectOutputStream(bytes)) {
            out.writeObject(value);
        }
        try (ObjectInputStream in = new ObjectInputStream(
                new ByteArrayInputStream(bytes.toByteArray()))) {
            return (F) in.readObject();
        }
    }

    public static void main(String[] args) throws Exception {
        F a = CollisionRoundTrip::Aa;
        F b = CollisionRoundTrip::BB;
        int beforeA = a.get();
        int beforeB = b.get();
        int afterA = roundTrip(a).get();
        int afterB = roundTrip(b).get();

        System.out.println("hash(Aa)=" + "Aa".hashCode());
        System.out.println("hash(BB)=" + "BB".hashCode());
        System.out.println("Aa: " + beforeA + " -> " + afterA);
        System.out.println("BB: " + beforeB + " -> " + afterB);
        if (afterA != beforeA || afterB != beforeB) {
            throw new AssertionError("Method reference changed during serialization");
        }
    }
}
