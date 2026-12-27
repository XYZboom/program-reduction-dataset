public sealed class X extends Y<String> permits Y {
	int yield () {
		return this.yield();
	}
}

sealed class Y<T> extends X permits X, Z {
	
}

final class Z extends Y<String> {}
