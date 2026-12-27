interface StubElement<T>{
    T getPsi();
}

abstract class StubElementBase<T> implements StubElement<T> {
    @Override
    public T getPsi() {
        return null;
    }
}

abstract class MyStubbedElement<T extends StubElementBase<?> & Runnable>  {}
