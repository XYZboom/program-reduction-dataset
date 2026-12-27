public class UnaryMinus {
    public static void main(String... args) {
        Character var = (char) - (false ? (char) args.length : (char) 2);
    }
}
