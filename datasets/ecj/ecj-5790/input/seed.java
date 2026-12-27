public class Repro {
    static void take(Object a, Object b) {}
    public static void main(String[] args) {
        Object o = 1;
        take("x", switch (o) {
            case Integer _, Long _ -> null;
            default -> null;
        });
        System.out.println("OK");
    }
}
