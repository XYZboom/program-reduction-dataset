package com.chwod.robot.context.enumeration;

import java.util.ArrayList;
import java.util.Arrays;
import java.util.Collection;
import java.util.HashMap;
import java.util.HashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;

import com.chwod.robot.util.Language;
import com.chwod.robot.util.Robot;
import com.chwod.robot.util.RobotUtils;

/**
 * 和单词词性相关的常量定义
 * 
 * @author liuxun
 *
 */
public enum WordType {

	/**
	 * 形容词
	 */
	ADJECTIVE(Language.ADJECTIVE, Robot.ADJECTIVE, Robot.A),

	/**
	 * 形语素（形容词语素）
	 */
	ADJECTIVE_ELEMENT(Language.ADJECTIVE_ELEMENT, Robot.ADJECTIVE_ELEMENT, Robot.AG),

	/**
	 * 副形词
	 */
	ADJECTIVE_ADVERB(Language.ADJECTIVE_ADVERB, Robot.ADJECTIVE_ADVERB, Robot.AD),

	/**
	 * 名形词
	 */
	ADJECTIVE_NOUN(Language.ADJECTIVE_NOUN, Robot.ADJECTIVE_NOUN, Robot.AN),

	/**
	 * 区别词
	 */
	DISTINGUISHING_WORD(Language.DISTINGUISHING_WORD, Robot.DISTINGUISHING_WORD, Robot.B),

	/**
	 * 连词
	 */
	CONJUNCTION(Language.CONJUNCTION, Robot.CONJUNCTION, Robot.C),

	/**
	 * 副词
	 */
	ADVERB(Language.ADVERB, Robot.ADVERB, Robot.D),

	/**
	 * 副语素(副词性语素)
	 */
	ADVERBIAL_MORPHEME(Language.ADVERBIAL_MORPHEME, Robot.ADVERBIAL_MORPHEME, Robot.DG),

	/**
	 * 叹词
	 */
	INTERJECTION(Language.INTERJECTION, Robot.INTERJECTION, Robot.E),

	/**
	 * 英文
	 */
	ENGLISH(Language.ENGLISH, Robot.ENGLISH, Robot.ENG),

	/**
	 * 方位词
	 */
	LOCATION_WORD(Language.LOCATION_WORD, Robot.LOCATION_WORD, Robot.F),

	/**
	 * 语素
	 */
	MORPHEME(Language.MORPHEME, Robot.MORPHEME, Robot.G),

	/**
	 * 前接成分
	 */
	HEAD_ENCLITIC(Language.HEAD_ENCLITIC, Robot.HEAD_ENCLITIC, Robot.H),

	/**
	 * 成语
	 */
	IDIOM(Language.IDIOM, Robot.IDIOM, Robot.I),

	/**
	 * 简称略语
	 */
	ABBREVIATION(Language.ABBREVIATION, Robot.ABBREVIATION, Robot.J),

	/**
	 * 后接成分
	 */
	END_ENCLITIC(Language.END_ENCLITIC, Robot.END_ENCLITIC, Robot.K),

	/**
	 * 惯用语
	 */
	LOCUTION(Language.LOCUTION, Robot.LOCUTION, Robot.L),

	/**
	 * 数词
	 */
	NUMERAL(Language.NUMERAL, Robot.NUMERAL, Robot.M),

	/**
	 * 名词
	 */
	NOUN(Language.NOUN, Robot.NOUN, Robot.N),

	/**
	 * 名词语素
	 */
	NOMINAL_MORPHEME(Language.NOMINAL_MORPHEME, Robot.NOMINAL_MORPHEME, Robot.NG),

	/**
	 * 人名
	 */
	NAME(Language.NAME, Robot.NAME, Robot.NR),

	/**
	 * 地名
	 */
	PLACE_NAME(Language.PLACE_NAME, Robot.PLACE_NAME, Robot.NS),

	/**
	 * 机构团体
	 */
	GROUP_NAME(Language.GROUP_NAME, Robot.GROUP_NAME, Robot.NT),

	/**
	 * 专有名词
	 */
	PROPER_NOUN(Language.PROPER_NOUN, Robot.PROPER_NOUN, Robot.NZ),

	/**
	 * 拟声词
	 */
	ONOMATOPOEIA(Language.ONOMATOPOEIA, Robot.ONOMATOPOEIA, Robot.O),

	/**
	 * 介词
	 */
	PREPOSITION(Language.PREPOSITION, Robot.PREPOSITION, Robot.P),

	/**
	 * 量词
	 */
	QUANTIFIER(Language.QUANTIFIER, Robot.QUANTIFIER, Robot.Q),

	/**
	 * 代词
	 */
	PRONOUN(Language.PRONOUN, Robot.PRONOUN, Robot.R),

	/**
	 * 处所词
	 */
	PLACE_WORD(Language.PLACE_WORD, Robot.PLACE_WORD, Robot.S),

	/**
	 * 时间词
	 */
	TIME_WORD(Language.TIME_WORD, Robot.TIME_WORD, Robot.T),

	/**
	 * 时间语素词
	 */
	TIME_MORPHEME(Language.TIME_MORPHEME, Robot.TIME_MORPHEME, Robot.TG),

	/**
	 * 助词
	 */
	AUXILIARY(Language.AUXILIARY, Robot.AUXILIARY, Robot.U),

	/**
	 * 结构助词
	 */
	STRUCTURAL_AUXILIARY(Language.STRUCTURAL_AUXILIARY, Robot.STRUCTURAL_AUXILIARY, Robot.UJ),

	/**
	 * 动词
	 */
	VERB(Language.VERB, Robot.VERB, Robot.V),

	/**
	 * 副动词
	 */
	COVERB(Language.COVERB, Robot.COVERB, Robot.VD),

	/**
	 * 动词语素
	 */
	VERB_MORPHEME(Language.VERB_MORPHEME, Robot.VERB_MORPHEME, Robot.VG),

	/**
	 * 动名词
	 */
	VERB_NOUN(Language.VERB_NOUN, Robot.VERB_NOUN, Robot.VN),

	/**
	 * 标点符号
	 */
	PUNCTUATION(Language.PUNCTUATION, Robot.PUNCTUATION, Robot.W),

	/**
	 * 非语素字
	 */
	NON_MORPHEME_WORD(Language.NON_MORPHEME_WORD, Robot.NON_MORPHEME_WORD, Robot.X),

	/**
	 * 语气词
	 */
	STATEMENT_WORD(Language.STATEMENT_WORD, Robot.STATEMENT_WORD, Robot.Y),

	/**
	 * 状态词
	 */
	STATE_WORD(Language.STATE_WORD, Robot.STATE_WORD, Robot.Z),

	/**
	 * 未知词
	 */
	UNKNOWN_WORD(Language.UNKNOWN_WORD, Robot.UNKNOWN_WORD, Robot.UN);

	/**
	 * 中文名字
	 */
	private String cName;

	/**
	 * 英文名字
	 */
	private String eName;

	/**
	 * 英文简写
	 */
	private String shortName;

	/**
	 * 形容词集合
	 */
	public static List<WordType> adjectives = Arrays.asList(ADJECTIVE, ADJECTIVE_ADVERB, ADJECTIVE_NOUN);

	/**
	 * 名词集合
	 */
	public static List<WordType> nouns = Arrays.asList(NOUN, NAME, PLACE_NAME, GROUP_NAME, PROPER_NOUN, VERB_NOUN,
			ADJECTIVE_NOUN, ABBREVIATION);

	/**
	 * 动词集合
	 */
	public static List<WordType> verbs = Arrays.asList(VERB, VERB_NOUN);

	/**
	 * 助词集合
	 */
	public static List<WordType> auxiliaries = Arrays.asList(AUXILIARY, STRUCTURAL_AUXILIARY);

	/**
	 * 按照先后排序的所有词性的清单
	 */
	public static List<WordType> typeOrderList = Arrays.asList(WordType.values());

	private static Map<String, WordType> cNameMap = cNameMap();

	private static Map<String, WordType> eNameMap = eNameMap();

	private static Map<String, WordType> shortNameMap = shortNameMap();

	private WordType(String cName, String eName, String shortName) {
		this.cName = cName;
		this.eName = eName;
		this.shortName = shortName;
	}

	/**
	 * @return 中文名称
	 */
	public String cName() {
		return this.cName;
	}

	/**
	 * @return 英文名称
	 */
	public String eName() {
		return this.eName;
	}

	/**
	 * @return 简称
	 */
	public String shortName() {
		return this.shortName;
	}

	/**
	 * 获取其基础类型，可能有一个以上的基础类型
	 * 
	 * @return 如果不存在基础类型，或者其本身就是基础类型，则返回{@code null}
	 */
	public Collection<WordType> basicTypes() {
		Collection<WordType> basicTypes = new ArrayList<WordType>();
		if (adjectives.contains(this))
			basicTypes.add(ADJECTIVE);
		if (nouns.contains(this))
			basicTypes.add(NOUN);
		if (verbs.contains(this))
			basicTypes.add(VERB);
		if (auxiliaries.contains(this))
			basicTypes.add(AUXILIARY);
		if (basicTypes.contains(this))
			basicTypes.remove(this);
		return RobotUtils.isNotBlank(basicTypes) ? basicTypes : null;
	}

	/**
	 * 所有词性的中文清单
	 * 
	 * @return 中文清单
	 */
	public static List<String> allCNameList() {
		List<String> result = new ArrayList<String>();
		for (WordType type : WordType.values()) {
			result.add(type.cName());
		}
		return result;
	}

	/**
	 * 根据词性的中文名、英文名或者简称获取其对应类型
	 * 
	 * @param name 给定的需要判断的内容
	 * @return 与给定内容相匹配的词性，如果没有找到则返回{@code null}
	 */
	public static WordType get(String name) {
		WordType result = getByCName(name);
		result = result != null ? result : getByEName(name);
		result = result != null ? result : getByShortName(name);
		return result;
	}

	/**
	 * 根据中文名称获取对应词性
	 * 
	 * @param cName 给定的中文名称
	 * @return 词性，如果没有找到则返回{@code null}
	 */
	public static WordType getByCName(String cName) {
		return  null;
	}

	/**
	 * 根据英文名称获取对应词性
	 * 
	 * @param eName 给定的英文名称
	 * @return 词性，如果没有找到则返回{@code null}
	 */
	public static WordType getByEName(String eName) {
		return  null;
	}

	/**
	 * 根据简称获取词性
	 * 
	 * @param shortName 给定的简称
	 * @return 词性，如果没有找到则返回{@code null}
	 */
	public static WordType getByShortName(String shortName) {
		return null;
	}

	/**
	 * 在当前清单内添加该清单内每一个元素的基础词性
	 * 
	 * @param wordTypes 需要添加基础词性的清单
	 * @return {@code true}表示有内容添加，{@code false}原来的清单没有改变
	 */
	public static boolean addBasicWordType(final Collection<WordType> wordTypes) {
		if (RobotUtils.isNotBlank(wordTypes)) {
			Set<WordType> basicTypes = new HashSet<WordType>();
			if (RobotUtils.isNotBlank(basicTypes)) {
				return wordTypes.addAll(basicTypes);
			}
		}
		return false;
	}

	/**
	 * 将给定的词性清单按照先后顺序串联起来，中间使用短横线（-）隔离。给定的词性清单即使内部排序不一致，只要内容相同，总能得到一致的转换结果。
	 * 
	 * @param wordTypeList 给定的词性清单
	 * @return 代表所有词性清单的字符串，如果给定的词性内容为空，则返回{@code null}
	 */
	public static String get(final List<WordType> wordTypeList) {
		if (RobotUtils.isNotBlank(wordTypeList)) {
			List<WordType> list = RobotUtils.filter(wordTypeList);
			if (RobotUtils.isBlank(list)) {
				return null;
			}
			WordType[] wordTypes = list.toArray(new WordType[] {});
			Arrays.sort(wordTypes);
			String[] words = new String[wordTypes.length];
			for (int i = 0; i < wordTypes.length; i++) {
				words[i] = wordTypes[i].shortName();
			}
			return String.join("-", words);
		}
		return null;
	}

	/**
	 * 初始化词性和中文名称之间的映射关系
	 */
	private static Map<String, WordType> cNameMap() {
		Map<String, WordType> map = new HashMap<String, WordType>();
		return map;
	}

	/**
	 * 初始化英文名称和词性的映射关系
	 */
	private static Map<String, WordType> eNameMap() {
		Map<String, WordType> map = new HashMap<String, WordType>();
		return map;
	}

	/**
	 * 初始化词性和简称之间的映射关系
	 */
	private static Map<String, WordType> shortNameMap() {
		Map<String, WordType> map = new HashMap<String, WordType>();
		return map;
	}

	@Override
	public String toString() {
		return this.cName();
	}
}
