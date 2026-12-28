/*
 * Copyright (c) 2012, Oracle and/or its affiliates. All rights reserved.
 */
package oracle.jsr335.linkage.rec0.anonymous64;

/**
 * Linkage microbenchmark main class.
 * @author Sergey Kuksenko (sergey.kuksenko@oracle.com)
 */
public class Main { 

    public static int developCharacter(Level curr) {
        int cnt = 0;
        Level next; 
        while( (next = curr.up()) != null) {
            cnt++;
            curr = next;
        }
        return cnt;
    }
    
    public static void main(String[] args) {
        long startTime = System.nanoTime();
        int steps = developCharacter(Chain15.getMax());
        long time = System.nanoTime() - startTime; 
        System.out.println("TopLevel "+ steps + " is reached in "+time+" nanoseconds");
    }
}
