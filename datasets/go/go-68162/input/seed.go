package p

type Element[E Element[E]] interface {
	Less(E) bool
}
