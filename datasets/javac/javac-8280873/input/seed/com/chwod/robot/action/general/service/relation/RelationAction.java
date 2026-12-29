package com.chwod.robot.action.general.service.relation;

import java.util.List;

import com.chwod.robot.action.general.WordList.Scope;
import com.chwod.robot.action.general.service.mapping.AbstractAction;
import com.chwod.robot.bean.KeyValue;
import com.chwod.robot.context.enumeration.EventType;
import com.chwod.robot.context.enumeration.WordType;
import com.chwod.robot.util.Robot;

public class RelationAction extends AbstractAction<RelationAction> {

	private static final long serialVersionUID = 3523634732128612299L;

	/**
	 * 当前关系要求的前置单词的属性
	 */
	private EventType firstEventType;

	/**
	 * 当前关系要求的后置单词的属性
	 */
	private EventType lastEventType;

	/**
	 * 前置单词是否跟随上一个单词的属性，默认不跟随, 跟随方式清参考{@link FollowType}
	 */
	private FollowType firstFollowPrevType;

	/**
	 * 后置单词是否跟随前置单词的属性，默认不跟随, 跟随方式清参考{@link FollowType}
	 */
	private FollowType lastFollowFirstType;

	/**
	 * 是否重置前置单词，因后置单词还未设定，因此，只能重置前置单词，默认不重置
	 */
	private boolean reset = false;

	/**
	 * 转换为当前属性的前一个属性
	 */
	private boolean transferToPrevType = false;

	/**
	 * 前置单词强制使用此词性，设定之后会进行回退操作，重前置单词开始重新进行关联关系处理
	 */
	private WordType forceWordType;

	/**
	 * 重置知识点内与前置单词设定的属性所对应的内容
	 */
	private boolean resetWithFirstSetedEventType = false;

	/**
	 * 重置前置单词的跟随特性，断开与被跟随的跟随关系
	 */
	private boolean resetFollowTo = false;

	/**
	 * 重置限定范围内的所有内容
	 */
	private Scope resetScope;

	/**
	 * 将数字代码所对应的属性清单中对应的内容前置一个属性
	 */
	private int transferToPrevEventTypesCode = 0x0;

	/**
	 * 将给定范围内所有的单词设定为给定的目标属性
	 */
	private KeyValue<Scope, EventType> setEventTypeByScope;

	RelationAction(int id) {
		super(id);
	}

	/**
	 * 将指定范围内所有的单词都置为给定的目标属性
	 * 
	 * @param scope     需要设定的范围
	 * @param eventType 要设定的目标属性
	 * @return 当前实例
	 */
	RelationAction setEventTypeByScope(Scope scope, EventType eventType) {
		return this;
	}

	/**
	 * 获取需要批量设定的范围信息和目标属性
	 * 
	 * @return 包含设定范围和目标信息的内容
	 */
	public KeyValue<Scope, EventType> getSetEventTypeByScope() {
		return setEventTypeByScope;
	}

	/**
	 * 重置指定范围内所有单词的属性
	 * 
	 * @param Scope 需要设定的范围
	 * @return 当前实例
	 */
	RelationAction reset(Scope scope) {
		this.resetScope = scope;
		return this;
	}

	/**
	 * 重置前置单词的跟随特性，断开与被跟随的跟随关系
	 * 
	 * @return 当前实例
	 */
	RelationAction resetFollowTo() {
		this.resetFollowTo = true;
		return this;
	}

	/**
	 * 设定需要重置知识点内与前置单词设定的属性所对应的内容
	 * 
	 * @return 当前实例
	 */
	RelationAction resetWithFirstSetedEventType() {
		this.resetWithFirstSetedEventType = true;
		return this;
	}

	/**
	 * 设定前置单词强制使用的词性，设定之后会进行回退操作，回退到上一个位置重新处理
	 * 
	 * @param wordType 词性
	 * @return 当前实例
	 */
	RelationAction force(WordType wordType) {
		this.forceWordType = wordType;
		return this;
	}

	/**
	 * 设定前置单词转换为前置单词当前属性的上一个属性
	 * 
	 * @return 当前实例
	 */
	RelationAction transferToPrevType() {
		transferToPrevType = true;
		return this;
	}

	/**
	 * 将给定的一个或多个属性所对应的内容前置一个属性
	 * 
	 * @param eventTypes 要前置的属性清单
	 * @return 当前实例
	 */
	RelationAction transferToPrevType(EventType... eventTypes) {
		this.transferToPrevEventTypesCode = EventType.get(eventTypes);
		return this;
	}

	/**
	 * 重置前置单词
	 * 
	 * @return 当前实例
	 */
	RelationAction reset() {
		this.reset = true;
		return this;
	}

	/**
	 * 设定前置单词需要跟随上一个单词的属性，并保持相同
	 * 
	 * @return 当前实例
	 */
	RelationAction firstFollowPrevWithSameType() {
		this.firstFollowPrevType = FollowType.SAMETYPE;
		return this;
	}

	/**
	 * 设定后置单词需要跟随前置单词的属性，并保持相同
	 * 
	 * @return 当前实例
	 */
	RelationAction lastFollowFirstWithSameType() {
		this.lastFollowFirstType = FollowType.SAMETYPE;
		return this;
	}

	/**
	 * 设定前置单词是否跟随上一个单词，并使用上一个单词属性的下一个属性
	 * 
	 * @return 当前实例
	 */
	RelationAction firstFollowPrevWithNextType() {
		this.firstFollowPrevType = FollowType.NEXTTYPE;
		return this;
	}

	/**
	 * 设定后置单词是否跟随前置单词，并使用前置单词属性的下一个属性
	 * 
	 * @return 当前实例
	 */
	RelationAction lastFollowFirstWithNextType() {
		this.lastFollowFirstType = FollowType.NEXTTYPE;
		return this;
	}

	/**
	 * 设定前置单词的属性要求
	 * 
	 * @param eventType 属性
	 * @return 当前实例
	 */
	RelationAction first(EventType eventType) {
		this.firstEventType = eventType;
		return this;
	}

	/**
	 * 设定后置单词的属性要求
	 * 
	 * @param eventType 属性
	 * @return 当前实例
	 */
	RelationAction last(EventType eventType) {
		this.lastEventType = eventType;
		return this;
	}

	/**
	 * 获取需要前置的属性清单
	 * 
	 * @return 需要前置的属性清单O
	 */
	public List<EventType> getTransferToPrevEventTypes() {
		return EventType.get(transferToPrevEventTypesCode);
	}

	/**
	 * 检查是否重置前置单词的跟随特性，断开与被跟随的跟随关系
	 * 
	 * @return {@code true}表示断开跟随关系，{@code false}表示其它情况
	 */
	public boolean isResetFollowTo() {
		return resetFollowTo;
	}

	/**
	 * 检查是否需要重置知识点内与前置单词设定的属性所对应的内容
	 * 
	 * @return {@code true}表示重置，{@code false}表示其它情况
	 */
	public boolean isResetWithFirstSetedEventType() {
		return resetWithFirstSetedEventType;
	}

	/**
	 * 获取前置单词强制使用的词性
	 * 
	 * @return 词性
	 */
	public WordType getForceWordType() {
		return forceWordType;
	}

	/**
	 * 前置单词是否往当前属性转换为当前属性的前一个属性
	 * 
	 * @return {@code true}表示前置单词需要转换为当前属性的前一个属性，{@code false}表示不转换
	 */
	public boolean isTransferToPrevType() {
		return transferToPrevType;
	}

	/**
	 * 是否重置前置单词
	 * 
	 * @return {@code true}表示重置，{@code false}表示不需要O
	 */
	public boolean isReset() {
		return reset;
	}

	/**
	 * 检查前置单词是否跟随上一个单词的属性，并保持属性相同
	 * 
	 * @return {@code true}表示需要跟随，{@code false}表示其它情况
	 */
	public boolean isFirstFollowPrevWithSameType() {
		return this.firstFollowPrevType == FollowType.SAMETYPE;
	}

	/**
	 * 检查后置单词是否跟随前置单词的属性，并保持属性相同
	 * 
	 * @return {@code true}表示需要跟随，{@code false}表示其它情况
	 */
	public boolean isLastFollowFirstWithSameType() {
		return this.lastFollowFirstType == FollowType.SAMETYPE;
	}

	/**
	 * 检查前置单词是否跟随上一个单词，并使用上一个单词属性的下一个属性
	 * 
	 * @return {@code true}表示跟随并使用下一个属性，{@code false}表示其它情况
	 */
	public boolean isFirstFollowPrevWithNextType() {
		return this.firstFollowPrevType == FollowType.NEXTTYPE;
	}

	/**
	 * 检查后置单词是否跟随前置单词，并使用前置单词属性的下一个属性
	 * 
	 * @return {@code true}表示跟随并使用下一个属性，{@code false}表示其它情况
	 */
	public boolean isLastFollowFirstWithNextType() {
		return this.lastFollowFirstType == FollowType.NEXTTYPE;
	}

	/**
	 * 获取前置单词的属性
	 * 
	 * @return 属性
	 */
	public EventType getFirstEventType() {
		return firstEventType;
	}

	/**
	 * 获取后置单词的属性
	 * 
	 * @return 属性
	 */
	public EventType getLastEventType() {
		return lastEventType;
	}

	/**
	 * 获取重置范围
	 * 
	 * @return 重置范围
	 */
	public Scope getResetScope() {
		return resetScope;
	}

	@Override
	protected String getInstancePrefix() {
		return Robot.R;
	}

	/**
	 * 跟随类型
	 * 
	 * @author liuxun
	 *
	 */
	enum FollowType {
		/**
		 * 类型相同
		 */
		SAMETYPE,
		/**
		 * 是类型的下一个类型，其先后顺序清参考{@link EventType#typeOrderList}
		 */
		NEXTTYPE
	}

	/**
	 * 创建批量设定操作对象
	 * 
	 * @param id 操作id
	 * @return 新创建的批量操作对象
	 */
	static BatchSetRelationAction createBatchSetRelationAction(int id) {
		return new BatchSetRelationAction(id);
	}

	/**
	 * 创建前置操作
	 * 
	 * @param id 操作id
	 * @return 前置操作对象
	 */
	static TransferRelationAction createTransferRelationAction(int id) {
		return new TransferRelationAction(id);
	}
}
