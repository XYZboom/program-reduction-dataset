package p

func foo[A [1]int]() {
	var s string
	_ = (*A)(s)
}
