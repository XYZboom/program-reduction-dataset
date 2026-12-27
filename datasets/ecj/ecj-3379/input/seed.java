public class X {
	public static void main(String[] args) {
		Integer i = 42;
		switch (i) {
			case null -> System.out.println("Null");
			default -> System.out.println("Default");
		}
	}
} 
