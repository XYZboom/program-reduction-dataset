package com.chwod.robot.action.general;

import java.io.Serializable;
import java.util.ArrayList;
import java.util.Collection;
import java.util.List;

import com.chwod.robot.context.enumeration.EventType;
import com.chwod.robot.context.enumeration.Punctuation;
import com.chwod.robot.context.enumeration.WordType;
import com.chwod.robot.util.Robot;
import com.chwod.robot.util.RobotUtils;
import com.chwod.robot.util.UniquenessArrayList;

/**
 * 为单词提供相关列表功能的集合
 * 
 * @author liuxun
 *
 */
public class WordList extends UniquenessArrayList<Word> {

	private static final long serialVersionUID = -6861790355129513243L;

	public WordList() {
	}

	public WordList(Collection<Word> c) {
		super(c);
	}

	/**
	 * 获取给定的单词清单中所有的内容清单
	 * 
	 * @param wordList 给定的单词清单
	 * @return 所有单词清单内的内容清单，如果没有内容，则返回{@code null}
	 */
	public static List<String> getWordList(WordList wordList) {
		return null;
	}

	/**
	 * 将给定的单词清单中的所有具体内容串联，并将结果返回
	 * 
	 * @param wordList 给定的单词清单
	 * @return 串联之后形成的字符串
	 */
	public static String getWords(WordList wordList) {
		if (RobotUtils.isBlank(wordList)) {
			return null;
		}
		return null;
	}

	/**
	 * 根据按数量计算的位置信息获取对应单词，对于一个单词的具体内容是多个内容的情况下，按位置索引具体的单词
	 * 
	 * @param position 按数量计算的位置信息
	 * @return 位置信息对应的单词
	 */
	public Word getByCountPosition(int position) {
		if (position < 0 || this.size() <= 0) {
			return null;
		}
		int count = 0;
		for (int i = 0; i < this.size(); i++) {
			Word word = this.get(i);
			count += word.getWords().size();
			if (count > position) {
				return word;
			}
		}
		return null;
	}

	/**
	 * 根据一个或多个词性，获取对应的单词清单
	 * 
	 * @param wordTypes 指定的一个或多个词性清单
	 * @return 给定词性对应单词的单词清单，如果没有找到，则返回{@code null}
	 */
	public WordList get(WordType... wordTypes) {
		if (RobotUtils.isBlank(wordTypes) || this.size() <= 0) {
			return null;
		}
		List<WordType> wordTypeList = RobotUtils.asList(wordTypes);
		WordList result = new WordList();
		return RobotUtils.isNotBlank(result) ? result : null;
	}

	/**
	 * 获取已经设定为给定属性清单内容之一的所有单词列表
	 * 
	 * @param eventTypes 给定的一个或多个属性清单
	 * @return 已经设定为给定属性清单内容之一的所有单词列表，如果没有对应内容，则返回{@code nullO}
	 */
	public WordList get(EventType... eventTypes) {
		return this.get(RobotUtils.asList(eventTypes));
	}

	/**
	 * 获取已经设定为给定属性清单内容之一的所有单词列表
	 * 
	 * @param eventTypeList 给定的一个或多个属性清单
	 * @return 已经设定为给定属性清单内容之一的所有单词列表，如果没有对应内容，则返回{@code nullO}
	 */
	public WordList get(Collection<EventType> eventTypeList) {
		if (RobotUtils.isBlank(eventTypeList) || this.size() <= 0) {
			return null;
		}
		WordList result = new WordList();
		return RobotUtils.isNotBlank(result) ? result : null;
	}

	/**
	 * 根据位置信息获取要限定范围的列表
	 * 
	 * @param scope 范围信息
	 * @return 限定的范围列表
	 */
	public List<Word> getByScope(Scope scope) {
		if (scope == null) {
			return this;
		}
		if (this.size() <= 0) {
			return null;
		}
		int startPosition = scope.getStartPosition(), endPosition = scope.getEndPosition();

		if (startPosition < 0) {
			startPosition = 0;
		}
		if (endPosition <= -1 || endPosition > this.size()) {
			endPosition = this.size();
		}

		Punctuation punctuation = scope.getAfterLastPunctuation();
		if (punctuation != null) {
			for (int i = endPosition - 1; i >= startPosition; i--) {
				Word word = this.get(i);
				if (word.getWords().contains(punctuation.toString())) {
					startPosition = i + 1;
					break;
				}
			}
		}

		if (!scope.isIncludeStartPosition()) {
			startPosition++;
		}
		if (scope.isIncludeEndPosition()) {
			endPosition++;
		}

		if (startPosition < 0) {
			startPosition = 0;
		}
		if (endPosition <= -1 || endPosition > this.size()) {
			endPosition = this.size();
		}
		if (startPosition >= endPosition) {
			return null;
		}

		return this.subList(startPosition, endPosition);
	}

	/**
	 * 表示单词清单中范围的定义
	 * 
	 * @author liuxun
	 *
	 */
	public static class Scope implements Serializable {

		private static final long serialVersionUID = -4250762867408115952L;

		/**
		 * 范围的起始位置，默认是句子的开头，包含该位置
		 */
		private int startPosition = 0;

		/**
		 * 范围的终止位置，默认是句子的末尾，不包含该位置
		 */
		private int endPosition = -1;

		/**
		 * 在某个标点符号之后，不包含该标点符号
		 */
		private Punctuation afterLastPunctuation;

		/**
		 * 截至到前置单词位置
		 */
		private boolean endToFirstPosition = false;

		/**
		 * 截至到后置单词的位置
		 */
		private boolean endToLastPosition = false;

		/**
		 * 是否包含起始位置的单词，默认包含
		 */
		private boolean includeStartPosition = true;

		/**
		 * 是否包含终止位置的单词，默认不包含
		 */
		private boolean includeEndPosition = false;

		/**
		 * 获取在上下文环境中设定的起始位置信息所使用的主键
		 */
		private String useKeyOfStartPosition;

		/**
		 * 设定在上下文环境中已经设定的起始位置信息所使用的主键
		 * 
		 * @param key 要获取的在上下文环境中已经设定的起始位置信息所使用的主键
		 * @return 当前实例
		 */
		public Scope useKeyOfStartPosition(String key) {
			this.useKeyOfStartPosition = key;
			return this;
		}

		/**
		 * 获取在上下文环境中已经设定的起始位置信息所使用的主键
		 * 
		 * @return 在上下文环境中已经设定的起始位置信息所使用的主键
		 */
		public String getUseKeyOfStartPosition() {
			return useKeyOfStartPosition;
		}

		/**
		 * 指定的范围包含起始位置的单词
		 * 
		 * @return 当前实例
		 */
		public Scope includeStartPosition() {
			return this.includeStartPosition(true);
		}

		/**
		 * 设定是否包含起始位置的单词，默认情况下，包含起始位置的单词。如果需要设定为包含，则不必调用此方法。
		 * 
		 * @param isIncludeStartPosition {@code true}表示包含起始位置的单词，{@code false}表示不包含起始位置的单词
		 * @return 当前实例
		 */
		public Scope includeStartPosition(boolean isIncludeStartPosition) {
			this.includeStartPosition = isIncludeStartPosition;
			return this;
		}

		/**
		 * 指定的范围包含终止位置的单词
		 * 
		 * @return 当前实例
		 */
		public Scope includeEndPosition() {
			return this.includeEndPosition(true);
		}

		/**
		 * 设定是否包含终止位置的单词，默认情况下，不包含终止位置的单词。如果需要设定为不包含，则不必调用此方法。
		 * 
		 * @param isIncludeEndPosition {@code true}表示包含，{@code false}表示不包含
		 * @return 当前实例
		 */
		public Scope includeEndPosition(boolean isIncludeEndPosition) {
			this.includeEndPosition = isIncludeEndPosition;
			return this;
		}

		/**
		 * 设范围截至到后置单词的位置，不包括后置单词
		 * 
		 * @return 当前实例
		 */
		public Scope endToLastPosition() {
			this.endToLastPosition = true;
			this.endToFirstPosition = !this.endToLastPosition;
			return this;
		}

		/**
		 * 设定范围截至到前置单词的位置，不包括前置单词
		 * 
		 * @return 当前实例
		 */
		public Scope endToFirstPosition() {
			this.endToFirstPosition = true;
			this.endToLastPosition = !this.endToFirstPosition;
			return this;
		}

		/**
		 * 设定需要在某个标点符号之后的内容
		 * 
		 * @param afterLastPunctuation 要设定的标点符号
		 * @return 当前实例
		 */
		public Scope afterLastPunctuation(Punctuation afterLastPunctuation) {
			this.afterLastPunctuation = afterLastPunctuation;
			return this;
		}

		/**
		 * 设定范围的终止位置
		 * 
		 * @param endPosition 要设定的范围的终止位置，不包含该位置
		 * @return 当前实例
		 */
		public Scope endPosition(int endPosition) {
			this.endPosition = endPosition;
			return this;
		}

		/**
		 * 设定范围的起始位置，如果不设定，默认是句子的开头
		 * 
		 * @param startPosition 要设定范围的起始位置
		 * @return 当前实例
		 */
		public Scope startPosition(int startPosition) {
			this.startPosition = startPosition;
			return this;
		}

		/**
		 * 检查是否包含起始位置的单词，默认情况下包含起始位置的单词
		 * 
		 * @return {@code true}表示包含起始位置的单词，{@code false}表示不包含起始位置的单词
		 */
		public boolean isIncludeStartPosition() {
			return includeStartPosition;
		}

		/**
		 * 检查是否包含终止位置的单词，默认情况下不包含终止位置的单词
		 * 
		 * @return {@code true}表示包含终止位置的单词，{@code false}表示不包含终止位置的单词
		 */
		public boolean isIncludeEndPosition() {
			return includeEndPosition;
		}

		/**
		 * 检查范围是否截至到前置单词的位置
		 * 
		 * @return {@code true}表示范围截至到前置单词的位置，{@code false}表示其它情况
		 */
		public boolean isEndToFirstPosition() {
			return endToFirstPosition;
		}

		/**
		 * 检查范围是否截至到后置单词的位置
		 * 
		 * @return {@code true}表示范围截至到后置单词的位置，{@code false}表示其它情况
		 */
		public boolean isEndToLastPosition() {
			return endToLastPosition;
		}

		/**
		 * 获取当前范围的终止位置，默认是句子的末尾
		 * 
		 * @return 当前限定范围的终止位置
		 */
		public int getEndPosition() {
			return endPosition;
		}

		/**
		 * 获取位置之前最后一个内容的标点符号要求
		 * 
		 * @return 标点符号，是查找范围之前最后一个内容
		 */
		public Punctuation getAfterLastPunctuation() {
			return afterLastPunctuation;
		}

		/**
		 * 获取范围的起始位置
		 * 
		 * @return 范围的起始位置
		 */
		public int getStartPosition() {
			return startPosition;
		}
	}
}
