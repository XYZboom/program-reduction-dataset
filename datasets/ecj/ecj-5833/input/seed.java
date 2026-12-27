public class X {
        static void store(boolean b, int[] v) {
                v[0] = (true ^ (b & false)) ? 1 : 0;
        }

        static int load(boolean b, int[] v) {
                return v[(true ^ (b & false)) ? 1 : 0];
        }

        public static void main(String[] args) {
                int[] v = {0, 2};
                store(false, v);
                System.out.println(v[0] + " " + load(false, v));
        }
}
