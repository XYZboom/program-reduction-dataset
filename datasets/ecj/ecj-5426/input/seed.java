package some_project;

import java.util.List;
import java.util.Optional;

public class HasFooBarLists<E> {
    public HasFooBarLists() {
        List.of(getFooList().get(0), getBarList().get(0));
    }

    public List<? extends Optional<? super E>> getFooList() { return null; };
    public List<? extends Optional<?>> getBarList() { return null; };
}
