public class X {
        static String m(int i, String p) {
                return p + switch (i) {
                        default -> {
                                try {
                                        String t = "r";
                                        t += 1;
                                } finally {
                                }
                                yield 1;
                        }
                };
        }

        public static void main(String[] args) {
                System.out.println(m(0, "p"));
        }
}
