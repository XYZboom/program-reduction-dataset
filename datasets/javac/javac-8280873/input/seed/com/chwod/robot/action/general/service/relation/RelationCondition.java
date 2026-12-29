package com.chwod.robot.action.general.service.relation;

import java.util.ArrayList;
import java.util.List;
import java.util.stream.Collectors;

import com.chwod.robot.action.general.service.mapping.AbstractCondition;
import com.chwod.robot.bean.KeyValue;
import com.chwod.robot.context.enumeration.EventType;
import com.chwod.robot.context.enumeration.Punctuation;
import com.chwod.robot.context.enumeration.WordType;
import com.chwod.robot.context.relation.enumeration.RelationType;
import com.chwod.robot.util.Robot;
import com.chwod.robot.util.RobotUtils;

/**
 * 关联关系映射中的条件
 * 
 * @author liuxun
 *
 */
public class RelationCondition extends AbstractCondition<RelationCondition> {

	private static final long serialVersionUID = 8368892523508270814L;

	/**
	 * 是否要求必须在句子的开头
	 * <ul>
	 * <li>>0 - 表示必须处于句子的末尾</li>
	 * <li>=0 - 表示忽略此条件</li>
	 * <li><0 - 表示必须不在句子的末尾</li>
	 * </ul>
	 */
	private short first = 0;

	/**
	 * 是否要求必须在句子的末尾
	 * <ul>
	 * <li>>0 - 表示必须处于句子的末尾</li>
	 * <li>=0 - 表示忽略此条件</li>
	 * <li><0 - 表示必须不在句子的末尾</li>
	 * </ul>
	 */
	private short last = 0;

	/**
	 * 表示在前一个单词之前必须包含给定的属性清单
	 */
	private int beforeContaintsEventTypes = 0x0;

	/**
	 * 前置内容中需要博阿含的标点符号
	 */
	private List<Punctuation> beforeContaintsPunctuations;

	/**
	 * 表示后一个单词是否必须在括号内
	 */
	private boolean lastWordinBrackets = false;

	/**
	 * 两个单词之间的位置差异
	 */
	private int intermediateCount = 0;

	/**
	 * 两个单词之间包含的词性清单
	 */
	private List<WordType> middleContaintsWordTypes;

	/**
	 * 两个单词之间包含的标点符号
	 */
	private List<Punctuation> middleContaintsPunctuations;

	/**
	 * 前置单词已经设定的属性要求，必须是其中之一，如果为空，则没有要求
	 */
	private List<EventType> firstSetedInEventTypes;

	/***
	 * 前置单词是否跟随了其它单词</br>
	 * <ul>
	 * <li>>0 - 需要跟随</li>
	 * <li>=0 - 不检查</li>
	 * <li><0 - 不能跟随</li>
	 * </ul>
	 */
	private int firstFollowTo = 0;

	/**
	 * 前置单词的所有词性中是否有给定的其中之一
	 */
	private List<WordType> firstInWordTypes;

	/**
	 * 后置单词的所有词性中是否有给定的其中之一
	 */
	private List<WordType> lastInWordTypes;

	/**
	 * 前置单词之前最近的属性
	 */
	private EventType immediatelyAfter;

	/**
	 * 与前置内容之间的关联关系检查条件
	 */
	private KeyValue<RelationType, EventType> relation;

	/**
	 * 前置单词的属性紧邻前一个单词的属性，比如前置单词是主语定语，前一个单词是主语。<br/>
	 * <ul>
	 * <li>>0 - 表示必须相同</li>
	 * <li>=0 - 不检查</li>
	 * <li><0 - 表示必须不同</li>
	 * </ul>
	 */
	private int firstEventTypeImmediatelyAfterPrevWord = 0x0;

	/**
	 * 保存前置单词之前紧邻的第一个单词的属性所使用的key，如果没有指定，则不需要设定
	 */
	private String keyOfPrevOfFirstEventType;

	/**
	 * 将前置单词的属性保存到上下文环境中所使用的key，如果没有指定，则不需要保存
	 */
	private String keyOfFirstEventType;

	/**
	 * 前置单词之前紧邻的第一个单词同级属性内必须包含的词性
	 */
	private WordType containtsWordTypeByPrevEventType;

	/**
	 * 前置单词之前必须紧邻一个标点符号
	 */
	private Punctuation firstImmediatelyAfterByPunctuation = null;

	RelationCondition(int id) {
		super(id);
	}

	/**
	 * 设定前置单词之前必须紧邻的一个标点符号
	 * 
	 * @param punctuation 要设定的前置单词之前必须紧邻的一个标点符号
	 * @return 当前实例
	 */
	RelationCondition firstImmediatelyAfterByPunctuation(Punctuation punctuation) {
		this.firstImmediatelyAfterByPunctuation = punctuation;
		return this;
	}

	/**
	 * 获取前置单词之前必须紧邻的标点符号
	 * 
	 * @return 前置单词之前必须紧邻的标点符号
	 */
	public Punctuation getFirstImmediatelyAfterByPunctuation() {
		return firstImmediatelyAfterByPunctuation;
	}

	/**
	 * 设定前置单词之前紧邻的第一个单词同级属性内必须包含的词性
	 * 
	 * @param wordType 设定的必须包含的词性
	 * @return 当前实例
	 */
	RelationCondition containtsWordTypeByPrevEventType(WordType wordType) {
		this.containtsWordTypeByPrevEventType = wordType;
		return this;
	}

	/**
	 * 设定将前置单词的属性保存到上下文环境中所使用的key
	 * 
	 * @param key 将前置单词的属性保存到上下文环境中所使用的key
	 * @return 当前实例
	 */
	RelationCondition keyOfFirstEventType(String key) {
		this.keyOfFirstEventType = key;
		return this;
	}

	/**
	 * 设定前置单词之前紧邻的第一个单词的属性进行保存时所使用的key
	 * 
	 * @param keyOfPrevOfFirstEventType 要设定的前置单词之前紧邻的第一个单词的属性进行保存时所使用的key
	 * @return 当前实例
	 */
	RelationCondition keyOfPrevOfFirstEventType(String keyOfPrevOfFirstEventType) {
		this.keyOfPrevOfFirstEventType = keyOfPrevOfFirstEventType;
		return this;
	}

	/**
	 * 设定前置单词的属性必须紧邻前一个单词的属性，比如前置单词是主语定语，前一个单词是主语。
	 * 
	 * @return 当前实例
	 */
	RelationCondition firstEventTypeImmediatelyAfterPrevWord() {
		this.firstEventTypeImmediatelyAfterPrevWord = 0x1;
		return this;
	}

	/**
	 * 设定前置单词的属性不能紧邻前一个单词的属性，至少要隔一个属性。
	 * 
	 * @return 当前实例
	 */
	RelationCondition firstEventTypeMustNotImmediatelyAfterPrevWord() {
		this.firstEventTypeImmediatelyAfterPrevWord = -1;
		return this;
	}

	/**
	 * 设定前置单词之前最近的属性
	 * 
	 * @param eventType 需要设定的前置单词之前最近的属性
	 * @return 当前实例
	 */
	RelationCondition ImmediatelyAfter(EventType eventType) {
		this.immediatelyAfter = eventType;
		return this;
	}

	/**
	 * 要求前置内容中给定属性所对应的内容与前置单词之间是属性关联
	 * 
	 * @param eventType 给定的与前置单词有属性关联的属性
	 * @return 当前实例
	 */
	RelationCondition isPropertyRelation(EventType eventType) {
		this.relation = new KeyValue<RelationType, EventType>(RelationType.PROPERTY, eventType);
		return this;
	}

	/**
	 * 要求前置内容中给定属性所对应的内容与前置单词之间是修饰性O关联
	 * 
	 * @param eventType 给定的与前置单词有属性关联的属性
	 * @return 当前实例
	 */
	RelationCondition isModificationRelation(EventType eventType) {
		this.relation = new KeyValue<RelationType, EventType>(RelationType.MODIFICATION, eventType);
		return this;
	}

	/**
	 * 设定前置单词必须有跟随的单词
	 * 
	 * @return 当前实例
	 */
	RelationCondition firstHasFollowTo() {
		this.firstFollowTo = 1;
		return this;
	}

	/**
	 * 前置单词必须已经设定在给定的属性之前(不包括给定属性)，其排序遵循{@link EventType#orderedTypeList}
	 * 
	 * @param firstBeforeEventType 给定的属性
	 * @return 当前实例
	 */
	RelationCondition firstSetedBefore(EventType firstBeforeEventType) {
		if (firstBeforeEventType == null) {
			return this;
		}
		return this;
	}

	/**
	 * 前置单词的所有词性中是否有给定的其中之一
	 * 
	 * @param firstInWordTypes 需要指定的词性
	 * @return 当前实例
	 */
	RelationCondition firstIn(WordType... firstInWordTypes) {
		this.firstInWordTypes = RobotUtils.asList(firstInWordTypes);
		return this;
	}

	/**
	 * 后置单词的所有词性中是否有给定的其中之一
	 * 
	 * @param lastInWordTypes 需要指定的一个或多个词性
	 * @return 当前实例
	 */
	RelationCondition lastIn(WordType... lastInWordTypes) {
		this.lastInWordTypes = RobotUtils.asList(lastInWordTypes);
		return this;
	}

	/**
	 * 设定两个单词必须是相邻单词
	 * 
	 * @return 当前实例
	 */
	RelationCondition adjacent() {
		this.intermediateCount = 1;
		return this;
	}

	/**
	 * 两个单词之间有一个单词
	 * 
	 * @return 当前实例
	 */
	RelationCondition oneInMiddle() {
		return this.middles(2);
	}

	/**
	 * 两个单词之间的间隔有多大
	 * 
	 * @param count 间隔数量
	 * @return 当前实例
	 */
	RelationCondition middles(int count) {
		this.intermediateCount = count;
		return this;
	}

	/**
	 * 两个单词之间必须包含的词性清单
	 * 
	 * @param middleContaintsWordTypes 需要包含的一个或多个词性清单
	 * @return 当前实例
	 */
	RelationCondition middleContaints(WordType... middleContaintsWordTypes) {
		return this;
	}

	/**
	 * 两个单词之间必须包含的标点符号清单
	 * 
	 * @param middleContaintsPunctuations 需要包含的一个或多个标点符号清单
	 * @return 当前实例
	 */
	RelationCondition middleContaints(Punctuation... middleContaintsPunctuations) {
		return this;
	}

	/**
	 * 两个单词之间必须且仅包含给定的词性清单
	 * 
	 * @param wordTypes 需要包含的一个或多个词性清单
	 * @return 当前实例
	 */
	RelationCondition middleContaintsOnly(WordType... wordTypes) {
		this.middleContaints(wordTypes);
		if (RobotUtils.isNotBlank(wordTypes)) {
			this.intermediateCount = wordTypes.length + 1;
		}
		return this;
	}

	/**
	 * 两个单词之间必须且仅包含给定的标点符号清单
	 * 
	 * @param punctuations 需要包含的一个或多个标点符号清单
	 * @return 当前实例
	 */
	RelationCondition middleContaintsOnly(Punctuation... punctuations) {
		this.middleContaints(punctuations);
		if (RobotUtils.isNotBlank(punctuations)) {
			this.intermediateCount = punctuations.length + 1;
		}
		return this;
	}

	/**
	 * 获取前置单词之前紧邻的第一个单词同级属性内必须包含的词性要求
	 * 
	 * @return 指定的某个属性必须包含某个词性的检查条件
	 */
	public WordType getContaintsWordTypeByPrevEventType() {
		return containtsWordTypeByPrevEventType;
	}

	/**
	 * 获取将前置单词的属性保存到上下文环境中所使用的key
	 * 
	 * @return 将前置单词的属性保存到上下文环境中所使用的key
	 */
	public String getKeyOfFirstEventType() {
		return keyOfFirstEventType;
	}

	/**
	 * 获取前置单词之前最近的单词属性所使用的key
	 * 
	 * @return 前置单词之前最近的单词属性所使用的key
	 */
	public String getKeyOfPrevOfFirstEventType() {
		return keyOfPrevOfFirstEventType;
	}

	/**
	 * 检查前置单词的属性是否必须紧邻前一个单词的属性
	 * 
	 * @return {@code true}表示必须紧邻，{@code false}表示其它情况
	 */
	public boolean isFirstEventTypeImmediatelyAfterPrevWord() {
		return this.firstEventTypeImmediatelyAfterPrevWord > 0;
	}

	/**
	 * 检查前置单词的属性是否必须不能紧邻前一个单词的属性
	 * 
	 * @return {@code true}表示不能紧邻，{@code false}表示其它情况
	 */
	public boolean isMustNotFirstEventTypeImmediatelyAfterPrevWord() {
		return this.firstEventTypeImmediatelyAfterPrevWord < 0;
	}

	/**
	 * 获取前置单词之前最近的属性
	 * 
	 * @return 前置单词之前最近的属性
	 */
	public EventType getImmediatelyAfter() {
		return immediatelyAfter;
	}

	/**
	 * 获取关联关系检查条件
	 * 
	 * @return 关联关系检查条件
	 */
	public KeyValue<RelationType, EventType> getRelation() {
		return relation;
	}

	/**
	 * 检查前置单词是否必须跟随其它单词
	 * 
	 * @return {@code true}表示必须跟随摸个单词，{@code false}表示其它情况
	 */
	public boolean isFirstFollowTo() {
		return firstFollowTo > 0;
	}

	/**
	 * 检查前置单词是否必须跟随其它单词
	 * 
	 * @return {@code true}表示不能跟随任意单词，{@code false}表示其它情况
	 */
	public boolean isNotFirstFollowTo() {
		return firstFollowTo < 0;
	}

	/**
	 * 获取前置单词的词性要求，如果有指定，那么单词所有可能的词性必须包含该指定词性清单中的其中之一
	 * 
	 * @return 前置单词的所有可能的词性中必须至少包含其中之一的词性清单
	 */
	public List<WordType> getFirstInWordTypes() {
		return firstInWordTypes;
	}

	/**
	 * 获取后置单词的词性要求，如果有指定，那么单词所有可能的词性必须包含该指定词性清单中的其中之一
	 * 
	 * @return 前置单词的所有可能的词性中必须至少包含其中之一的词性清单
	 */
	public List<WordType> getLastInWordTypes() {
		return lastInWordTypes;
	}

	/**
	 * 获取两个单词之间位置的差异数量值，该数值表示对应的要求，不是实际两个单词之间位置差异的实际值
	 * 
	 * @return 两个单词之间差异的数量值，如果小于等于0，则表示不做检查
	 */
	public int getIntermediateCount() {
		return this.intermediateCount;
	}

	/**
	 * 获取两个单词之间包含的词性清单
	 * 
	 * @return 需要包含的词性清单
	 */
	public List<WordType> getMiddleContaintsWordTypes() {
		return this.middleContaintsWordTypes;
	}

	/**
	 * 获取两个单词之间包含的标点符号清单
	 * 
	 * @return 需要包含的标点符号清单
	 */
	public List<Punctuation> getMiddleContaintsPunctuations() {
		return middleContaintsPunctuations;
	}

	/**
	 * 两个单词之间是否相邻
	 * 
	 * @return {@code true}表示相邻，{@code false}表示不相邻
	 */
	public boolean isAdjacent() {
		return this.intermediateCount == 1;
	}

	/**
	 * 当前关联关系中后一个单词必须在括号中
	 * 
	 * @return 当前实例
	 */
	RelationCondition lastWordinBrackets() {
		this.lastWordinBrackets = true;
		return this;
	}

	/**
	 * 当前关联关系要求在此之前的知识点中必须存在给定的属性
	 * 
	 * @param beforeContaintsEventTypes 必须存在的属性清单
	 * @return 当前实例
	 */
	RelationCondition beforeContaints(EventType... beforeContaintsEventTypes) {
		if (RobotUtils.isNotBlank(beforeContaintsEventTypes)) {
			for (EventType eventType : beforeContaintsEventTypes) {
				this.beforeContaintsEventTypes |= eventType.code();
			}
		}
		return this;
	}

	/**
	 * 指定前置内容中需要包含的一个或多个标点符号
	 * 
	 * @param punctuations 指定的需要包含的一个或多个标点符号
	 * @return 当前是实例
	 */
	RelationCondition beforeContaints(Punctuation... punctuations) {
		if (RobotUtils.isNotBlank(punctuations)) {
			this.beforeContaintsPunctuations = RobotUtils.asList(punctuations);
		}
		return this;
	}

	/**
	 * 设定当前关联关系下，当前内容必须处于句子的开头
	 * 
	 * @return 当前实例
	 */
	RelationCondition first() {
		this.first = 1;
		return this;
	}

	/**
	 * 设定当前关联关系下，当前内容必须不能在句子的开头
	 * 
	 * @return 当前实例
	 */
	RelationCondition notFirst() {
		this.first = -1;
		return this;
	}

	/**
	 * 设定当前关联关系下，当前内容必须处于句子的末尾
	 * 
	 * @return 当前实例
	 */
	RelationCondition last() {
		this.last = 1;
		return this;
	}

	/**
	 * 设定当前关联关系下，当前内容必须不能在句子的末尾
	 * 
	 * @return 当前实例
	 */
	RelationCondition notLast() {
		this.last = -1;
		return this;
	}

	/**
	 * 前置词性在已经设定的情况下是给定的属性清单的其中之一，如果没有指定属性，则前置单词如果是设定状态即可满足条件
	 * 
	 * @param eventTypes 一个或多个属性清单
	 * @return 当前实例
	 */
	RelationCondition firstSeted(EventType... eventTypes) {
		this.firstSetedInEventTypes = RobotUtils.isNotBlank(eventTypes) ? RobotUtils.asList(eventTypes)
				: EventType.orderedTypeList;
		return this;
	}

	/**
	 * 前置属性必须已经设定为主要成分，主要成分请参考{@link EventType#primaryTypeList}
	 * 
	 * @return 当前实例
	 */
	RelationCondition firstSetedInPrimaryType() {
		this.firstSetedInEventTypes = EventType.primaryTypeList;
		return this;
	}

	/**
	 * 当前关联关系中后一个单词是否必须在括号中
	 * 
	 * @return {@code true}表示必须在括号中，{@code false}表示其它情况
	 */
	public boolean isLastWordinBrackets() {
		return this.lastWordinBrackets;
	}

	/**
	 * 检查当期关联关系所要求的在当前内容之前必须存在的属性情况
	 * 
	 * @return 必须存在的属性情况，如果没有要求，则返回{@code null}
	 */
	public List<EventType> getBeforeContaintsEventTypes() {
		return EventType.get(this.beforeContaintsEventTypes);
	}

	/**
	 * 检查前置内容中需要包含的标点符号清单
	 * 
	 * @return 前置内容中需要包含的标点符号清单O
	 */
	public List<Punctuation> getBeforeContaintsPunctuations() {
		return beforeContaintsPunctuations;
	}

	/**
	 * 当前内容是否处于句子的开头
	 * 
	 * @return {@code true}表示当前内容处于句子的开头,{@code false}表示其它情况
	 */
	public boolean isFirst() {
		return this.first > 0;
	}

	/**
	 * 当前内容是否处于句子的末尾
	 * 
	 * @return {@code true}表示当前内容处于句子的末尾,{@code false}表示其它情况
	 */
	public boolean isLast() {
		return this.last > 0;
	}

	/**
	 * 当前内容是否不在句子的开头
	 * 
	 * @return {@code true}表示当前内容不在句子的开头，{@code false}表示其它情况
	 */
	public boolean isNotFirst() {
		return this.first < 0;
	}

	/**
	 * 当前内容是否不在句子的末尾
	 * 
	 * @return {@code true}表示当前内容不在句子的末尾，{@code false}表示其它情况
	 */
	public Boolean isNotLast() {
		return this.last < 0;
	}

	/**
	 * 检查是否没有对在句子首位的要求
	 * 
	 * @return {@code true}没有相关要求，{@code false}表示有
	 */
	public boolean isOptionFirst() {
		return this.first == 0;
	}

	/**
	 * 检查是否没有对在句子末尾的要求
	 * 
	 * @return {@code true}没有相关要求，{@code false}表示有
	 */
	public boolean isOptionLast() {
		return this.last == 0;
	}

	/**
	 * 获取前置单词的设定属性要求清单
	 * 
	 * @return 属性清单，如果没有要求，则返回{@code null}
	 */
	public List<EventType> getFirstSetedInEventTypes() {
		return firstSetedInEventTypes;
	}

	@Override
	protected String getInstancePrefix() {
		return Robot.R;
	}
}
