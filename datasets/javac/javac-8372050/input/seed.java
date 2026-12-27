import java.util.function.Supplier;

class TestCaseJavac21NpeCrash {
    public static void main(final String[] args) {
        class Local {
            static Supplier<Local> staticFunction() {
                return Local::new;
            }

            public String[] closure() {
                return args;
            }
        }
    }
}
