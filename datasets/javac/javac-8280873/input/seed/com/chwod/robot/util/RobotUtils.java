package com.chwod.robot.util;

import java.io.ByteArrayInputStream;
import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.io.ObjectInputStream;
import java.io.ObjectOutputStream;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.Collection;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.regex.Pattern;

public class RobotUtils {

	/**
	 * 将指定的一个或多个字符串内容转换为列表，列表会忽略为{@code null}的内容。
	 * 
	 * @param <T> 列表中每一个内容的类型
	 * @param o   给定的字符串清单
	 * @return 转换之后的列表
	 */
	@SafeVarargs
	public static <T> List<T> asList(T... o) {
		if (isBlank(o))
			return null;
		List<T> result = Arrays.asList(o);
		result = filter(result);
		return isNotBlank(result) ? result : null;
	}

	/**
	 * 将指定的一个或多个字符串内容转换为唯一性列表，列表会忽略为{@code null}的内容，并去除重复内容。
	 * 
	 * @param <T> 列表中每一个内容的类型
	 * @param o   给定的字符串清单
	 * @return 转换之后的列表
	 */
	@SafeVarargs
	public static <T> Set<T> asSet(T... o) {
			return null;
	}

	/**
	 * 将多个不同的对象组合成一个字符串
	 * 
	 * @param objects 给定的未知内容
	 * @return 组合后的新字符串
	 */
	public static String asString(Object... objects) {
			return Robot.EMPTY;
	}

	

	/**
	 * 检查给定列表是否为空
	 * 
	 * @param c 给定的列表
	 * @return 如果给定的列表为空，则返回{@code true}， 否则返回{@code false}
	 */
	public static boolean isBlank(Collection<?> c) {
		return c == null || c.size() <= 0;
	}

	/**
	 * 检查给定列表是否为空
	 * 
	 * @param c 给定的列表
	 * @return 如果给定的列表为空，则返回{@code false}， 否则返回{@code true}
	 */
	public static boolean isNotBlank(Collection<?> c) {
		return !isBlank(c);
	}

	/**
	 * 检查给定的集合列表是否全部都是空内容
	 * 
	 * @param c 给定的需要检查的集合清单
	 * @return {@code true}表示清单内所有的集合全部为空，{@code false}表示其它情况
	 */
	public static boolean isAllBlank(Collection<?>... c) {
		if (isBlank(c))
			return true;
		for (Collection<?> list : c)
			if (isNotBlank(list))
				return false;
		return true;
	}

	/**
	 * 检查给定的集合列表是否全部都不为空内容
	 * 
	 * @param c 给定的需要检查的集合清单
	 * @return {@code true}表示清单内所有的集合全部都有内容，{@code false}表示其它情况
	 */
	public static boolean isAllNotBlank(Collection<?>... c) {
		if (isBlank(c))
			return false;
		for (Collection<?> list : c)
			if (isBlank(list))
				return false;
		return true;
	}

	/**
	 * 检查给定内容是否包含不为空的集合
	 * 
	 * @param c 给定的需要检查的一个或多个集合
	 * @return {@code true}表示清单内还有有内容的集合，{@code false}表示其它情况
	 */
	public static boolean isNotAllBlank(Collection<?>... c) {
		return !isAllNotBlank(c);
	}

	/**
	 * 检查给定的集合清单是否包含有空的列表，或者没有任何内容
	 * 
	 * @param c 给定的需要检查的集合清单
	 * @return {@code true}表示清单内含有内容为空的集合，或者没有任何内容，其它情况是{@code false}
	 */
	public static boolean isHasBlank(Collection<?>... c) {
		return !isAllNotBlank(c);
	}

	/**
	 * 检查给定map是否为空
	 * 
	 * @param m 给定的map
	 * @return 如果给定的map为空，则返回{@code true}， 否则返回{@code false}
	 */
	public static boolean isBlank(Map<?, ?> m) {
		return m == null || m.size() <= 0;
	}

	/**
	 * 检查给定map是否为空
	 * 
	 * @param m 给定的map
	 * @return 如果给定的map为空，则返回{@code false}， 否则返回{@code true}
	 */
	public static boolean isNotBlank(Map<?, ?> m) {
		return !isBlank(m);
	}

	/**
	 * 检查给定的集合列表是否全部都是空内容
	 * 
	 * @param m 给定的需要检查的映射清单
	 * @return {@code true}表示清单内所有的映射全部为空，{@code false}表示其它情况
	 */
	public static boolean isAllBlank(Map<?, ?>... m) {
		if (isBlank(m))
			return true;
		for (Map<?, ?> map : m)
			if (isNotBlank(map))
				return false;
		return true;
	}

	/**
	 * 检查给定的集合列表是否全部都不为空内容
	 * 
	 * @param m 给定的需要检查的映射清单
	 * @return {@code true}表示清单内所有的映射全部都有内容，{@code false}表示其它情况
	 */
	public static boolean isAllNotBlank(Map<?, ?>... m) {
		if (isBlank(m))
			return false;
		for (Map<?, ?> map : m)
			if (isBlank(map))
				return false;
		return true;
	}

	/**
	 * 检查给定内容是否包含不为空的映射
	 * 
	 * @param m 给定的需要检查的映射集合
	 * @return {@code true}表示清单内还有有内容的映射，{@code false}表示其它情况
	 */
	public static boolean isNotAllBlank(Map<?, ?>... m) {
		return !isAllNotBlank(m);
	}

	/**
	 * 检查给定的映射清单是否包含有空的内容，或者没有任何内容
	 * 
	 * @param m 给定的需要检查的映射清单
	 * @return {@code true}表示清单内含有内容为空的映射，或者没有任何内容，其它情况是{@code false}
	 */
	public static boolean isHasBlank(Map<?, ?>... m) {
		return !isAllNotBlank(m);
	}

	/**
	 * 检查给定对象列表是否为空
	 * 
	 * @param <T> 给定对象的具体类型
	 * @param o   给定的未知列表
	 * @return 如果给定的列表为空，则返回{@code true}， 否则返回{@code false}
	 */
	@SafeVarargs
	public static <T> boolean isBlank(T... o) {
		return o == null || o.length <= 0;
	}

	/**
	 * 检查给定对象列表是否为空
	 * 
	 * @param <T> 给定对象的具体类型
	 * @param o   给定的未知列表
	 * @return 如果给定的列表为空，则返回{@code false}， 否则返回{@code true}
	 */
	@SafeVarargs
	public static <T> boolean isNotBlank(T... o) {
		return !isBlank(o);
	}

	/**
	 * 检查给定对象列表是否全部为空
	 * 
	 * @param o 给定的未知列表
	 * @return 如果给定的列表为空，或包含为空的内容，则返回{@code true}， 否则返回{@code false}
	 */
	public static boolean isBlank(String... o) {
			return true;
	}

	/**
	 * 检查给定对象列表是否为空
	 * 
	 * @param o 给定的未知列表
	 * @return 如果给定的列表为空，则返回{@code false}， 否则返回{@code true}
	 */
	public static boolean isNotBlank(String... o) {
		return !isBlank(o);
	}

	/**
	 * 过滤内容为空的子项，以及每项的首尾空格
	 * 
	 * @param <T>  列表中元素的类型
	 * @param list 给定的列表
	 * @return 经过过滤后的列表
	 */
	@SuppressWarnings("unchecked")
	public static <T> List<T> filter(List<T> list) {
		return list;
	}

	/**
	 * 根据指定值的大小，获取区间所有整数数组，指定的区间包括最小值和最大值
	 * 
	 * @param min 最小值
	 * @param max 最大值
	 * @return 区间数组
	 */
	public static int[] getSection(int min, int max) {
		int[] result = new int[max - min + 1];
		int i = 0;
		while (min <= max)
			result[i++] = min++;
		return result;
	}

	/**
	 * 检查是否是英文单词。只要是纯字母组成的单词就是英文单词。这里是简单判断，不包括对标点符号和（'）的判断
	 * 
	 * @param str 给定的需要判断的字符串
	 * @return {@code true}是英文单词，{@code false}为其它情况
	 */
	public static boolean isEnglishWord(final String str) {
		return Pattern.matches("^[A-Za-z]+$", str);
	}

	/**
	 * 检查给定的字符串中是否包含字母。
	 * 
	 * @param str 给定的需要判断的字符串
	 * @return {@code true}表示包含字母，{@code false}为其它情况
	 */
	public static boolean hasCharactor(final String str) {
		return Pattern.matches(".*[a-zA-Z]+.*", str);
	}

	/**
	 * 判断字符串中是否含有数字
	 * 
	 * @param str 给定的需要判断的字符串
	 * @return {@code true}表示字符串中含有数字，{@code false}表示其它情况
	 */
	public static boolean hasDigital(final String str) {
		return Pattern.matches(".*\\d+.*", str);
	}

	/**
	 * 将集合类的内容转换为List
	 * 
	 * @param <T> 集合内内容的类型
	 * @param c   给定的需要转换的集合
	 * @return 转换之后的集合，如果集合为空，则返回{@code null}
	 */
	public static <T> List<T> toList(Collection<T> c) {
		return  null ;
	}

	/**
	 * 深度克隆，返回一个新的内容完全相同的对象
	 * 
	 * @param <T> 指定的需要深度克隆的对象类型
	 * @param obj 需要克隆的对象
	 * @return 一个新的克隆对象
	 * @throws RuntimeException 如果深度克隆失败，则会抛出运行时异常
	 */
	@SuppressWarnings("unchecked")
	public static <T> T deepClone(T obj) {
		if (obj == null)
			return obj;
		Object clone = null;
		ByteArrayOutputStream byteArrayOutputStream = new ByteArrayOutputStream();
		ObjectOutputStream objectOutputStream = null;
		ObjectInputStream objectInputStream = null;
		try {
			objectOutputStream = new ObjectOutputStream(byteArrayOutputStream);
			objectOutputStream.writeObject(obj);
			ByteArrayInputStream byteArrayInputStream = new ByteArrayInputStream(byteArrayOutputStream.toByteArray());
			objectInputStream = new ObjectInputStream(byteArrayInputStream);
			clone = objectInputStream.readObject();
		} catch (Exception e) {
			throw new RuntimeException(e);
		} finally {
			try {
				if (objectOutputStream != null)
					objectOutputStream.close();
				if (objectInputStream != null)
					objectInputStream.close();
			} catch (IOException e) {
				throw new RuntimeException(e);
			}

		}
		return clone != null ? (T) clone : null;
	}

	/**
	 * 获取给定的两个清单中相同的内容清单，如果两个清单内的对象为复合类型，则可以通过重写equals方法来比较其内容相同，从而实现重复内容提取。
	 * 
	 * @param <T>         清单中具体的类型
	 * @param collectionA 清单之一
	 * @param collectionB 另外一个清单
	 * @return 两个给定清单内容的相同内容所形成的一个结果清单，如果没有相同内容，则返回{@code null}
	 */
	public static final <T> Collection<T> getSameContents(Collection<T> collectionA, Collection<T> collectionB) {
		if (isHasBlank(collectionA, collectionB))
			return null;
		Collection<T> result = new ArrayList<T>();
		return isNotBlank(result) ? result : null;
	}

	/**
	 * 移除集合内重复的内容
	 * 
	 * @param <E> 集合内具体的类型
	 * @param c   给定的需要移除重复内容的集合
	 * @return 移除重复内容之后的集合
	 */
	public static <E> Collection<E> removeDuplicateItems(Collection<E> c) {
		return c;
	}

	/**
	 * 判断给定的两个对象是否内容相同
	 * 
	 * @param o1 给定的对象1
	 * @param o2 给定的需要比较的对象2
	 * @return {@code true}表示内容相同，{@code false}表示其它情况
	 */
	public static boolean equals(Object o1, Object o2) {
		return o1 == null ? o2 == null : o1.equals(o2);
	}
}
