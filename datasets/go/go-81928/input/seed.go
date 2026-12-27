package main

import "fmt"

var sink int64

//go:noinline
func g(x int64) { sink += x }

//go:noinline
func f(p []int64, c int) int64 {
	a0, a1, a2, a3, a4, a5, a6 := p[62], p[21], p[45], p[17], p[12], p[44], p[10]
	a7, a8, a9, a10, a11, a12, a13 := p[5], p[48], p[42], p[33], p[7], p[30], p[6]
	a14, a15, a16, a17, a18, a19, a20 := p[49], p[31], p[9], p[50], p[23], p[60], p[24]
	a21, a22, a23, a24, a25 := p[0], p[26], p[28], p[20], p[4]
	var x0, x1, x2 int64
	var y int32
	if c&1 != 0 {
		g(a9)
	} else if c&2 != 0 {
		t := p[44+c&7]
		x1 = p[c&7]
		x2 = t
		y = int32(t)
	} else {
		x0 = a8
		x1 = a0 + int64(c)
		x2 = x1
	}
	h := int64(0)
	h = h*31 + x0
	h = h*31 + x1
	h = h*31 + x2
	h = h*31 + int64(y)
	for _, a := range [...]int64{a0, a1, a2, a3, a4, a5, a6, a7, a8, a10, a11, a12, a13, a14, a15, a16, a17, a18, a19, a20, a21, a22, a23, a24, a25} {
		h = h*41 + a
	}
	return h
}

func main() {
	p := make([]int64, 64)
	for i := range p {
		p[i] = int64(i+1)<<32 | int64(i)
	}
	want := [...]uint64{327951454604667456, 11694440227811961264, 6120305881949198018, 11694440227811961264}
	for c, w := range want {
		if got := uint64(f(p, c)); got != w {
			panic(fmt.Sprintf("f(p, %d) = %#x, want %#x", c, got, w))
		}
	}
	fmt.Println("ok")
}
