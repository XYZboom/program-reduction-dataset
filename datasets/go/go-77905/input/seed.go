package main

type Getter[T any] interface {
	Get() T
}

func Evaluate[T any](getter Getter[T]) T {
	return getter.Get()
}

var someInt = Evaluate(&SomeInt{}) // ERROR: cannot infer T

type SomeInt struct{}

func (i *SomeInt) Get() int {
	return 10
}

func main() {
	_ = someInt
}
