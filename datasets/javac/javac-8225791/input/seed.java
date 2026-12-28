import java.util.function.Function; 

public class JavacInferenceBug { 
    private static void twoPrimitiveParam(int a, int b) { } 
    private static void twoPrimitiveParam(long a, long b) { } 
     
    private static void twoBoxedParam(Integer a, Integer b) { } 
    private static void twoBoxedParam(Long a, Long b) { } 
     
    private static void twoMixedParam(int a, Integer b) { } 
    private static void twoMixedParam(long a, Long b) { } 
     
    private static void twoMixedObjParam(int a, Integer b) { } 
    private static void twoMixedObjParam(int a, Object b) { } 
     
    private static void singlePrimitiveWidening(int a) { } 
    private static void singlePrimitiveWidening(long a) { } 
     
    private static void singlePrimitiveNarrowing(int a) { } 
    private static void singlePrimitiveNarrowing(short a) { } 
     
    private static void singleBoxedWidening(Integer a) { } 
    private static void singleBoxedWidening(Long a) { } 
     
    private static void singleBoxedNarrowing(Integer a) { } 
    private static void singleBoxedNarrowing(Short a) { } 
     
    private static <T> T infer(Function<String, T> function) { 
        return null; 
    } 
     
    public static void main(String[] args) { 
        twoPrimitiveParam(1, infer(Integer::valueOf)); 
        twoBoxedParam(1, infer(Integer::valueOf)); 
        twoMixedObjParam(1, infer(Integer::valueOf)); 
         
        // javac fails: Ambiguous 
        twoMixedParam(1, infer(Integer::valueOf)); 
         
        // Works fine 
        singlePrimitiveWidening(infer(Integer::valueOf)); 
        // javac fails: Thinks upper bounds are Object and Short 
        // In Java 8: no instance(s) of type variable(s) exist so that T conforms to short 
        singlePrimitiveNarrowing(infer(Integer::valueOf)); 
         
        // javac fails: Ambiguous 
        singleBoxedWidening(infer(Integer::valueOf)); 
        // javac fails: Ambiguous 
        singleBoxedNarrowing(infer(Integer::valueOf)); 
    } 
} 