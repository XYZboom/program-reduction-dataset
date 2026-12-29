package com.chwod.robot.context.relation.enumeration;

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
 * 关联关系类型定义。关于关联的相关描述清参考doc->sentence.md中关联部分
 * 
 * @author liuxun
 *
 */
public enum RelationType {
	/**
	 * 释义关联关系：<br/>
	 * 所谓的释义关联关系是指可建立直接关系，符合日常逻辑的内容。由于大部分词语在不断的解释时，最终几乎都会趋于一致， 因此，以最短释义路径为主要判断依据，
	 * 在上下文环境中，以最短释义路径为主要判断依据，同时，相同的释义路径以最多次使用为主要判断依据。比如：
	 * 
	 * <pre>
	 * 北京是中国最大的城市，也是世界上比较大的城市。
	 * </pre>
	 * 
	 * 后半句缺少的主语内容，最有可能的是北京，从而可以排除中国和城市作为主语。
	 * 其中，参照内容是后半句中的“城市”，而可能关联的内容会包括前半句中的“北京、中国、城市”
	 * 
	 */
	INTERPRETATION(Robot.I, Language.interpretationRelation, 0x01),

	/**
	 * 属性关联关系：<br/>
	 * 属性关联是指两个词语之间，其中一个是另外一个词语的属性。或者其中一个是另外一个词语所描述的主体。这种情况下，一般以主体和补语的形式构成。比如：
	 * 
	 * <pre>
	 * 北京地势西北高、东南低。
	 * </pre>
	 * 
	 * 其中地势是北京的一个属性。 <br/>
	 * 不同的主体一般具有不同的属性，比如地势可以是北京的一个属性，但是如果作为苹果的一个属性，就显然不合适。<br/>
	 * 这种关联的形式一般是用属性来描述主体的一部分功能、特征或某方面的内容。在上下文环境中，对主体的地位影响较弱。大部分情况下，整个上下文环境的重点还在主体上。<br/>
	 * 属性关联中作为属性的内容（上述事例中：地势）在日常交流对话中，以作为属性使用为主，一般不作为主体存在。
	 */
	PROPERTY(Robot.P, Language.propertyRelation, 0x02),

	/**
	 * 修饰性关联关系：<br/>
	 * 修饰性关联是指一个词语限定某个主体的范围、类别或规格等。使主体所表达的意义更加精确。通常情况下，仅仅是主体可能并不具有确定性。此时使用修饰性内容会使其意义更加准确。举例：
	 * 
	 * <pre>
	 * 红色的苹果象征着和平
	 * </pre>
	 * 
	 * 这里的主体是苹果，但是仅仅是苹果不足以表达其本来意义，其主体也不是太精确，此时通过红色描述苹果，会使其意义更加准确。<br/>
	 * 修饰性关联中，修饰性内容（上述事例中：红色）在日常交流对话中，以修饰为主，一般不作为主体存在。
	 */
	MODIFICATION(Robot.M, Language.modificationRelation, 0x04),

	/**
	 * 主动式关联是指其中一个单词用来描述主体单词所表达的动作或行为。通常是主谓结构。比如：
	 * 
	 * <pre>
	 * 北京简称京
	 * </pre>
	 * 
	 * 这里的主体是北京，动作是简称，北京和简称形成主谓结构，两者属于主动式关联。
	 */
	INITIATIVE(Robot.A, Language.initiativeRelation, 0x08),

	/**
	 * 动宾式关联关系：</br>
	 * 是有动词+宾语的形式构成。如果分数大于0，则是适合的匹配，小于0表示不匹配。一般用来验证谓语和宾语是否适合。<br/>
	 * 比如：搬(P)桌子(O)，吃(P)西瓜(O)
	 */
	VO(Robot.VO, Language.voRelation, 0x10),

	/**
	 * 主谓宾结构
	 */
	SPO(Robot.SPO, Language.spoRelation, 0x20),

	/**
	 * 主宾关系
	 */
	SO(Robot.SO, Language.soRelation, 0x40),

	/**
	 * 等同关系
	 */
	EQUIVALENT(Robot.E, Language.equivalentRelation, 0X80),

	/**
	 * 同级关联关系：</br>
	 * 同级关联，地位等同的两个或多个单词之间的关系，比如“北京”和“上海”属于同级关系。同级关系是两个不同的单词有较多数量的有关联关系的单词或句子。比如“北京”和“上海”有相同关联关系的词语几乎差不多，<br/>
	 * 而且数量较多。比如“城市”，“中国”，“直辖市”，“人口众多”，“经济发达”等；
	 */
	SAMELEVEL(Robot.S, Language.samelevelRelation, 0x100);

	/**
	 * 中文名词
	 */
	private String cName;

	/**
	 * 枚举值的简写，一般就是首字母
	 */
	private String shortName;
	/**
	 * 数字代码，可以用数字代表0个或多个类型
	 */
	private int code;

	private static Map<String, RelationType> shortnameMap;
	private static Map<String, RelationType> cNameMap;
	private static final List<RelationType> relationTypeList = Arrays.asList(RelationType.values());

	private RelationType(String shortName, String cName, int code) {
		this.shortName = shortName;
		this.cName = cName;
		this.code = code;
	}

	/**
	 * 获取简写，一般就是首字母
	 * 
	 * @return 关联枚举类型的简写
	 */
	public String shortName() {
		return this.shortName;
	}

	/**
	 * 可用于日志展示。
	 * 
	 * @return 中文名称
	 */
	public String cName() {
		return this.cName;
	}

	/**
	 * @return 数字代码，可以用数字代表0个或多个类型
	 */
	public int code() {
		return this.code;
	}

	/**
	 * 根据简称，或者中文名称名称获取具体的关联关系类型
	 * 
	 * @param name 简称，或者中文名称
	 * @return 关联类型的枚举值，如果没有找到，则返回{@code null}
	 */
	public static RelationType get(String name) {
		RelationType result = getByShortName(name);
		return result != null ? result : getByCName(name);
	}

	/**
	 * 根据简写字母获取对应的枚举值
	 * 
	 * @param shortName 简写
	 * @return 关联类型的枚举值，如果没有找到，则返回{@code null}
	 */
	public static RelationType getByShortName(String shortName) {
		return shortnameMap.get(shortName);
	}

	/**
	 * 根据中文名称获取对应的关联关系枚举值
	 * 
	 * @param cName 中文名称
	 * @return 关联类型的枚举值，如果没有找到，则返回{@code null}
	 */
	public static RelationType getByCName(String cName) {
		return cNameMap.get(cName);
	}

	/**
	 * 根据给定数字代码获取对应的0个或者多个关联属性清单
	 * 
	 * @param code 代码
	 * @return 0个或者多个关联属性清单，如果是0个则返回{@code null}
	 */
	public static List<RelationType> get(int code) {
		return  null;
	}

	/**
	 * 根据词性清单获取其一个代表所有词性清单的数字代码
	 * 
	 * @param relationTypeList 给定的词性清单
	 * @return 数字代码
	 */
	public static int get(RelationType... relationTypeList) {
		return get(RobotUtils.asList(relationTypeList));
	}

	/**
	 * 根据词性清单获取其一个代表所有词性清单的数字代码
	 * 
	 * @param relationTypeList 给定的词性清单
	 * @return 数字代码
	 */
	public static int get(Collection<RelationType> relationTypeList) {
		int code = 0x0;
		if (RobotUtils.isNotBlank(relationTypeList)) {
			for (RelationType relationType : relationTypeList) {
				code |= relationType.code();
			}
		}
		return code;
	}

	/**
	 * 判断给定的类型是否是释义关联类型
	 * 
	 * @param type 给定的需要判断的类型
	 * @return {@code true}表示是释义关联类型，其它情况一律是{@code false}
	 */
	public static boolean isInterpretation(RelationType type) {
		return INTERPRETATION == type;
	}

	/**
	 * 判断给定的类型是否是属性关联类型
	 * 
	 * @param type 给定的需要判断的类型
	 * @return {@code true}表示是属性关联类型，其它情况一律是{@code false}
	 */
	public static boolean isProperty(RelationType type) {
		return PROPERTY == type;
	}

	/**
	 * 判断给定的类型是否是修饰性关联类型
	 * 
	 * @param type 给定的需要判断的类型
	 * @return {@code true}表示是修饰性关联类型，其它情况一律是{@code false}
	 */
	public static boolean isModification(RelationType type) {
		return MODIFICATION == type;
	}

	/**
	 * 判断给定的类型是否是主动式关联类型
	 * 
	 * @param type 给定的需要判断的类型
	 * @return {@code true}表示是主动式关联类型，其它情况一律是{@code false}
	 */
	public static boolean isInitiative(RelationType type) {
		return INITIATIVE == type;
	}

	/**
	 * 判断给定的类型是否是同级关联类型
	 * 
	 * @param type 给定的需要判断的类型
	 * @return {@code true}表示是同级关联类型，其它情况一律是{@code false}
	 */
	public static boolean isSameLevel(RelationType type) {
		return SAMELEVEL == type;
	}

	/**
	 * 判断给定的类型是否是释义关联类型
	 * 
	 * @param type 给定的需要判断的类型的简写
	 * @return {@code true}表示是释义关联类型，其它情况一律是{@code false}
	 */
	public static boolean isInterpretation(String type) {
		return INTERPRETATION == RelationType.get(type);
	}

	/**
	 * 判断给定的类型是否是属性关联类型
	 * 
	 * @param type 给定的需要判断的类型的简写
	 * @return {@code true}表示是属性关联类型，其它情况一律是{@code false}
	 */
	public static boolean isProperty(String type) {
		return PROPERTY == RelationType.get(type);
	}

	/**
	 * 判断给定的类型是否是修饰性关联类型
	 * 
	 * @param type 给定的需要判断的类型的简写
	 * @return {@code true}表示是修饰性关联类型，其它情况一律是{@code false}
	 */
	public static boolean isModification(String type) {
		return MODIFICATION == RelationType.get(type);
	}

	/**
	 * 判断给定的类型是否是主动式关联类型
	 * 
	 * @param type 给定的需要判断的类型的简写
	 * @return {@code true}表示是主动式关联类型，其它情况一律是{@code false}
	 */
	public static boolean isInitiative(String type) {
		return INITIATIVE == RelationType.get(type);
	}

	/**
	 * 判断给定的类型是否是同级关联类型
	 * 
	 * @param type 给定的需要判断的类型的简写
	 * @return {@code true}表示是同级关联类型，其它情况一律是{@code false}
	 */
	public static boolean isSameLevel(String type) {
		return SAMELEVEL == RelationType.get(type);
	}
}