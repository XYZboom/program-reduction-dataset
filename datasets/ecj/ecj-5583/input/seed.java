import java.util.*;
public class T1 {
    static List<Class<?>> f(Optional<Integer> o, Class<?>[] a) {
        return o.map(n -> List.of(Arrays.copyOf(a, n))).orElse(List.of());
    }
}
