public class X {
	static boolean g() {
		System.out.println("g");
		return true;
	}

	static String m(boolean c) {
		return (c ? false : false & g()) ? "x" : "y";
	}

	public static void main(String[] args) {
		System.out.println(m(true));
	}
}
