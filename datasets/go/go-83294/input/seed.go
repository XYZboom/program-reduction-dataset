package main

import "slices"

type X struct {
	s []int
}

func (x *X) update() {
	for range slices.All([]int{1}) {
		// The following will escape to the heap
		x.s = make([]int, 5)
		return
	}
}

func main() {
	x := &X{}
	x.update()
}
