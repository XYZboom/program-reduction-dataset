import java.util.List;
import java.util.stream.Collectors;
import java.util.stream.Stream;

public class Test {

    List<Something> getSomethings() {
        return Stream.of(
                        SomethingA.class,
                        SomethingB.class)
                .map(c -> construct(c)) // UNEXPECTED COMPILER ERROR IN JDK 17+19 (BUT COMPILES IN JDK 8)
                // .map(this::construct) // COMPILES IN JDK 17+19+8
                .collect(Collectors.toList());
    }

    Something construct(Class<? extends Something> clazz) {
        return null;
    }

    interface Context { }
    interface ContextA extends Context { }
    interface ContextB extends Context { }

    interface Something<Ctx extends Context> {
        Ctx getContext();
    }

    interface SpecificSomething<Ctx extends Context>
            extends Something<Ctx> { }

    abstract static class AbstractSomething<Ctx extends Context>
            implements Something<Ctx> {

        @Override
        public Ctx getContext() {
            return null;
        }
    }

    static class SomethingA
            extends AbstractSomething<ContextA>
            implements SpecificSomething<ContextA> { }

    static class SomethingB
            extends AbstractSomething<ContextB>
            implements SpecificSomething<ContextB> { }
}
