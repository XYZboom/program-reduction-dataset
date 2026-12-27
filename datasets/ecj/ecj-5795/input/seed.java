package repro;

public class RecordPatternFrameRepro {

  sealed interface Shape {
  }

  record Circle(String radius) implements Shape {
  }

  record Square(String side) implements Shape {
  }

  static String describe(Shape shape) {
    String result;

    try {
      result = switch (shape) {
        case Circle(String radius) -> "circle " + radius;
        case Square(String side) -> "square " + side;
      };
    } catch (Throwable t) {
      result = "error";
    }

    return result;
  }

  public static void main(String[] args) {
    System.out.println(describe(new Circle("1.0")));
  }

}
