package p

type I[T any] interface {
	M() interface{ I[*T] }
}
