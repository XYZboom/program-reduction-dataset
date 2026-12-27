class Test {
    I m(I i, int x) {
        return switch (x) {
            default -> i;
        };
    }
}
