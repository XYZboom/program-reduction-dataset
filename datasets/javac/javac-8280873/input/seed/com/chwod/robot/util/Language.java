package com.chwod.robot.util;

import java.util.Arrays;
import java.util.List;

/**
 * 基础语言，在无法确定，或其意义无法定义，又比较常用时，暂时不做处理，直接使用
 * 
 * @future 在未来可能的情况下，这些语言会逐步的消失
 * 
 * @author liuxun
 *
 */
public class Language {
	public static final String WHAT = "什么", //
			IS = "是", //
			NO = "不是", //
			HAVE = "有", //
			CONTAINS = "包含", //
			I_DO_NOT_KNOWN = "不知道", //
			IKNOWN = "我知道了", //
			OK = "OK", //
			PASSIVE = "被", //
			AT = "在", //
			OF = "的", //
			CONTAIN = "包含", //
			INCLUDE = "包括", //
			UNIT = "单位", //
			UnitNoun = "单位名词", //
			IndefiniteNumeral = "非确定性", //
			DIGITAL = "数字", //
			FIGER = "指", //
			DIRECTION = "方向", //
			METERING = "计量", //
			PREFIX = "词头", //
			DEMONSTRATIVE = "指示", //

			affirmativeWord = "肯定词", //
			negativeWord = "否定词", //

			INTERPRETATION = "释义", //
			RELATION = "关系", //
			/**
			 * 释义关系
			 */
			interpretationRelation = INTERPRETATION + RELATION, //
			PROPERTY = "属性", //
			/**
			 * 属性关系
			 */
			propertyRelation = PROPERTY + RELATION, //
			MODIFICATION = "修饰", //
			/**
			 * 修饰关系
			 */
			modificationRelation = MODIFICATION + RELATION, //
			INITIATIVE = "主动", //
			/**
			 * 主动关系
			 */
			initiativeRelation = INITIATIVE + RELATION, //
			VO = "动宾", //
			/**
			 * 动宾关系
			 */
			voRelation = VO + RELATION, //
			SPO = "主谓宾", //
			/**
			 * 主谓宾关系
			 */
			spoRelation = SPO + RELATION, //
			SO = "主宾", //
			/**
			 * 主宾关系
			 */
			soRelation = SO + RELATION, //
			EQUIVALENT = "等同", //
			/**
			 * 等同关系
			 */
			equivalentRelation = EQUIVALENT + RELATION, //
			SAMELEVEL = "同级", //
			/**
			 * 同级关系
			 */
			samelevelRelation = SAMELEVEL + RELATION, //

			ADJECTIVE = "形容词", //
			ADJECTIVE_ELEMENT = "形语素", //
			ADJECTIVE_ADVERB = "副形词", //
			ADJECTIVE_NOUN = "名形词", //
			DISTINGUISHING_WORD = "区别词", //
			CONJUNCTION = "连词", //
			ADVERBIAL_MORPHEME = "副语素", //
			ADVERB = "副词", //
			INTERJECTION = "叹词", //
			ENGLISH = "英文", //
			LOCATION_WORD = "方位词", //
			MORPHEME = "语素", //
			HEAD_ENCLITIC = "前接成分", //
			IDIOM = "成语", //
			ABBREVIATION = "简称略语", //
			END_ENCLITIC = "后接成分", //
			LOCUTION = "惯用语", //
			NUMERAL = "数词", //
			NOUN = "名词", //
			NOMINAL_MORPHEME = "名词语素", //
			NAME = "人名", //
			PLACE_NAME = "地名", //
			GROUP_NAME = "机构团体", //
			PROPER_NOUN = "专有名词", //
			ONOMATOPOEIA = "拟声词", //
			PREPOSITION = "介词", //
			QUANTIFIER = "量词", //
			PRONOUN = "代词", //
			PLACE_WORD = "处所词", //
			TIME_WORD = "时间词", //
			TIME_MORPHEME = "时语素", //
			AUXILIARY = "助词", //
			STRUCTURAL_AUXILIARY = "结构助词", //
			VERB = "动词", //
			COVERB = "副动词", //
			VERB_MORPHEME = "动词语素", //
			VERB_NOUN = "动名词", //
			PUNCTUATION = "标点符号", //
			NON_MORPHEME_WORD = "非语素字", //
			STATEMENT_WORD = "语气词", //
			STATE_WORD = "状态词", //
			UNKNOWN_WORD = "未知词", //

			PrefaceWord = "序词", //
			OrdinalWord = "序数词", //

			WHEN = "时间", //
			ATTR_SUBJECT = "主语定语", //
			SUBJECT = "主语", //
			SUBJECT_COMPLEMENT = "主语后补语", //
			ADVERBIAL = "状语", //
			PREDICATE = "谓语", //
			COMPLEMENT = "补语", //
			ATTR_OBJECT = "宾语定语", //
			OBJECT = "宾语", //
			OBJECT_COMPLEMENT = "宾语后补语", //
			IGNORE = "忽略内容", //
			UNKNOWN = "未知内容", //

			COMMA_FULL_ANGLE = "逗号(全角)", //
			COMMA_HALF_ANGLE = "逗号(半角)", //
			SINGLE_QUOTATION_MASK = "单引号", //
			EXCLAMATORY_MARK_FULL_ANGLE = "叹号(全角)", //
			EXCLAMATORY_MARK_HALF_ANGLE = "叹号(半角)", //
			QUESTION_MARK_FULL_ANGLE = "问号(全角)", //
			QUESTION_MARK_HALF_ANGLE = "问号(半角)", //
			FULL_STOP_FULL_ANGLE = "句号(全角)", //
			FULL_STOP_HALF_ANGLE = "句号(半角)", //
			SEMICOLON_FULL_ANGLE = "分号(全角)", //
			SEMICOLON_HALF_ANGLE = "分号(半角)", //
			COLON_FULL_ANGLE = "冒号(全角)", //
			COLON_HALF_ANGLE = "冒号(半角)", //
			DUNHAO = "顿号", //
			QUOTE_LEFT_FULL_ANGLE = "左双引号(全角)", //
			QUOTE_RIGHT_FULL_ANGLE = "右双引号(全角)", //
			QUOTE_HALF_ANGLE = "双引号(半角)", //
			BOOKFLAG_LEFT_FULL_ANGLE = "左书名号(全角)", //
			BOOKFLAG_RIGHT_FULL_ANGLE = "右书名号(全角)", //
			BRACKETS_LEFT_FULL_ANGLE = "左小括号(全角)", //
			BRACKETS_RIGHT_FULL_ANGLE = "右小括号(全角)", //
			BRACKETS_LEFT_HALF_ANGLE = "左小括号(半角)", //
			BRACKETS_RIGHT_HALF_ANGLE = "右小括号(半角)", //
			SQUARE_BRACKETS_LEFT_FULL_ANGLE = "左方括号(全角)", //
			SQUARE_BRACKETS_RIGHT_FULL_ANGLE = "右方括号(全角)", //
			SQUARE_BRACKETS_LEFT_HALF_ANGLE = "左方括号(半角)", //
			SQUARE_BRACKETS_RIGHT_HALF_ANGLE = "右方括号(半角)", //
			CURLY_BRACES_LEFT_FULL_ANGLE = "左大括号(全角)", //
			CURLY_BRACES_RIGHT_FULL_ANGLE = "右大括号(全角)", //
			CURLY_BRACES_LEFT_HALF_ANGLE = "左大（花）括号(半角)", //
			CURLY_BRACES_RIGHT_HALF_ANGLE = "右大（花）括号(半角)";//

	/**
	 * 表示是的意思的集合
	 */
	public static final List<String> iss = Arrays.asList(IS, FIGER), //

			/**
			 * 是和不是的集合
			 */
			isno = Arrays.asList(IS, NO), //

			/**
			 * 序词和序数词 - 列表形式
			 */
			ordinalWordList = Arrays.asList(PrefaceWord, OrdinalWord),

			/**
			 * 表示包含意思的集合
			 */
			contains = Arrays.asList(CONTAIN, INCLUDE, HAVE), //

			/**
			 * 序词的词头集合
			 */
			ordinalPrefixWords = Arrays.asList("第", "行");

	/**
	 * 序词和序数词 - 数组形式
	 */
	public static final String[] ordinalWords = ordinalWordList.toArray(new String[] {});
}
