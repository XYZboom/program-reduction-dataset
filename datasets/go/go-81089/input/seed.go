package main

import "log"

type Conn interface{ Hello() }
type PoolConn struct{ Conn } // embedded interface
type CustomConn struct{}

func (p CustomConn) Hello() { log.Print("Hello") }

func call[T Conn](c T) { c.Hello() }

func main() {
	// Crash: generic + pointer type parameter + embedded interface
	call[*PoolConn](&PoolConn{Conn: CustomConn{}})
}
