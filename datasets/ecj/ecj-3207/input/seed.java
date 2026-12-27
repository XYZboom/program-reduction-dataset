package eclipse;

import java.util.List;

public final class EnclosedInstance {

	private static Runnable c = () -> {
//		new Indicator("s");
		List.of("a", "a").forEach(Indicator::new);
	};
	
	private class Indicator  {
		
		Indicator(String s) {}
	}
}
