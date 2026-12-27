import java.util.List;

public class Lambda {
  public static void main(String[] args) {
  List.of('x', 'y').stream()
  .max((a, b) -> {return List.of(a).get(0);});
  }
}
