package main

var x = f(x+0)()
func f(int) func() int { return nil }

func main(){}
