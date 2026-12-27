public class X {
        public static void main(String[] args) throws Exception {
                AutoCloseable c = () -> {};
                int i = args.length;
                try (c) {
                } finally {
                        System.out.println(switch (i) {
                                case 1 -> {
                                        try (c) {
                                        }
                                        yield "one";
                                }
                                default -> "other";
                        });
                }
        }
}
