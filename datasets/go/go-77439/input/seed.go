package p

func g[P any](P) {}

func _[F func(int)]() {
	var _ func(int) = g
	var _ F = g // this should probably work
}
