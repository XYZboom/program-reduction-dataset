package com.chwod.robot.action.general.service.relation;

import com.chwod.robot.context.enumeration.EventType;
import com.chwod.robot.context.enumeration.WordType;

/**
 * 指定的属性内容中是否包含词性的检查条件
 * 
 * @author liuxun
 *
 */
public class ContaintsWordTypeByEventTypeCondition extends RelationCondition {

	private static final long serialVersionUID = -2733094366976649068L;

	/**
	 * 指定的属性
	 */
	private EventType eventType;

	/**
	 * 指定的词性
	 */
	private WordType wordType;

	/**
	 * 将最后一个符合要求的单词位置信息存储到整个映射上下文环境中所使用的主键
	 */
	private String keyOfLastWordTypePosition;

	ContaintsWordTypeByEventTypeCondition(int id) {
		super(id);
	}

	/**
	 * 设定将最后一个符合要求的单词位置信息存储到整个映射上下文环境中所使用的主键
	 * 
	 * @param key 主键
	 * @return 当前实例
	 */
	ContaintsWordTypeByEventTypeCondition keyOfLastWordTypePosition(String key) {
		this.keyOfLastWordTypePosition = key;
		return this;
	}

	/**
	 * 设定指定属性
	 * 
	 * @param eventType 要设定的目标属性
	 * @return 当前实例
	 */
	ContaintsWordTypeByEventTypeCondition eventType(EventType eventType) {
		this.eventType = eventType;
		return this;
	}

	/**
	 * 设定指定词性
	 * 
	 * @param wordType 要设定的目标词性
	 * @return 当前实例
	 */
	ContaintsWordTypeByEventTypeCondition wordType(WordType wordType) {
		this.wordType = wordType;
		return this;
	}

	/**
	 * 获取将最后一个符合要求的单词位置信息存储到整个映射上下文环境中所使用的主键
	 * 
	 * @return 将最后一个符合要求的单词位置信息存储到整个映射上下文环境中所使用的主键
	 */
	public String getKeyOfLastWordTypePosition() {
		return keyOfLastWordTypePosition;
	}

	/**
	 * 获取指定属性
	 * 
	 * @return 指定属性
	 */
	public EventType getEventType() {
		return eventType;
	}

	/**
	 * 获取要包含的词性要求
	 * 
	 * @return 要包含的词性要求
	 */
	public WordType getWordType() {
		return wordType;
	}
}
