package com.chwod.robot.action.general;

import java.io.Serializable;
import java.util.Collection;
import java.util.Collections;
import java.util.List;
import java.util.Objects;

import com.chwod.robot.context.enumeration.EventType;
import com.chwod.robot.context.enumeration.Punctuation;
import com.chwod.robot.context.enumeration.WordType;
import com.chwod.robot.util.RobotUtils;
import com.chwod.robot.util.UniquenessArrayList;

/**
 * 单词的详细定义
 * 
 * @author liuxun
 *
 */
public class Word implements Serializable {

	private static final long serialVersionUID = -219053022569523547L;

	/**
	 * 单词内容清单
	 */
	private List<String> words;

	private int position;

	/**
	 * 当前句子拆分成碎片后的总数量
	 */
	private int size;

	/**
	 * 上一个单词
	 */
	private Word prev;

	/**
	 * 下一个单词
	 */
	private Word next;

	/**
	 * 单词所有的可能的词性清单
	 * 
	 * @see WordType
	 */
	private UniquenessArrayList<WordType> allWordTypes;

	/**
	 * 当前句子中使用的词性
	 * 
	 * @see WordType
	 */
	private WordType wordType;

	/**
	 * 当前单词在当前关联关系下所使用的属性
	 * 
	 * @see EventType
	 */
	private EventType eventType;

	/**
	 * 当前单词是否已经在知识点进行了对应设定，{@code true}表示已经设定, {@code false}表示还没有设定
	 */
	private boolean seted = false;

	/**
	 * 当前单词是否需要重新设定, {@code true}需要重新设定，{@code false}表示保持当前设定
	 */
	private boolean reset = false;

	/**
	 * 表示当前单词的属性设定跟随指定的单词
	 */
	private Word followTo;

	/**
	 * 表示给定的单词的属性设定需要跟随当前单词的设置
	 */
	private Word followFrom;

	/**
	 * 初始化一个空的对象，并同时设定一些基本内容
	 * 
	 * @param words    单词清单
	 * @param position 单词在句子中的位置
	 * @param size     单词所在句子拆分后的总长度
	 */
	public Word(List<String> words, int position, int size) {
		Objects.requireNonNull(words);
		this.words = words;
		this.position = position;
		this.size = size;
	}

	/**
	 * 检查当前单词是否是句子中的开头
	 * 
	 * @return {@code true}表示当前单词在句子的开头，{@code false}表示其它情况
	 */
	public boolean isFirst() {
		return this.position <= 0;
	}

	/**
	 * 检查当前单词是否在句子的末尾
	 * 
	 * @return {@code true}表示当前单词在句子的末尾，{@code false}表示其它情况
	 */
	public boolean isLast() {
		return this.position >= this.size - 1;
	}

	/**
	 * 获取单词清单
	 * 
	 * @return 单词清单
	 */
	public List<String> getWords() {
		return words;
	}

	/**
	 * 返回单词内容，如果有多个内容，则将内容合并为一个单词
	 * 
	 * @return 单词内容
	 */
	public String getWord() {
		List<String> words = this.getWords();
		if (RobotUtils.isBlank(words)) {
			return null;
		}
		if (words.size() == 1) {
			return words.get(0);
		}
		return String.join(Punctuation.DUNHAO.toString(), words.toArray(new String[] {}));
	}

	/**
	 * 获取单词在句子中的位置信息
	 * 
	 * @return 位置编号
	 */
	public int getPosition() {
		return position;
	}

	/**
	 * 获取单词所字啊句子的拆分长度
	 * 
	 * @return 长度
	 */
	public int getSize() {
		return size;
	}

	/**
	 * 设定当前单词的词性，如果之前已经存在词性，则会重置之前的词性
	 * 
	 * @param wordTypes 要设定的词性清单
	 */
	public void setAllWordTypes(Collection<WordType> wordTypes) {
		if (RobotUtils.isNotBlank(wordTypes)) {
			this.allWordTypes.addAll(wordTypes);
		}
	}

	/**
	 * 设定当前单词的词性，如果之前已经存在词性，则会重置之前的词性
	 * 
	 * @param wordTypes 要设定的词性清单
	 */
	public void setAllWordTypes(WordType... wordTypes) {
		this.setAllWordTypes(RobotUtils.asList(wordTypes));
	}

	/**
	 * 获取所有有效的词性清单，如果存在强制使用的词性，则只返回强制词性清单
	 * 
	 * @return 词性清单
	 */
	public List<WordType> getAllWordTypes() {
		return allWordTypes;
	}

	/**
	 * 获取当前单词在知识点中需要设定的属性，如果不存在，向正反两个方向检查跟随的单词属性
	 * 
	 * @return 属性
	 */
	public EventType getEventType() {
		EventType type = this.eventType;
		type = type != null ? type : this.getEventType(true);
		type = type != null ? type : this.getEventType(false);
		this.eventType = type;
		return type;
	}

	/**
	 * 根据方向向寻找属性
	 * 
	 * @param direction {@code true}表示向跟随方向寻找，{@code false}表示向被跟随方向寻找
	 * @return 属性
	 */
	private EventType getEventType(boolean direction) {
		Word w = direction ? this.followTo : this.followFrom;
		if (w != null) {
			if (w.eventType != null) {
				return w.eventType;
			}
			return w.getEventType(direction);
		}
		return null;
	}

	/**
	 * 设定当前单词需要在知识点中设定的属性，如果有跟随单词或被跟随单词，则都会做同样设定。
	 * 
	 * @param eventType 需要设定的属性
	 */
	public void setEventType(EventType eventType) {

	}

	/**
	 * 清除设定的跟随和被跟随单词的设定属性。在重置知识点之后，如果不再需要设定属性，则可以通过此方法清除。该方法只是清除属性，不会更改状态。
	 * 
	 */
	public void resetEventType() {

	}

	/**
	 * 设定为重置状态，同时会向前后两个跟随方向同时重置所有跟随和被跟随单词
	 */
	public void reset() {
		if (this.reset) {
			return;
		}
		this.reset = true;
		this.reset(true);
		this.reset(false);
	}

	/**
	 * 向一个方向重置属性
	 * 
	 * @param direction {@code true}表示向跟随方向进行重置，{@code false}表示向被跟随方向进行重置
	 */
	private void reset(boolean direction) {
		Word w = direction ? this.followTo : this.followFrom;
		if (w != null) {
			w.reset = true;
			w.reset(direction);
		}
	}

	/**
	 * 检查当前单词是否已在知识点中进行了设定
	 * 
	 * @return {@code true}表示已经设定，{@code false}表示其它情况
	 */
	public boolean isSeted() {
		return this.seted;
	}

	/**
	 * 检查当前单词是否在知识点中还没有设定
	 * 
	 * @return {@code true}表示当前单词还没有进行设定，{@code false}表示其它情况
	 */
	public boolean isNotSet() {
		return !this.isSeted();
	}

	/**
	 * 设定当前单词为已设定状态
	 */
	public void seted() {
		this.seted(true);
	}

	/**
	 * 设定当前单词的状态，表明是否已经在知识点中进行了对应属性的设定
	 * 
	 * @param seted {@code true}表示已经在知识点中进行了设定，{@code false}表示还没有进行设定
	 */
	public void seted(boolean seted) {
		this.seted = seted;
	}

	/**
	 * 获取当前单词在当前关联关系下所使用的词性
	 * 
	 * @return 词性
	 */
	public WordType getWordType() {
		return wordType;
	}

	/**
	 * 设定当前单词在当前关联关系下所使用的词性
	 * 
	 * @param wordType 需要设定的词性
	 */
	public void setWordType(WordType wordType) {
		this.wordType = wordType;
	}

	/**
	 * 检查是否需要重置当前单词在知识点中的设定
	 * 
	 * @return {@code true}需要重置该内容，{@code false}表示不需要
	 */
	public boolean isReset() {
		return this.reset;
	}

	/**
	 * 设定状态，表明当前单词已经重置完成
	 */
	public void reseted() {
		this.reset = false;
	}

	/**
	 * 获取当前单词的上一个单词
	 * 
	 * @return 上一个单词
	 */
	public Word prev() {
		return this.prev;
	}

	/**
	 * 设定当前单词的上一个单词
	 * 
	 * @param word 需要设定的上一个单词
	 */
	public void prev(Word word) {
		this.prev = word;
	}

	/**
	 * 获取当前单词的下一个单词
	 * 
	 * @return 下一个单词
	 */
	public Word next() {
		return this.next;
	}

	/**
	 * 设定当前单词的下一个单词
	 * 
	 * @param word 需要设定的下一个单词
	 */
	public void next(Word word) {
		this.next = word;
	}

	/**
	 * 设定当前单词需要跟随的单词。如果要设定的单词有已经有跟随，则使用最末端的单词
	 * 
	 * @param word 需要跟随的单词
	 */
	public void follow(Word word) {
		if (word == null)
			return;
		Word target = word;
		if (target == this.followTo)
			return;
		while (true) {
			if (target.followFrom != null && target.followFrom != this)
				target = target.followFrom;
			else
				break;
		}
		this.followTo = target;
		target.followFrom = this;
	}

	/**
	 * 重置跟随属性，断开与被跟随单词的关系
	 */
	public void resetFollowTo() {
		Word followToWord = this.followTo;
		if (followToWord == null)
			return;
		followToWord.followFrom = null;
		this.followTo = null;
	}

	/**
	 * 获取需要跟随的单词
	 * 
	 * @return 单词
	 */
	public Word getFollowToWord() {
		return this.followTo;
	}

	/**
	 * 获取跟随当前单词的单词
	 * 
	 * @return 单词
	 */
	public Word getFollowFromWord() {
		return this.followFrom;
	}

	/**
	 * 获取跟随和被跟随的所有单词清单，其顺序是按跟随排序，没有跟随任何单词，只有被跟随的单词排第一，清单的最后一个单词不被其它单词跟随。
	 * 
	 * @return 有跟随关系且有特定顺序的单词清单
	 */
	public WordList getAllFollowWords() {
		WordList words = new WordList();
		WordList followeds = this.getAllFollowWords(true);
		if (RobotUtils.isNotBlank(followeds))
			words.addAll(followeds);
		words.add(this);
		followeds = this.getAllFollowWords(false);
		if (RobotUtils.isNotBlank(followeds))
			words.addAll(followeds);
		return words;
	}

	/**
	 * 向前后两个方向寻找跟随或被跟随单词清单
	 */
	private WordList getAllFollowWords(boolean direction) {
		WordList words = new WordList();
		Word w = direction ? this.followTo : this.followFrom;
		while (w != null) {
			words.add(w);
			w = direction ? w.followTo : w.followFrom;
		}
		if (direction && RobotUtils.isNotBlank(words))
			Collections.reverse(words);
		return RobotUtils.isNotBlank(words) ? words : null;
	}

	/**
	 * 如果可以设定跟随关系，则直接设定为跟随关系，当当前属性设定与上一个单词的属性相同，则可以设定为跟随关系
	 * 
	 * @return {@code true}表示已经设定为跟随关系，{@code false}表示已经是跟随关系，么有必要设定，或者不能设定为跟随关系
	 */
	public boolean autoMakeFollow() {
		if (this.getFollowToWord() != null)
			return false;
		EventType type = this.getEventType();
		Word prevWord = this.prev();
		if (prevWord != null && prevWord.getEventType() == type) {
			this.follow(prevWord);
			return true;
		}
		return false;
	}

	/**
	 * 添加词性
	 * 
	 * @param wordType 要添加的词性
	 * @return {@code true}表示添加成功，{@code false}表示已存在
	 */
	public boolean addWordType(WordType wordType) {
		if (wordType == null)
			return false;
		return this.allWordTypes.add(wordType);
	}

	/**
	 * 获取标点符号类型
	 * 
	 * @return 标点符号类型，如果没有找到则返回{@code null}
	 */
	public Punctuation getPunctuationType() {
		if (WordType.NON_MORPHEME_WORD == this.wordType)
			return Punctuation.get(this.getWords().get(0));
		return null;
	}
}
