package main

import (
	"math"
	"simd/archsimd"
	"testing"
)

//go:noinline
func bothNaN64x8(xs, ys []float64) archsimd.Mask64x8 {
	return archsimd.LoadFloat64x8(xs).IsNaN().And(archsimd.LoadFloat64x8(ys).IsNaN())
}

//go:noinline
func bothNaN32x16(xs, ys []float32) archsimd.Mask32x16 {
	return archsimd.LoadFloat32x16(xs).IsNaN().And(archsimd.LoadFloat32x16(ys).IsNaN())
}

func TestAVX512IsNaNAnd(t *testing.T) {
	if !archsimd.X86.AVX512() {
		t.Skip("CPU lacks AVX-512")
	}

	nan64 := math.NaN()
	x64 := []float64{nan64, 1, nan64, 1, 1, 1, 1, 1}
	y64 := []float64{1, 1, 1, 1, 1, 1, 1, 1}
	if m := bothNaN64x8(x64, y64); m.Any() {
		t.Errorf("Float64x8 IsNaN().And(): got mask %s (Any=true), want all false", m)
	}

	nan32 := float32(math.NaN())
	x32 := []float32{2, nan32, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2}
	y32 := []float32{3, 3, 3, 3, 3, 3, 3, 3, 3, nan32, 3, 3, 3, 3, 3, 3}
	if m := bothNaN32x16(x32, y32); m.Any() {
		t.Errorf("Float32x16 IsNaN().And(): got mask %s (Any=true), want all false", m)
	}
}
