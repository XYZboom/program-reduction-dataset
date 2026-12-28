package main

import "fmt"

func testSwitch() {
	x := 1
	var f func() int
	save := func(fn func() int) bool {
		f = fn
		return false
	}
	switch {
	default:
		x = 7
	case save(func() int { return x }):
	}
	fmt.Printf("switch: x=%d f()=%d (want 7, 7)\n", x, f())
}

func testSelectRecv() {
	ch1 := make(chan int, 1)
	ch1 <- 42
	ch2 := make(chan int)
	x := 1
	ok := false
	var fx func() int
	var fok func() bool
	send := func(fnx func() int, fnok func() bool) int {
		fx = fnx
		fok = fnok
		return 0
	}
	select {
	case x, ok = <-ch1:
	case ch2 <- send(func() int { return x }, func() bool { return ok }):
	}
	fmt.Printf("select recv: x=%d fx()=%d ok=%v fok()=%v (want 42, 42, true, true)\n", x, fx(), ok, fok())
}

func testSelectDefault() {
	ch := make(chan int)
	y := 1
	var fy func() int
	send := func(fn func() int) int {
		fy = fn
		return 0
	}
	select {
	default:
		y = 9
	case ch <- send(func() int { return y }):
	}
	fmt.Printf("select default: y=%d fy()=%d (want 9, 9)\n", y, fy())
}

func main() {
	testSwitch()
	testSelectRecv()
	testSelectDefault()
}
