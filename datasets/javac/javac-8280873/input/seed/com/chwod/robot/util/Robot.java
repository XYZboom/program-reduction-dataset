package com.chwod.robot.util;

/**
 * 主要包括系统使用的各种常量定义
 * 
 * @author liuxun
 *
 */
public class Robot {

	public static final String Y = "Y", //
			N = "N", //
			EMPTY = "", //
			SPACE = " ", //
			POINT = ".", //
			HYPHEN = "-", //
			R = "R", //
			L = "L", //
			T = "T", //

			W = "W", //
			AS = "AS", //
			S = "S", //
			SC = "SC", //
			A = "A", //
			P = "P", //
			C = "C", //
			AO = "AO", //
			O = "O", //
			OC = "OC", //
			I = "I", //

			U = "U", //

			VO = "VO", //
			SPO = "SPO", //
			SO = "SO", //

			ADJECTIVE = "ADJECTIVE", //
			ADJECTIVE_ELEMENT = "ADJECTIVE_ELEMENT", //
			AG = "AG", //
			ADJECTIVE_ADVERB = "ADJECTIVE_ADVERB", //
			AD = "AD", //
			ADJECTIVE_NOUN = "ADJECTIVE_NOUN", //
			AN = "AN", //
			DISTINGUISHING_WORD = "DISTINGUISHING_WORD", //
			B = "B", //
			CONJUNCTION = "CONJUNCTION", //
			ADVERB = "ADVERB", //
			ADVERBIAL_MORPHEME = "ADVERBIAL_MORPHEME", //
			DG = "DG", //
			ADVERBIAL = "ADVERBIAL", //
			D = "D", //
			INTERJECTION = "INTERJECTION", //
			E = "E", //
			ENGLISH = "ENGLISH", //
			ENG = "ENG", //
			LOCATION_WORD = "LOCATION_WORD", //
			F = "F", //
			MORPHEME = "MORPHEME", //
			G = "G", //
			HEAD_ENCLITIC = "HEAD_ENCLITIC", //
			H = "H", //
			IDIOM = "IDIOM", //
			ABBREVIATION = "ABBREVIATION", //
			J = "J", //
			END_ENCLITIC = "END_ENCLITIC", //
			K = "K", //
			LOCUTION = "LOCUTION", //
			NUMERAL = "NUMERAL", //
			M = "M", //
			NOUN = "NOUN", //
			NOMINAL_MORPHEME = "NOMINAL_MORPHEME", //
			NG = "NG", //
			NAME = "NAME", //
			NR = "NR", //
			PLACE_NAME = "PLACE_NAME", //
			NS = "NS", //
			GROUP_NAME = "GROUP_NAME", //
			NT = "NT", //
			PROPER_NOUN = "PROPER_NOUN", //
			NZ = "NZ", //
			ONOMATOPOEIA = "ONOMATOPOEIA", //
			PREPOSITION = "PREPOSITION", //
			QUANTIFIER = "QUANTIFIER", //
			Q = "Q", //
			PRONOUN = "PRONOUN", //
			PLACE_WORD = "PLACE_WORD", //
			TIME_WORD = "TIME_WORD", //
			TIME_MORPHEME = "TIME_MORPHEME", //
			TG = "TG", //
			AUXILIARY = "AUXILIARY", //
			STRUCTURAL_AUXILIARY = "STRUCTURAL_AUXILIARY", //
			UJ = "UJ", //
			VERB = "VERB", //
			V = "V", //
			COVERB = "COVERB", //
			VD = "VD", //
			VERB_MORPHEME = "VERB_MORPHEME", //
			VG = "VG", //
			VERB_NOUN = "VERB_NOUN", //
			VN = "VN", //
			PUNCTUATION = "PUNCTUATION", //
			NON_MORPHEME_WORD = "NON_MORPHEME_WORD", //
			X = "X", //
			STATEMENT_WORD = "STATEMENT_WORD", //
			STATE_WORD = "STATE_WORD", //
			Z = "Z", //
			UNKNOWN_WORD = "UNKNOWN_WORD", //
			UN = "UN", //

			WHEN = "WHEN", //
			ATTR_SUBJECT = "ATTR_SUBJECT", //
			SUBJECT = "SUBJECT", //

			SUBJECT_COMPLEMENT = "SUBJECT_COMPLEMENT", //
			PREDICATE = "PREDICATE", //

			COMPLEMENT = "COMPLEMENT", //
			ATTR_OBJECT = "ATTR_OBJECT", //
			OBJECT = "OBJECT", //

			OBJECT_COMPLEMENT = "OBJECT_COMPLEMENT", //
			IGNORE = "IGNORE", //
			UNKNOWN = "UNKNOWN", //

			/** 每一个组件都有一个唯一性名称，这里指定所有组件名称的前缀 */
			ACTION_SERVICE_COMPONENT_PREFIX = "AS::", //

			ACTION_SERVICE_COMPONENT_UNKNOWN = ACTION_SERVICE_COMPONENT_PREFIX + UNKNOWN, //
			GENERAL = "GENERAL", //

			ACTION_SERVICE_COMPONENT_GENERAL = ACTION_SERVICE_COMPONENT_PREFIX + GENERAL, //

			ACTION_SERVICE_CALLS_COUNT = "ACTION_SERVICE_CALLS_COUNT", //

			FULL_SUBJECT_OF_CONTAIN_SENTENCE = "FULL_SUBJECT_OF_CONTAIN_SENTENCE", //

			// robot context
			COUNT = "COUNT", //
			count = "count", //
			score = "score", //
			GLOBAL_CONFIGURATION = "GLOBAL_CONFIGURATION", //

			MAX_PROCESS_DEEP = "MAX_PROCESS_DEEP", //
			EVENT_CONTEXT = "EVENT_CONTEXT", //

			// robot self
			ROBOT_SELF = "ROBOT_SELF", //
			BIRTHDAY_YEAR = "BIRTHDAY_YEAR", //
			BIRTHDAY_MONTH = "BIRTHDAY_MONTH", //

			BIRTHDAY_DAY = "BIRTHDAY_DAY", //

			// http relations
			Accept_Language = "Accept-Language", //
			Referer = "Referer", //
			User_Agent = "User-Agent", //
			status = "status", //

			index = "index", //
			message = "message", //
			result = "result", //
			group = "group", //
			time = "time", //

			MESSAGE_EMPTY = "Why don't you talk?", //
			MESSAGE_MORE = "Please speak a little short(<=1000)", //

			sessionId = "sessionId", //
			sessionId_keyword = "sessionId.keyword", //
			sentenceId = "sentenceId", //

			sentenceId_keyword = "sentenceId.keyword", //
			createTime = "createTime", //

			SESSION_SENTENCE_KEY = "SESSION_SENTENCE_KEY", //

			// columns
			TITLE = "TITLE", //
			VALUE = "VALUE", //
			VAL = "VAL", //
			SEQUENCE = "SEQUENCE", //
			STATUS = "STATUS", //

			DESCRIPTION = "DESCRIPTION", //
			CREATE_TIME = "CREATE_TIME", //
			HISTORY_ID = "HISTORY_ID", //

			SESSION_ID = "SESSION_ID", //
			TALK_WORD = "TALK_WORD", //
			PARSE_WORD = "PARSE_WORD", //

			RESPONSE_WORD = "RESPONSE_WORD", //
			RESPONSE_CODE = "RESPONSE_CODE", //
			REMOTE_ADDR = "REMOTE_ADDR", //

			REMOTE_PORT = "REMOTE_PORT", //
			REMOTE_HOST = "REMOTE_HOST", //
			REMOTE_USER = "REMOTE_USER", //

			REMOTE_LOCALE = "REMOTE_LOCALE", //
			REFERER = "REFERER", //
			USER_AGENT = "USER_AGENT", //

			ACCEPT_LANGUAGE = "ACCEPT_LANGUAGE", //
			ID = "ID", //
			id = "id", //
			id_keyword = "id.keyword", //

			CONFIGURATION_ID = "CONFIGURATION_ID", //
			KNOWLEDGE_ID = "KNOWLEDGE_ID", //
			EXPIRENCE_ID = "EXPIRENCE_ID", //

			EVENT_ID = "EVENT_ID", //
			PROPERTY = "PROPERTY", //
			CONTENT_TYPE = "CONTENT_TYPE", //

			CONTENT_LENGTH = "CONTENT_LENGTH", //
			LOCAL_ADDR = "LOCAL_ADDR", //
			LOCAL_PORT = "LOCAL_PORT", //
			METHOD = "METHOD", //

			PROTOCAL = "PROTOCAL", //
			QUERY_STRING = "QUERY_STRING", //
			REQUEST_URI = "REQUEST_URI", //
			SCHEME = "SCHEME", //

			SERVER_NAME = "SERVER_NAME", //
			SERVER_PORT = "SERVER_PORT", //
			CONTENT = "CONTENT",

			/**
			 * 逗号(全角)
			 */
			COMMA_FULL_ANGLE = "，",

			/**
			 * 逗号(半角)
			 */
			COMMA_HALF_ANGLE = ",",

			/**
			 * 单引号
			 */
			SINGLE_QUOTATION_MASK = "'",

			/**
			 * 叹号(全角)
			 */
			EXCLAMATORY_MARK_FULL_ANGLE = "！",

			/**
			 * 叹号(半角)
			 */
			EXCLAMATORY_MARK_HALF_ANGLE = "!",

			/**
			 * 问号(全角)
			 */
			QUESTION_MARK_FULL_ANGLE = "？",

			/**
			 * 问号(半角)
			 */
			QUESTION_MARK_HALF_ANGLE = "?",

			/**
			 * 句号(全角)
			 */
			FULL_STOP_FULL_ANGLE = "。",

			/**
			 * 句号(半角)
			 */
			FULL_STOP_HALF_ANGLE = ".",

			/**
			 * 分号(全角)
			 */
			SEMICOLON_FULL_ANGLE = "；",

			/**
			 * SEMICOLON_HALF_ANGLE
			 */
			SEMICOLON_HALF_ANGLE = ";",

			/**
			 * 冒号(全角)
			 */
			COLON_FULL_ANGLE = "：",

			/**
			 * 冒号(半角)
			 */
			COLON_HALF_ANGLE = ":",

			/**
			 * 顿号
			 */
			DUNHAO = "、",

			/**
			 * QUOTE_LEFT_FULL_ANGLE
			 */
			QUOTE_LEFT_FULL_ANGLE = "“",

			/**
			 * 右双引号(全角)
			 */
			QUOTE_RIGHT_FULL_ANGLE = "”",

			/**
			 * 双引号(半角)
			 */
			QUOTE_HALF_ANGLE = "\"",

			/**
			 * 左书名号(全角)
			 */
			BOOKFLAG_LEFT_FULL_ANGLE = "《",

			/**
			 * 右书名号(全角)
			 */
			BOOKFLAG_RIGHT_FULL_ANGLE = "》",

			/**
			 * 左小括号(全角)
			 */
			BRACKETS_LEFT_FULL_ANGLE = "（",

			/**
			 * 右小括号(全角)
			 */
			BRACKETS_RIGHT_FULL_ANGLE = "）",

			/**
			 * 左小括号(半角)
			 */
			BRACKETS_LEFT_HALF_ANGLE = "(",

			/**
			 * 右小括号(半角)
			 */
			BRACKETS_RIGHT_HALF_ANGLE = ")",

			/**
			 * 左方括号(全角)
			 */
			SQUARE_BRACKETS_LEFT_FULL_ANGLE = "【",

			/**
			 * 右方括号(全角)
			 */
			SQUARE_BRACKETS_RIGHT_FULL_ANGLE = "】",

			/**
			 * 左方括号(半角)
			 */
			SQUARE_BRACKETS_LEFT_HALF_ANGLE = "[",

			/**
			 * 右方括号(半角)
			 */
			SQUARE_BRACKETS_RIGHT_HALF_ANGLE = "]",

			/**
			 * 左大括号(全角)
			 */
			CURLY_BRACES_LEFT_FULL_ANGLE = "『",

			/**
			 * 右大括号(全角)
			 */
			CURLY_BRACES_RIGHT_FULL_ANGLE = "』",

			/**
			 * 左大（花）括号(半角)
			 */
			CURLY_BRACES_LEFT_HALF_ANGLE = "{",

			/**
			 * 右大（花）括号(半角)
			 */
			CURLY_BRACES_RIGHT_HALF_ANGLE = "}";
}
