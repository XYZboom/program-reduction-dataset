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
 * 包含句子的成分定义，包含标点符号的具体定义
 * 
 * @future 在未来理想的情况下，这些定义会逐步消失
 * 
 * @author liuxun
 *
 */
public enum EventType {

	/**
	 * 时间
	 */
	WHEN(Robot.W, Robot.WHEN, Language.WHEN, 0, 9, 0x001),

	/**
	 * 主语定语
	 */
	ATTR_SUBJECT(Robot.AS, Robot.ATTR_SUBJECT, Language.ATTR_SUBJECT, 1, 2, 0x002),

	/**
	 * 主语
	 */
	SUBJECT(Robot.S, Robot.SUBJECT, Language.SUBJECT, 2, 0, 0x004),

	/**
	 * 主语后补语
	 */
	SUBJECT_COMPLEMENT(Robot.SC, Robot.SUBJECT_COMPLEMENT, Language.SUBJECT_COMPLEMENT, 3, 4, 0x008),

	/**
	 * 状语
	 */
	ADVERBIAL(Robot.A, Robot.ADVERBIAL, Language.ADVERBIAL, 4, 7, 0x010),

	/**
	 * 谓语
	 */
	PREDICATE(Robot.P, Robot.PREDICATE, Language.PREDICATE, 5, 6, 0x020),

	/**
	 * 补语
	 */
	COMPLEMENT(Robot.C, Robot.COMPLEMENT, Language.COMPLEMENT, 6, 8, 0x040),

	/**
	 * 宾语定语
	 */
	ATTR_OBJECT(Robot.AO, Robot.ATTR_OBJECT, Language.ATTR_OBJECT, 7, 3, 0x080),

	/**
	 * 宾语
	 */
	OBJECT(Robot.O, Robot.OBJECT, Language.OBJECT, 8, 1, 0x100),

	/**
	 * 宾语后补语
	 */
	OBJECT_COMPLEMENT(Robot.OC, Robot.OBJECT_COMPLEMENT, Language.OBJECT_COMPLEMENT, 9, 5, 0x200),

	/**
	 * 可忽略内容
	 */
	IGNORE(Robot.I, Robot.IGNORE, Language.IGNORE, 10, 10, 0x400),

	/**
	 * 未知内容
	 */
	UNKNOWN(Robot.U, Robot.UNKNOWN, Language.UNKNOWN, 11, 11, 0x800);

	/**
	 * 显示名称
	 */
	private String name;

	/**
	 * 英文全称
	 */
	private String eName;

	/**
	 * 中文全称
	 */
	private String cName;

	/**
	 * 可以用数字代表某个类型,以方便用数字代表一个或者多个类型
	 */
	private int code;

	/**
	 * 代表先后顺序的序号
	 */
	private int orderId;

	/**
	 * 优先级id
	 */
	private int priorityId;

	private EventType(String name, String eName, String cName, int orderId, int priorityId, int code) {
		this.name = name;
		this.eName = eName;
		this.cName = cName;
		this.orderId = orderId;
		this.priorityId = priorityId;
		this.code = code;
	}

	private static Map<String, EventType> shortNameMap;
	private static Map<String, EventType> cNameMap;
	private static Map<String, EventType> eNameMap;

	/**
	 * 按照先后顺序排列所有属性清单。
	 * <p>
	 * 先后顺其可以明确句子成分的先后顺序，使其不会乱排
	 */
	public static final List<EventType> orderedTypeList = typeOrderList();

	/**
	 * 按照顺序排列的所有属性列表的数组形式
	 */
	public static final EventType[] orderedTypes = orderedTypeList.toArray(new EventType[] {});

	/**
	 * 所有的es使用的keyword字段的集合
	 */
	public static final String[] keywordsOfAllTypes = typeKeywords();

	/**
	 * 按照优先级顺序排列的属性清单
	 * <p>
	 * 优先级顺序可以支持在同时存在多个属性时，优先考虑的属性
	 */
	public static final List<EventType> typePriorityList = typePriorityList();

	/**
	 * 一个句子的主要成分，通常避免大量出现的副词，使意义更加精确
	 */
	public static final List<EventType> mainTypeList = Arrays.asList(//
			ATTR_SUBJECT, //
			SUBJECT, //
			ADVERBIAL, //
			PREDICATE, //
			ATTR_OBJECT, //
			OBJECT //
	);

	/**
	 * 一个句子的主要成分(数组形式)，通常避免大量出现的副词，使意义更加精确
	 */
	public static final EventType[] mainTypes = mainTypeList.toArray(new EventType[] {});

	/**
	 * 一个句子中的核心部分，体现句子的主要意思的组成部分，主要包括主语、谓语和宾语
	 */
	public static final List<EventType> primaryTypeList = Arrays.asList(//
			SUBJECT, //
			PREDICATE, //
			OBJECT//
	);

	/**
	 * 一个句子中的核心部分(数组形式)，体现句子的主要意思的组成部分，主要包括主语、谓语和宾语
	 */
	public static final EventType[] primaryTypes = primaryTypeList.toArray(new EventType[] {});

	/**
	 * 修饰性属性清单，包含主语定语、状语和宾语定语
	 */
	public static final List<EventType> modifyTypeList = Arrays.asList(//
			ATTR_SUBJECT, //
			ADVERBIAL, //
			ATTR_OBJECT//
	);

	/**
	 * 修饰性属性清单，包含主语定语、状语和宾语定语
	 */
	public static final EventType[] modifyTypes = modifyTypeList.toArray(new EventType[] {});

	/**
	 * 主语定语和主语
	 */
	public static final List<EventType> baseSubjectTypeList = Arrays.asList(//
			ATTR_SUBJECT, //
			SUBJECT//
	);

	/**
	 * 主语定语和主语 - 数组形式
	 */
	public static final EventType[] baseSubjectTypes = baseSubjectTypeList.toArray(new EventType[] {});

	/**
	 * 主语定语、主语和主语后补语
	 */
	public static final List<EventType> fullSubjectTypeList = Arrays.asList(//
			ATTR_SUBJECT, //
			SUBJECT, //
			SUBJECT_COMPLEMENT//
	);

	/**
	 * 主语、主语定语和主语后补语 - 数组形式
	 */
	public static final EventType[] fullSubjectTypes = fullSubjectTypeList.toArray(new EventType[] {});

	/**
	 * 状语和谓语
	 */
	public static final List<EventType> basePredicateTypeList = Arrays.asList(//
			ADVERBIAL, //
			PREDICATE //
	);

	/**
	 * 状语和谓语 - 数组形式
	 */
	public static final EventType[] basePredicateTypes = basePredicateTypeList.toArray(new EventType[] {});

	/**
	 * 状语，谓语和补语清单
	 */
	public static final List<EventType> fullPredicateTypeList = Arrays.asList(//
			ADVERBIAL, //
			PREDICATE, //
			COMPLEMENT//
	);

	/**
	 * 谓语、状语和补语清单 - 数组形式
	 */
	public static final EventType[] fullPredicateTypes = fullPredicateTypeList.toArray(new EventType[] {});

	/**
	 * 宾语及其宾语定语
	 */
	public static final List<EventType> baseObjectTypeList = Arrays.asList(//
			ATTR_OBJECT, //
			OBJECT //
	);

	/**
	 * 宾语及其宾语定语 - 数组形式
	 */
	public static final EventType[] baseObjectTypes = baseObjectTypeList.toArray(new EventType[] {});

	/**
	 * 宾语定语、宾语和宾语后补语
	 */
	public static final List<EventType> fullObjectTypeList = Arrays.asList(//
			ATTR_OBJECT, //
			OBJECT, //
			OBJECT_COMPLEMENT//
	);

	/**
	 * 宾语定语、宾语和宾语后补语
	 */
	public static final EventType[] fullObjectTypes = fullObjectTypeList.toArray(new EventType[] {});

	/**
	 * 补语类型清单(数组形式)，包括主语后补语、补语和宾语后补语
	 */
	public static final EventType[] complementTypes = new EventType[] { //
			SUBJECT_COMPLEMENT, //
			COMPLEMENT, //
			OBJECT_COMPLEMENT//
	};

	/**
	 * 补语类型清单(列表形式)，包括主语后补语、补语和宾语后补语
	 */
	public static final List<EventType> complementTypeList = Arrays.asList(complementTypes);

	/**
	 * 几个补语所对应的主体映射清单
	 */
	private static final Map<EventType, EventType> primaryMap = new HashMap<EventType, EventType>();

	static {
		primaryMap.put(SUBJECT_COMPLEMENT, SUBJECT);
		primaryMap.put(COMPLEMENT, PREDICATE);
		primaryMap.put(OBJECT_COMPLEMENT, OBJECT);
	}

	/**
	 * 几个主体的修饰性成分映射清单
	 */
	private static final Map<EventType, EventType> modifyMap = new HashMap<EventType, EventType>();

	static {
		modifyMap.put(SUBJECT, ATTR_SUBJECT);
		modifyMap.put(PREDICATE, ADVERBIAL);
		modifyMap.put(OBJECT, ATTR_OBJECT);
	}

	@Override
	public String toString() {
		return this.name;
	}

	/**
	 * 用于es搜索时防止分词的名字
	 * 
	 * @return 后跟keyword的属性名称。
	 */
	public String keyWord() {
		return this.name + ".keyword";
	}

	/**
	 * 将名称转换为类型，名称可以是简称，英文名称或者中文名称
	 * 
	 * @param name 给定的需要转换的名称
	 * @return 转换之后的属性，转换失败会返回{@code null}
	 */
	public static EventType get(String name) {
		EventType result = getByShortName(name);
		if (result == null) {
			result = getByEName(name);
		}
		if (result == null) {
			result = getByCName(name);
		}
		return result;
	}

	/**
	 * 将给定的以逗号分隔（全半角不分）的一个或多个内容转换为属性数组
	 * 
	 * @param names 给定的需要转换的字符串
	 * @return 属性数组，如果包含有无法识别的属性，则返回{@code null}
	 */
	public static EventType[] gets(String names) {
		return null;
	}

	/**
	 * 将字符串的属性名称转化为属性对象
	 * 
	 * @param shortName 属性名称
	 * @return 属性对象，如果没有对应属性，则返回{@code null}
	 */
	public static EventType getByShortName(String shortName) {
		return null;
	}

	/**
	 * 将中文名称转换为属性
	 * 
	 * @param cName 中文名称
	 * @return 属性对象，如果没有对应属性，则返回{@code null}
	 */
	public static EventType getByCName(String cName) {
		return null;
	}

	/**
	 * 将英文名称转换为属性
	 * 
	 * @param eName 英文名称
	 * @return 属性对象，如果没有对应属性，则返回{@code null}
	 */
	public static EventType getByEName(String eName) {
		return null;
	}

	/**
	 * 根据给定数字代码，获取对应的属性清单
	 * 
	 * @param code 给定的数字代码
	 * @return 属性清单，如果没有找到相关属性，则返回{@code null}
	 */
	public static List<EventType> get(int code) {
		if (code == 0) {
			return null;
		}
		List<EventType> result = new ArrayList<EventType>();
		return RobotUtils.isNotBlank(result) ? result : null;
	}

	/**
	 * 按照先后顺序组装属性清单
	 * 
	 * @return 属性清单
	 */
	private static final List<EventType> typeOrderList() {
		List<EventType> list = Arrays.asList(EventType.values());
		return list;
	}

	private static final String[] typeKeywords() {
		String[] result = new String[orderedTypeList.size()];
		for (int i = 0; i < orderedTypeList.size(); i++) {
			result[i] = orderedTypeList.get(i).keyWord();
		}
		return result;
	}

	/**
	 * 按照优先级顺序组装属性清单
	 * 
	 * @return 属性清单
	 */
	private static final List<EventType> typePriorityList() {
		List<EventType> list = Arrays.asList(EventType.values());
		return list;
	}

	/**
	 * 检查给定属性是否是时间属性
	 * 
	 * @param property 给定的要检查的属性
	 * @return 如果是，则返回{@code true}, 其它返回{@code false}
	 */
	public static boolean isWhen(EventType property) {
		return WHEN == property;
	}

	/**
	 * 检查给定属性是否是时间属性
	 * 
	 * @param property 给定的要检查的属性
	 * @return 如果是，则返回{@code true}, 其它返回{@code false}
	 */
	public static boolean isWhen(String property) {
		return isWhen(getByShortName(property));
	}

	/**
	 * 检查给定属性是否是主语定语属性
	 * 
	 * @param property 给定的要检查的属性
	 * @return 如果是，则返回{@code true}, 其它返回{@code false}
	 */
	public static boolean isAttrSubject(EventType property) {
		return ATTR_SUBJECT == property;
	}

	/**
	 * 检查给定属性是否是主语定语属性
	 * 
	 * @param property 给定的要检查的属性
	 * @return 如果是，则返回{@code true}, 其它返回{@code false}
	 */
	public static boolean isAttrSubject(String property) {
		return isAttrSubject(getByShortName(property));
	}

	/**
	 * 检查给定属性是否是主语属性
	 * 
	 * @param property 给定的要检查的属性
	 * @return 如果是，则返回{@code true}, 其它返回{@code false}
	 */
	public static boolean isSubject(EventType property) {
		return SUBJECT == property;
	}

	/**
	 * 检查给定属性是否是主语属性
	 * 
	 * @param property 给定的要检查的属性
	 * @return 如果是，则返回{@code true}, 其它返回{@code false}
	 */
	public static boolean isSubject(String property) {
		return isSubject(getByShortName(property));
	}

	/**
	 * 检查给定属性是否是状语属性
	 * 
	 * @param property 给定的要检查的属性
	 * @return 如果是，则返回{@code true}, 其它返回{@code false}
	 */
	public static boolean isAdverbial(EventType property) {
		return ADVERBIAL == property;
	}

	/**
	 * 检查给定属性是否是状语属性
	 * 
	 * @param property 给定的要检查的属性
	 * @return 如果是，则返回{@code true}, 其它返回{@code false}
	 */
	public static boolean isAdverbial(String property) {
		return isAdverbial(getByShortName(property));
	}

	/**
	 * 检查给定属性是否是谓语属性
	 * 
	 * @param property 给定属性
	 * @return 如果是，则返回{@code true}, 其它返回{@code false}
	 */
	public static boolean isPredicate(EventType property) {
		return PREDICATE == property;
	}

	/**
	 * 检查给定属性是否是谓语属性
	 * 
	 * @param property 给定属性
	 * @return 如果是，则返回{@code true}, 其它返回{@code false}
	 */
	public static boolean isPredicate(String property) {
		return isPredicate(getByShortName(property));
	}

	/**
	 * 检查给定属性是否是补语属性
	 * 
	 * @param property 给定属性
	 * @return 如果是，则返回{@code true}, 其它返回{@code false}
	 */
	public static boolean isComplement(EventType property) {
		return COMPLEMENT == property;
	}

	/**
	 * 检查给定属性是否是补语属性
	 * 
	 * @param property 给定属性
	 * @return 如果是，则返回{@code true}, 其它返回{@code false}
	 */
	public static boolean isComplement(String property) {
		return isComplement(getByShortName(property));
	}

	/**
	 * 检查给定属性是否是宾语定语属性
	 * 
	 * @param property 给定的要检查的属性
	 * @return 如果是，则返回{@code true}, 其它返回{@code false}
	 */
	public static boolean isAttrObject(EventType property) {
		return ATTR_OBJECT == property;
	}

	/**
	 * 检查给定属性是否是宾语定语属性
	 * 
	 * @param property 给定的要检查的属性
	 * @return 如果是，则返回{@code true}, 其它返回{@code false}
	 */
	public static boolean isAttrObject(String property) {
		return isAttrObject(getByShortName(property));
	}

	/**
	 * 检查给定属性是否是宾语属性
	 * 
	 * @param property 给定的要检查的属性
	 * @return 如果是，则返回{@code true}, 其它返回{@code false}
	 */
	public static boolean isObject(EventType property) {
		return OBJECT == property;
	}

	/**
	 * 检查给定属性是否是宾语属性
	 * 
	 * @param property 给定的要检查的属性
	 * @return 如果是，则返回{@code true}, 其它返回{@code false}
	 */
	public static boolean isObject(String property) {
		return isObject(getByShortName(property));
	}

	/**
	 * 检查给定属性是否是可忽略属性
	 * 
	 * @param property 给定的要检查的属性
	 * @return 如果是，则返回{@code true}, 其它返回{@code false}
	 */
	public static boolean isIgnore(EventType property) {
		return IGNORE == property;
	}

	/**
	 * 检查给定属性是否是可忽略属性
	 * 
	 * @param property 给定的要检查的属性
	 * @return 如果是，则返回{@code true}, 其它返回{@code false}
	 */
	public static boolean isIgnore(String property) {
		return isIgnore(getByShortName(property));
	}

	/**
	 * 检查给定属性是否是未知属性
	 * 
	 * @param property 给定的要检查的属性
	 * @return 如果是，则返回{@code true}, 其它返回{@code false}
	 */
	public static boolean isUnknown(EventType property) {
		return UNKNOWN == property;
	}

	/**
	 * 检查给定属性是否是未知属性
	 * 
	 * @param property 给定的要检查的属性
	 * @return 如果是，则返回{@code true}, 其它返回{@code false}
	 */
	public static boolean isUnknown(String property) {
		return isUnknown(getByShortName(property));
	}

	/**
	 * 检查是否是有效的属性名称
	 * 
	 * @param property 给定的需要检查的内容
	 * @return {@code true}代表给定的属性名称有效，{@code false}代表其它情况
	 */
	public static boolean isValidPropertyName(String property) {
		return EventType.getByShortName(property) != null;
	}

	/**
	 * 获取属性的英文名称
	 * 
	 * @return 属性的英文名称
	 */
	public String eName() {
		return this.eName;
	}

	/**
	 * 获取属性名称的中文名称
	 * 
	 * @return 属性的中文名称
	 */
	public String cName() {
		return this.cName;
	}

	/**
	 * 获取属性对应的序号，其数值越小，排序优先级越高
	 * 
	 * @return 属性序号
	 */
	public int orderId() {
		return this.orderId;
	}

	/**
	 * 如果存在的话，获取当前属性的上一个属性
	 * 
	 * @return 属性, 如果不存在，则返回{@code null}
	 */
	public EventType prev() {
		int orderId = this.orderId();
		orderId--;
		if (orderId >= 0) {
			return orderedTypeList.get(orderId);
		}
		return null;
	}

	/**
	 * 如果存在的话，获取当前属性的下一个属性
	 * 
	 * @return 属性，如果不存在， 则返回{@code null}
	 */
	public EventType next() {
		int orderId = this.orderId();
		orderId++;
		if (orderId < orderedTypeList.size()) {
			return orderedTypeList.get(orderId);
		}
		return null;
	}

	/**
	 * 获取属性的优先级id，其数值越小，优先级越高
	 * 
	 * @return 属性优先级id
	 */
	public int priorityId() {
		return this.priorityId;
	}

	/**
	 * @return 数字代码，可以用数字代表0个或多个类型
	 */
	public int code() {
		return this.code;
	}

	/**
	 * 判断给定的属性是否是最高优先级属性
	 * 
	 * @param property 给定的需要判断的属性
	 * @return {@code true}是最高优先级属性，{@code false}表示其它情况
	 */
	public static boolean isFirstPropertyByPriority(EventType property) {
		if (property == null) {
			return false;
		}
		return property.priorityId <= getFirstPropertyByPriority().priorityId;
	}

	/**
	 * 获取优先级最高的属性
	 * 
	 * @return 属性
	 */
	public static EventType getFirstPropertyByPriority() {
		return typePriorityList.get(0);
	}

	/**
	 * 从给定的属性清单中获取优先级最高的属性
	 * 
	 * @param list 给定的属性清单
	 * @return 优先级最高的属性，如果清单内容为空，则返回{@code null}
	 */
	public static EventType getFirstPropertyByPriority(List<EventType> list) {
		if (RobotUtils.isNotBlank(list)) {
			List<EventType> _list = new ArrayList<EventType>(list);
			return _list.get(0);
		}
		return null;
	}

	/**
	 * 将简写内容清单转换为属性清单
	 * 
	 * @param list 有属性简写的内容清单
	 * @return 转换之后的属性清单
	 * @throws RuntimeException 当出现无法识别为属性的内容时，会抛出运行时异常
	 */
	public static List<EventType> transfor(List<String> list) {
		if (RobotUtils.isNotBlank(list)) {
			List<EventType> result = new ArrayList<EventType>();
			for (String item : list) {
				EventType type = EventType.get(item);
				if (type == null) {
					return null;
				}
				result.add(type);
			}
			return RobotUtils.isNotBlank(result) ? result : null;
		}
		return null;
	}

	/**
	 * 获取代表一个或多个属性的数字代码
	 * 
	 * @param eventTypes 一个或多个属性
	 * @return 代表一个或多个属性的数字代码，如果没有给定属性，则返回0
	 */
	public static int get(EventType... eventTypes) {
		return get(RobotUtils.asList(eventTypes));
	}

	/**
	 * 获取代表一个或多个属性的数字代码
	 * 
	 * @param eventTypes 一个或多个属性
	 * @return 代表一个或多个属性的数字代码，如果没有给定属性，则返回0
	 */
	public static int get(Collection<EventType> eventTypes) {
		int code = 0x0;
		if (RobotUtils.isBlank(eventTypes)) {
			return code;
		}
		for (EventType eventType : eventTypes) {
			code |= eventType.code();
		}
		return code;
	}

	/**
	 * 按照属性序号进行排序
	 * 
	 * @param types 给定的需要排序的属性清单
	 * @return 排序之后的属性清单
	 */
	public static List<EventType> order(List<EventType> types) {
		return sort(types, true);
	}

	/**
	 * 按照属性优先级进行排序
	 * 
	 * @param types 给定的需要排序的属性清单
	 * @return 排序之后的属性清单
	 */
	public static List<EventType> priority(List<EventType> types) {
		return sort(types, false);
	}

	/**
	 * 根据顺序或者优先级排序
	 * 
	 * @param types 给定的需要排序的属性清单
	 * @param order {@code true}表示需要按序号排序，{@code false}表示需要按优先级排序
	 * @return 排序之后的属性清单
	 */
	private static List<EventType> sort(List<EventType> types, boolean order) {
		if (RobotUtils.isNotBlank(types)) {
		}
		return types;
	}

	/**
	 * 检查给定属性是否是主属性，所谓的主属性是主语、谓语或者宾语其中之一。
	 * 
	 * @param eventType 要检查的目标属性
	 * @return {@code true}表示是主属性，{@code false}表示其它情况
	 */
	public static boolean isPrimaryType(EventType eventType) {
		return eventType != null && primaryTypeList.contains(eventType);
	}

	/**
	 * 检查给定属性是否是主属性，所谓的主属性是主语、谓语或者宾语其中之一。
	 * 
	 * @return {@code true}表示是主属性，{@code false}表示其它情况
	 */
	public boolean isPrimaryType() {
		return primaryTypeList.contains(this);
	}

	/**
	 * 检查给定属性是否是修饰性属性，所谓的修饰性属性是主语定语、状语或者宾语定语其中之一。
	 * 
	 * @param eventType 要检查的目标属性
	 * @return {@code true}表示是修饰性属性，{@code false}表示其它情况
	 */
	public static boolean isModifyType(EventType eventType) {
		return eventType != null && modifyTypeList.contains(eventType);
	}

	/**
	 * 检查给定属性是否是修饰性属性，所谓的修饰性属性是主语定语、状语或者宾语定语其中之一。
	 * 
	 * @return {@code true}表示是修饰性属性，{@code false}表示其它情况
	 */
	public boolean isModifyType() {
		return modifyTypeList.contains(this);
	}

	/**
	 * 检查给定属性是否是补语属性，所谓的补语属性是主语后补语、补语或者宾语后补语其中之一。
	 * 
	 * @param eventType 要检查的目标属性
	 * @return {@code true}表示是补语属性，{@code false}表示其它情况
	 */
	public static boolean isComplementType(EventType eventType) {
		return eventType != null && complementTypeList.contains(eventType);
	}

	/**
	 * 检查给定属性是否是补语属性，所谓的补语属性是主语后补语、补语或者宾语后补语其中之一。
	 * 
	 * @return {@code true}表示是补语属性，{@code false}表示其它情况
	 */
	public boolean isComplementType() {
		return complementTypeList.contains(this);
	}

	/**
	 * 获取其所修饰的主体成分，
	 * 
	 * @return 当前属性所对应的主体成分，如果当前不是补语成分，则会返回{@code null}
	 */
	public EventType getPrimaryType() {
		return this.isComplementType() ? primaryMap.get(this) : null;
	}

	/**
	 * 获取当亲属性所对应的修饰性成分
	 * 
	 * @return 当前属性所对应的修饰性属性，如果当前属性不是主体，则返回{@code null}
	 */
	public EventType getModifyType() {
		return this.isPrimaryType() ? modifyMap.get(this) : null;
	}
}
