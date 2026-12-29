package com.chwod.robot.action.general.service.relation;

import java.util.List;

import com.chwod.robot.action.general.WordList.Scope;
import com.chwod.robot.context.enumeration.EventType;

/**
 * 基于范围信息的包含关系查找条件
 * 
 * @author liuxun
 *
 */
public class ConstaintsByScopeRelationCondition extends RelationCondition {

	private static final long serialVersionUID = -1102002256112109216L;

	/**
	 * 指定的查找范围
	 */
	private Scope scope;

	/**
	 * 指定的需要包含的属性清单
	 */
	private int eventTypesCode;

	/**
	 * 前置单词之前是否紧邻修饰性成分，所谓的修饰性成分，是指针对主语谓语或者宾语，之前紧邻着主语定语、状语或者宾语定语:<br/>
	 * <ul>
	 * <li>>0 - 有修饰性成分</li>
	 * <li>=0 - 不检查</li>
	 * <li><0 - 没有修饰性成分</li>
	 * </ul>
	 */
	private int immediatelyAfterModifyProperty = 0x0;

	/**
	 * 前置单词之前是紧邻主体成分，所谓的主体成分是指针对主语后补语、补语或者宾语后补语之前紧邻着主语、谓语或者宾语:<br/>
	 * <ul>
	 * <li>>0 - 有主体成分</li>
	 * <li>=0 - 不检查</li>
	 * <li><0 - 没有主体成分</li>
	 * </ul>
	 */
	private int immediatelyAfterPrimaryProperty = 0x0;

	/**
	 * 可以在整个映射上下文环境中获取的目标检查清单所使用的key，如果同时设定了目标属性清单和当前key，则只适用目标清单
	 */
	private String useKeyOfTargetEventTypes;

	ConstaintsByScopeRelationCondition(int id) {
		super(id);
	}

	/**
	 * 设定前置单词之前紧邻修饰性成分，所谓的修饰性成分是指针对主语、谓语或者宾语之前紧邻着主语定语、状语、宾语定语。
	 * 
	 * @return 当前实例
	 */
	ConstaintsByScopeRelationCondition immediatelyAfterModifyProperty() {
		return this.immediatelyAfterModifyProperty(true);
	}

	/**
	 * 设定前置单词之前是否需要紧邻修饰性成分，所谓的修饰性成分是指针对主语、谓语或者宾语之前紧邻着主语定语、状语、宾语定语。
	 * 
	 * @param flag {@code true}表示需要紧邻修饰性成分，{@code false}表示不能紧邻修饰性成分
	 * @return 当前实例
	 */
	ConstaintsByScopeRelationCondition immediatelyAfterModifyProperty(boolean flag) {
		this.immediatelyAfterModifyProperty = flag ? 1 : -1;
		return this;
	}

	/**
	 * 设定前置单词之前紧邻主体成分，所谓的主体成分是指针对主语后补语、补语或者宾语后补语之前紧邻主语、谓语或者宾语
	 * 
	 * @return 当前实例
	 */
	ConstaintsByScopeRelationCondition immediatelyAfterPrimaryProperty() {
		return this.immediatelyAfterPrimaryProperty(true);
	}

	/**
	 * 设定前置单词之前是否需要紧邻主体成分，所谓的主体成分是指针对主语后补语、补语或者宾语后补语之前紧邻主语、谓语或者宾语
	 * 
	 * @param flag {@code true}表示需要紧邻主体成分，{@code false}表示不能紧邻主体成分
	 * @return 当前实例
	 */
	ConstaintsByScopeRelationCondition immediatelyAfterPrimaryProperty(boolean flag) {
		this.immediatelyAfterPrimaryProperty = flag ? 1 : -1;
		return this;
	}

	/**
	 * 检查前置单词之前是否紧邻修饰性成分，所谓的修饰性成分是针对主语、谓语或者宾语之前紧邻主语定语、状语或者宾语定语
	 * 
	 * @return {@code true}表示前置单词之前必须紧邻修饰性成分，{@code false}表示其它情况
	 */
	public boolean isImmediatelyAfterModifyProperty() {
		return immediatelyAfterModifyProperty > 0;
	}

	/**
	 * 检查前置单词之前是否必须不能紧跟修饰性成分，所谓的修饰性成分是针对主语、谓语或者宾语之前紧邻主语定语、状语或者宾语定语
	 * 
	 * @return {@code true}表示前置单词之前必须不能紧邻修饰性成分，{@code false}表示其它情况
	 */
	public boolean isMustNotImmediatelyAfterModifyProperty() {
		return immediatelyAfterModifyProperty < 0;
	}

	/**
	 * 检查前置单词之前是否必须紧跟主体成分，所谓的主体成分是针对主语后补语、补语或者宾语后补语之前紧邻主语、谓语或者宾语
	 * 
	 * @return {@code true}表示前置单词之前必须紧邻主体成分，{@code false}表示其它情况
	 */
	public boolean isImmediatelyAfterPrimaryProperty() {
		return immediatelyAfterPrimaryProperty > 0;
	}

	/**
	 * 检查前置单词之前是否必须不能紧跟主体成分，所谓的主体成分是针对主语后补语、补语或者宾语后补语之前紧邻主语、谓语或者宾语
	 * 
	 * @return {@code true}表示前置单词之前必须不能紧邻主体成分，{@code false}表示其它情况
	 */
	public boolean isMustNotImmediatelyAfterPrimaryProperty() {
		return immediatelyAfterPrimaryProperty < 0;
	}

	/**
	 * 设定可以在整个映射上下文环境中获取的目标检查清单所使用的key，如果通过{@link #containts(EventType...)}直接设定了目标属性清单，则当前内容不会被使用
	 * 
	 * @param key 可以在整个映射上下文环境中获取的目标检查清单所使用的key
	 * @return 当前实例
	 */
	ConstaintsByScopeRelationCondition useKeyOfTargetEventTypes(String key) {
		this.useKeyOfTargetEventTypes = key;
		return this;
	}

	/**
	 * 设定需要检查的包含内容
	 * 
	 * @param eventTypes 需要检查的包含的一个或多个属性清单
	 * @return 当前实例
	 */
	ConstaintsByScopeRelationCondition containts(EventType... eventTypes) {
		this.eventTypesCode = EventType.get(eventTypes);
		return this;
	}

	/**
	 * 设定需要检查的范围信息
	 * 
	 * @param scope 限定的检查范围信息
	 * @return 当前实例
	 */
	ConstaintsByScopeRelationCondition scope(Scope scope) {
		this.scope = scope;
		return this;
	}

	/**
	 * 获取可以在整个映射上下文环境中获取的目标检查清单所使用的key
	 * 
	 * @return key字符串，如果为{@code null}表示没有相关设定
	 */
	public String getUseKeyOfTargetEventTypes() {
		return useKeyOfTargetEventTypes;
	}

	/**
	 * 获取需要检查的范围信息
	 * 
	 * @return 限定的需要检查的范围信息
	 */
	public Scope getScope() {
		return scope;
	}

	/**
	 * 获取需要检查的包含的属性清单
	 * 
	 * @return 需要检查的包含的属性清单
	 */
	public List<EventType> getTargetEventTypeList() {
		return EventType.get(eventTypesCode);
	}
}
