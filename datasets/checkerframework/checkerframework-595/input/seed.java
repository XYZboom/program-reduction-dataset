import java.util.Map;

public abstract class KeyForRefinement {
    public void working1(Object key) {
        Map<Object, Object> m = getObjectMap();
        if (!m.containsKey(key)) {
            m.put(key, new Object());
        }
        m.get(key).toString();
    }

    public void working2(Integer key) {
        Map<Integer, Object> m = getIntegerMap();
        if (!m.containsKey(key)) {
            m.put(key, new Object());
        }
        m.get(key).toString();
    }

    public void working3(Double key) {
        Map<Double, Object> m = getDoubleMap();
        if (!m.containsKey(key)) {
            m.put(key, new Object());
        }
        m.get(key).toString();
    }

    public void notWorking1(int key) {
        Map<Integer, Object> m = getIntegerMap();
        if (!m.containsKey(key)) {
            m.put(key, new Object());
        }
        m.get(key).toString();  // Should not generate error but does
    }

    public void notWorking2(double key) {
        Map<Double, Object> m = getDoubleMap();
        if (!m.containsKey(key)) {
            m.put(key, new Object());
        }
        m.get(key).toString();  // Should not generate error but does
    }

    public abstract Map<Object, Object> getObjectMap();
    public abstract Map<Integer, Object> getIntegerMap();
    public abstract Map<Double, Object> getDoubleMap();
}
