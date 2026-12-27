public class X {
        static boolean f() {
                return true;
        }

        public static void main(String[] args) {
                int v = (f() && false) | true ? 1 : 2;
                System.out.println(v);
        }
}
