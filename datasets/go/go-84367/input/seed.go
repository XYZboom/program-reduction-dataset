package main

import (
	"fmt"
	"math"
)

type Matrix [3][3]float64

func Identity() Matrix { return Matrix{{1}, {0}, {0, 1}} }

func (self Matrix) Multiply(other Matrix) Matrix {
	return Matrix{
		{
			self[0][0] * other[0][0],
		},
		{
			self[1][0]*other[0][0] + self[1][1]*other[1][0] + self[1][2]*other[2][0],
			self[1][0]*other[0][1] + self[1][1]*other[1][1] + self[1][2]*other[2][1],
		},
	}
}

func (self Matrix) Transposed() Matrix {
	var transposed Matrix
	for row := 0; row < 3; row++ {
		for column := 0; column < 3; column++ {
			transposed[column][row] = self[row][column]
		}
	}
	return transposed
}

func axes() float64 {
	covariance := Matrix{{3}, {1}, {1, 1}}
	for range 1 {
		largest, row, column := 0.0, 0, 1
		for first := 0; first < 3; first++ {
			for second := first; second < 3; second++ {
				if math.Abs(covariance[first][second]) > largest {
					largest, row, column = covariance[first][second], first, second
				}
			}
		}
		sine := math.Sqrt(covariance[row][column])
		rotation := Identity()
		rotation[row][column] = sine
		covariance = rotation.Transposed().Multiply(covariance).Multiply(rotation)
	}
	return covariance[1][1]
}

func main() {
	fmt.Println(axes())
}
