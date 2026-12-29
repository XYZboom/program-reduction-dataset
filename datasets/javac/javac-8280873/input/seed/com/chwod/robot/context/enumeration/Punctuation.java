package com.chwod.robot.context.enumeration;

import java.util.ArrayList;
import java.util.Arrays;
import java.util.Collection;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import com.chwod.robot.util.Language;
import com.chwod.robot.util.Robot;
import com.chwod.robot.util.RobotUtils;

/**
 * 标点符号
 * 
 * @author liuxun
 *
 */
public enum Punctuation {

	/**
	 * 逗号(全角)
	 */
	COMMA_FULL_ANGLE(Robot.COMMA_FULL_ANGLE, Language.COMMA_FULL_ANGLE),

	/**
	 * 逗号(半角)
	 */
	COMMA_HALF_ANGLE(Robot.COMMA_HALF_ANGLE, Language.COMMA_HALF_ANGLE),

	/**
	 * 单引号
	 */
	SINGLE_QUOTATION_MASK(Robot.SINGLE_QUOTATION_MASK, Language.SINGLE_QUOTATION_MASK),

	/**
	 * 叹号(全角)
	 */
	EXCLAMATORY_MARK_FULL_ANGLE(Robot.EXCLAMATORY_MARK_FULL_ANGLE, Language.EXCLAMATORY_MARK_FULL_ANGLE),

	/**
	 * 叹号(半角)
	 */
	EXCLAMATORY_MARK_HALF_ANGLE(Robot.EXCLAMATORY_MARK_HALF_ANGLE, Language.EXCLAMATORY_MARK_HALF_ANGLE),

	/**
	 * 问号(全角)
	 */
	QUESTION_MARK_FULL_ANGLE(Robot.QUESTION_MARK_FULL_ANGLE, Language.QUESTION_MARK_FULL_ANGLE),

	/**
	 * 问号(半角)
	 */
	QUESTION_MARK_HALF_ANGLE(Robot.QUESTION_MARK_HALF_ANGLE, Language.QUESTION_MARK_HALF_ANGLE),

	/**
	 * 句号(全角)
	 */
	FULL_STOP_FULL_ANGLE(Robot.FULL_STOP_FULL_ANGLE, Language.FULL_STOP_FULL_ANGLE),

	/**
	 * 句号(半角)
	 */
	FULL_STOP_HALF_ANGLE(Robot.FULL_STOP_HALF_ANGLE, Language.FULL_STOP_HALF_ANGLE),

	/**
	 * 分号(全角)
	 */
	SEMICOLON_FULL_ANGLE(Robot.SEMICOLON_FULL_ANGLE, Language.SEMICOLON_FULL_ANGLE),

	/**
	 * 分号(半角)
	 */
	SEMICOLON_HALF_ANGLE(Robot.SEMICOLON_HALF_ANGLE, Language.SEMICOLON_HALF_ANGLE),

	/**
	 * 冒号(全角)
	 */
	COLON_FULL_ANGLE(Robot.COLON_FULL_ANGLE, Language.COLON_FULL_ANGLE),

	/**
	 * 冒号(半角)
	 */
	COLON_HALF_ANGLE(Robot.COLON_HALF_ANGLE, Language.COLON_HALF_ANGLE),

	/**
	 * 顿号
	 */
	DUNHAO(Robot.DUNHAO, Language.DUNHAO),

	/**
	 * 左双引号(全角)
	 */
	QUOTE_LEFT_FULL_ANGLE(Robot.QUOTE_LEFT_FULL_ANGLE, Language.QUOTE_LEFT_FULL_ANGLE),

	/**
	 * 右双引号(全角)
	 */
	QUOTE_RIGHT_FULL_ANGLE(Robot.QUOTE_RIGHT_FULL_ANGLE, Language.QUOTE_RIGHT_FULL_ANGLE),

	/**
	 * 双引号(半角)
	 */
	QUOTE_HALF_ANGLE(Robot.QUOTE_HALF_ANGLE, Language.QUOTE_HALF_ANGLE),

	/**
	 * 左书名号(全角)
	 */
	BOOKFLAG_LEFT_FULL_ANGLE(Robot.BOOKFLAG_LEFT_FULL_ANGLE, Language.BOOKFLAG_LEFT_FULL_ANGLE),

	/**
	 * 右书名号(全角)
	 */
	BOOKFLAG_RIGHT_FULL_ANGLE(Robot.BOOKFLAG_RIGHT_FULL_ANGLE, Language.BOOKFLAG_RIGHT_FULL_ANGLE),

	/**
	 * 左小括号(全角)
	 */
	BRACKETS_LEFT_FULL_ANGLE(Robot.BRACKETS_LEFT_FULL_ANGLE, Language.BRACKETS_LEFT_FULL_ANGLE),

	/**
	 * 右小括号(全角)
	 */
	BRACKETS_RIGHT_FULL_ANGLE(Robot.BRACKETS_RIGHT_FULL_ANGLE, Language.BRACKETS_RIGHT_FULL_ANGLE),

	/**
	 * 左小括号(半角)
	 */
	BRACKETS_LEFT_HALF_ANGLE(Robot.BRACKETS_LEFT_HALF_ANGLE, Language.BRACKETS_LEFT_HALF_ANGLE),

	/**
	 * 右小括号(半角)
	 */
	BRACKETS_RIGHT_HALF_ANGLE(Robot.BRACKETS_RIGHT_HALF_ANGLE, Language.BRACKETS_RIGHT_HALF_ANGLE),

	/**
	 * 左方括号(全角)
	 */
	SQUARE_BRACKETS_LEFT_FULL_ANGLE(Robot.SQUARE_BRACKETS_LEFT_FULL_ANGLE, Language.SQUARE_BRACKETS_LEFT_FULL_ANGLE),

	/**
	 * 右方括号(全角)
	 */
	SQUARE_BRACKETS_RIGHT_FULL_ANGLE(Robot.SQUARE_BRACKETS_RIGHT_FULL_ANGLE, Language.SQUARE_BRACKETS_RIGHT_FULL_ANGLE),

	/**
	 * 左方括号(半角)
	 */
	SQUARE_BRACKETS_LEFT_HALF_ANGLE(Robot.SQUARE_BRACKETS_LEFT_HALF_ANGLE, Language.SQUARE_BRACKETS_LEFT_HALF_ANGLE),

	/**
	 * 右方括号(半角)
	 */
	SQUARE_BRACKETS_RIGHT_HALF_ANGLE(Robot.SQUARE_BRACKETS_RIGHT_HALF_ANGLE, Language.SQUARE_BRACKETS_RIGHT_HALF_ANGLE),

	/**
	 * 左大括号(全角)
	 */
	CURLY_BRACES_LEFT_FULL_ANGLE(Robot.CURLY_BRACES_LEFT_FULL_ANGLE, Language.CURLY_BRACES_LEFT_FULL_ANGLE),

	/**
	 * 右大括号(全角)
	 */
	CURLY_BRACES_RIGHT_FULL_ANGLE(Robot.CURLY_BRACES_RIGHT_FULL_ANGLE, Language.CURLY_BRACES_RIGHT_FULL_ANGLE),

	/**
	 * 左大（花）括号(半角)
	 */
	CURLY_BRACES_LEFT_HALF_ANGLE(Robot.CURLY_BRACES_LEFT_HALF_ANGLE, Language.CURLY_BRACES_LEFT_HALF_ANGLE),

	/**
	 * 右大（花）括号(半角)
	 */
	CURLY_BRACES_RIGHT_HALF_ANGLE(Robot.CURLY_BRACES_RIGHT_HALF_ANGLE, Language.CURLY_BRACES_RIGHT_HALF_ANGLE);

	/**
	 * 句子解析结构中代表标点符号的标识
	 */
	public static final String PUNCTUATION = "X";

	private String symbol;
	private String cName;

	private Punctuation(String symbol, String cName) {
		this.symbol = symbol;
		this.cName = cName;
	}

	/**
	 * @return 标点符号
	 */
	public String symbol() {
		return this.symbol;
	}

	/**
	 * @return 中文名称
	 */
	public String cName() {
		return this.cName;
	}

	@Override
	public String toString() {
		return this.symbol();
	}

	/**
	 * 检查给定的字符串是否是某个标点符号
	 * 
	 * @param punctuation 给定的需要检查的字符串
	 * @return {@code true}表示是当前标点符号，{@code false}表示其它情况
	 */
	public boolean equals(String punctuation) {
		return this == get(punctuation);
	}

	/**
	 * 标点符号和类型之间的映射，方便将标点符号转换为对应的类型
	 */
	private static final Map<String, Punctuation> symbolMap = symbolMap();

	/**
	 * 将标点符号转换为类型
	 * 
	 * @param symbol 给定的需要转换的标点符号
	 * @return 符号对应的类型，如果没有找到对应的类型，则返回{@code null}
	 */
	public static final Punctuation get(String symbol) {
		return null;
	}

	/**
	 * 冒号（全角、半角）集合
	 */
	public static final List<Punctuation> colonS = Arrays.asList(COLON_FULL_ANGLE, COLON_HALF_ANGLE);

	/**
	 * 有结束意义的标点符合的集合
	 */
	public static final List<Punctuation> endS = Arrays.asList(FULL_STOP_FULL_ANGLE, FULL_STOP_HALF_ANGLE);

	/**
	 * 全角小括号集合
	 */
	public static final List<Punctuation> BRACKETS_FULL_ANGLE = Arrays.asList(BRACKETS_LEFT_FULL_ANGLE,
			BRACKETS_RIGHT_FULL_ANGLE);

	/**
	 * 半角小括号集合
	 */
	public static final List<Punctuation> BRACKETS_HALF_ANGLE = Arrays.asList(BRACKETS_LEFT_HALF_ANGLE,
			BRACKETS_RIGHT_HALF_ANGLE);

	/**
	 * 全半角左边小括号集合
	 */
	public static final List<Punctuation> BRACKETS_LEFT = Arrays.asList(BRACKETS_LEFT_FULL_ANGLE,
			BRACKETS_LEFT_HALF_ANGLE);

	/**
	 * 全半角右边小括号集合
	 */
	public static final List<Punctuation> BRACKETS_RIGHT = Arrays.asList(BRACKETS_RIGHT_FULL_ANGLE,
			BRACKETS_RIGHT_HALF_ANGLE);

	/**
	 * 全半角所有小括号集合
	 */
	public static final List<Punctuation> BRACKETS = Arrays.asList(BRACKETS_LEFT_FULL_ANGLE, BRACKETS_LEFT_HALF_ANGLE,
			BRACKETS_RIGHT_FULL_ANGLE, BRACKETS_RIGHT_HALF_ANGLE);

	/**
	 * 检查给定的内容是否是括号
	 * 
	 * @param str 给定的需要检查的内容
	 * @return {@code true}表示是括号中的一种, {@code false}表示其它情况
	 */
	public static final boolean isBracket(String str) {
		Punctuation type = get(str);
		if (type != null && BRACKETS.contains(type))
			return true;
		return false;
	}

	/**
	 * 半角方括号标点符号的集合
	 */
	public static final List<Punctuation> SQUARE_BRACKETS_HALF_ANGLE = Arrays.asList(SQUARE_BRACKETS_LEFT_HALF_ANGLE,
			SQUARE_BRACKETS_RIGHT_HALF_ANGLE);

	/**
	 * 半角花括号标点符号的符合
	 */
	public static final List<Punctuation> CURLY_BRACES_HALF_ANGLE = Arrays.asList(CURLY_BRACES_LEFT_HALF_ANGLE,
			CURLY_BRACES_RIGHT_HALF_ANGLE);

	/**
	 * 有包围结构的标点符号中的起始标点符号的集合
	 */
	public static final List<Punctuation> PACKAGE_FLAG_LEFT = Arrays.asList(QUOTE_LEFT_FULL_ANGLE,
			BOOKFLAG_LEFT_FULL_ANGLE, BRACKETS_LEFT_FULL_ANGLE, BRACKETS_LEFT_HALF_ANGLE,
			SQUARE_BRACKETS_LEFT_HALF_ANGLE, CURLY_BRACES_LEFT_HALF_ANGLE);

	/**
	 * 有包围结构的标点符号中的结束标点符号的集合
	 */
	public static final List<Punctuation> PACKAGE_FLAG_RIGHT = Arrays.asList(QUOTE_RIGHT_FULL_ANGLE,
			BOOKFLAG_RIGHT_FULL_ANGLE, BRACKETS_RIGHT_FULL_ANGLE, BRACKETS_RIGHT_HALF_ANGLE,
			SQUARE_BRACKETS_RIGHT_HALF_ANGLE, CURLY_BRACES_RIGHT_HALF_ANGLE);

	/**
	 * 全半角的映射集合
	 */
	private static final Map<Punctuation, Punctuation> _full_half_angle_map = new HashMap<Punctuation, Punctuation>();
	static {
		_full_half_angle_map.put(COMMA_FULL_ANGLE, COMMA_HALF_ANGLE);
		_full_half_angle_map.put(EXCLAMATORY_MARK_FULL_ANGLE, EXCLAMATORY_MARK_HALF_ANGLE);
		_full_half_angle_map.put(QUESTION_MARK_FULL_ANGLE, QUESTION_MARK_HALF_ANGLE);
		_full_half_angle_map.put(FULL_STOP_FULL_ANGLE, FULL_STOP_HALF_ANGLE);
		_full_half_angle_map.put(SEMICOLON_FULL_ANGLE, SEMICOLON_HALF_ANGLE);
		_full_half_angle_map.put(COLON_FULL_ANGLE, COLON_HALF_ANGLE);
		_full_half_angle_map.put(QUOTE_LEFT_FULL_ANGLE, QUOTE_HALF_ANGLE);
		_full_half_angle_map.put(QUOTE_RIGHT_FULL_ANGLE, QUOTE_HALF_ANGLE);
		_full_half_angle_map.put(BRACKETS_LEFT_FULL_ANGLE, BRACKETS_LEFT_HALF_ANGLE);
		_full_half_angle_map.put(BRACKETS_RIGHT_FULL_ANGLE, BRACKETS_RIGHT_HALF_ANGLE);
		_full_half_angle_map.put(SQUARE_BRACKETS_LEFT_FULL_ANGLE, SQUARE_BRACKETS_LEFT_HALF_ANGLE);
		_full_half_angle_map.put(SQUARE_BRACKETS_RIGHT_FULL_ANGLE, SQUARE_BRACKETS_RIGHT_HALF_ANGLE);
		_full_half_angle_map.put(CURLY_BRACES_LEFT_FULL_ANGLE, CURLY_BRACES_LEFT_HALF_ANGLE);
		_full_half_angle_map.put(CURLY_BRACES_RIGHT_FULL_ANGLE, CURLY_BRACES_RIGHT_HALF_ANGLE);
	}

	/**
	 * 半角-全角的映射集合
	 */
	private static final Map<Punctuation, Punctuation> _half_full_angle_map = new HashMap<Punctuation, Punctuation>();

	/**
	 * 检查是否是顿号
	 * 
	 * @param punctuation 要检查的标点符号
	 * @return {@code true}表示是顿号，否则为{@code false}
	 */
	public static final boolean isDunhao(String punctuation) {
		return Punctuation.DUNHAO == get(punctuation);
	}

	/**
	 * 是否是中英文冒号
	 * 
	 * @param punctuation 给定的需要判定的标点符号
	 * @return {@code true}是冒号，否则为{@code false}
	 */
	public static final boolean isColon(String punctuation) {
		Punctuation type = get(punctuation);
		if (type == null) {
			return false;
		}
		if (colonS.contains(type)) {
			return true;
		}
		return false;
	}

	/**
	 * 判断是否是句号等表达结尾的标点符号，如果为空，也表示结束了。
	 * <b>请注意：</b>这在一定程度上表达当前意义已经结束，但是并不等于后面没有内容，如果需要表达后续已经没有内容，需要配合其他判断。
	 * 
	 * @param punctuation 给定的需要判定的标点符号
	 * @return {@code true}是结束标点符号，否则为{@code false}
	 */
	public static final boolean isEndPunctuation(String punctuation) {
		Punctuation type = get(punctuation);
		if (type == null) {
			return false;
		}
		if (endS.contains(type)) {
			return true;
		}
		return false;
	}

	/**
	 * 根据给定的字符串，返回对应的半角字符，目前仅支持部分标点符号。等以后遇到其它的再完善。
	 * 
	 * @param fullSymbol 给定的字符串
	 * @return 对应的半角字符，如果没有找到，则将原始内容返回
	 */
	public static String getHelfAngle(String fullSymbol) {
		Punctuation fullType = get(fullSymbol);
		if (fullType == null) {
			return fullSymbol;
		}
		Punctuation halfType = _full_half_angle_map.get(fullType);
		if (halfType != null) {
			return halfType.toString();
		}
		return fullSymbol;
	}

	/**
	 * 将给定的字符串中的全角字符替换为对应的半角字符，目前仅支持部分标点符号。
	 * 
	 * @param str 给定的字符串
	 * @return 替换之后的新字符串
	 */
	public static String changeToHalfAngle(String str) {
		return null;
	}

	/**
	 * 创建标点符号和类型之间的映射关系
	 */
	private static final Map<String, Punctuation> symbolMap() {
		Map<String, Punctuation> map = new HashMap<String, Punctuation>();
		return map;
	}

	/**
	 * 返回标点符号的长度
	 * 
	 * @return 长度
	 */
	public int length() {
		return this.symbol().length();
	}

	/**
	 * 将给定的字符串清单转换为标点符号清单，如果包含非标点符号的内容，则会被忽略
	 * 
	 * @param contents 给定的需要转换的内容清单
	 * @return 标点符号清单，如果没有内容，则返回{@code null}
	 */
	public static Collection<Punctuation> transfer(Collection<String> contents) {
		if (RobotUtils.isBlank(contents)) {
			return null;
		}
		Collection<Punctuation> result = new ArrayList<Punctuation>();
		return RobotUtils.isNotBlank(result) ? result : null;
	}
}
