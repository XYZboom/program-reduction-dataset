public class Test { 
    public static void main(String[] args) { 
        L1 l1 = new L1(); 
        L2 l2 = new L2(l1); 
        //l2.testWithUnnecessaryCast(); 
         l2.test(); 
         
        System.out.println("Success!"); 
    } 
} 

// <---------------- Abstract classes and containers using generic types -----------------> 
//
//
// //An abstract level 1 class... 
abstract class AbstractL1 { 
     
    public void set() { } 

    // This is a nested subclass, which may access elements from the outer (Level 1) class... 
     public abstract class SubClass {} 
} 

// This is a Level 2 enclosure that wraps a Level 1 class... 
abstract class AbstractL2<L1Type extends AbstractL1> { 
    L1Type l1; 

    public AbstractL2(L1Type enclosure) { this.l1 = enclosure; } 
} 


// <--------------- Actual class implementations for the above ------------> 
//
//
class L1 extends AbstractL1 { 
} 

class L2 extends AbstractL2<L1> { 
     
    public L2(L1 l1) { 
        super(l1); 
    } 

    // This test fails, with a VerifyError claiming that 
    //     // "Type 'AbstractL1' (current frame, stack[3]) is not assignable to 'L1'" 
    //         // even though L1 is clearly a direct subclass of AbstractL1... 
    public void test() { 
        l1.new SubClass() {}; 
    } 
     
    // This test succeeds, but only if the body of the above 'test()' function is commented out... 
    //     // -- a strong indication that 'test()' above triggers a compiler bug, since 
    //         // the existence of that unused code above should not affect the independent code below... 
    //             // Even so, the cast that makes it work should not be required, since 
    //                 // the 'l1' field is explicitly set to be of type L1 in the class declaration above... 
     public void testWithUnnecessaryCast() { 
        ((L1) l1).new SubClass() {}; 
    } 
} 
