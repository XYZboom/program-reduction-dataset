package com.chwod.robot.action.general.service.relation;

import com.chwod.robot.action.general.WordList.Scope;
import com.chwod.robot.context.enumeration.EventType;

/**
 * 有限定范围的批量设定操作
 * 
 * @author liuxun
 *
 */
public class BatchSetRelationAction extends RelationAction {

	private static final long serialVersionUID = 244003470254950512L;

	/**
	 * 限定的批量范围
	 */
	private Scope scope;

	/**
	 * 批量设定的目标属性
	 */
	private EventType setTo;

	BatchSetRelationAction(int id) {
		super(id);
	}

	/**
	 * 设定批量范围
	 * 
	 * @param scope 要批量设定的范围
	 * @return 当前实例
	 */
	BatchSetRelationAction scope(Scope scope) {
		this.scope = scope;
		return this;
	}

	/**
	 * 批量设定的目标属性
	 * 
	 * @param eventType 要批量设定的目标属性
	 * @return 当前实例
	 */
	BatchSetRelationAction setTo(EventType eventType) {
		this.setTo = eventType;
		return this;
	}

	/**
	 * 获取批量设定的范围
	 * 
	 * @return 批量设定的范围
	 */
	public Scope getScope() {
		return scope;
	}

	/**
	 * 获取设定目标属性
	 * 
	 * @return 批量设定的目标属性
	 */
	public EventType getSetTo() {
		return setTo;
	}
}
