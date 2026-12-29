package com.chwod.robot.action.general.service.mapping;

/**
 * 操作或者动作类的基础类，继承了三态控制器
 * 
 * @author liuxun
 *
 */
@SuppressWarnings("unchecked")
public abstract class AbstractAction<A extends AbstractAction<A>> extends AbstractActionConditionService<A> {

	private static final long serialVersionUID = 1444770068152274485L;

	/**
	 * 设定是否新创建一个知识点
	 * <ul>
	 * <li>1 - 复制当前给定知识点</li>
	 * <li>0 - 需要新创建一个知识点</li>
	 * <li>-1 - 使用当前给定的知识点</li>
	 * </ul>
	 */
	private short newEvent = -1;

	/**
	 * 是否需要扩展该知识点，以将当前的知识点以不同的途径或表现方式添加为一个新的知识点，默认没有
	 */
	private boolean extendedEnabled = false;

	/**
	 * 是否是已确定知识点
	 */
	private boolean fixed = false;

	protected AbstractAction(int id) {
		super(id);
	}

	/**
	 * 允许扩展该知识点，以将当前的知识点以不同的途径或表现方式添加为一个新的知识点。
	 * 
	 * @return 当前实例
	 */
	public A extendedEnabled() {
		this.extendedEnabled = true;
		return (A) this;
	}

	/***
	 * 设定当前所处理的知识点已经完整。不再需要改动，可以直接提交。
	 * 
	 * @return 当前实例
	 */
	public A fixed() {
		this.fixed = true;
		return (A) this;
	}

	/**
	 * 检查是否需要扩展该知识点，以将当前的知识点以不同的途径或表现方式添加为一个新的知识点。
	 * 
	 * @return {@code true}表示有扩展可用，{@code false}为默认值，表示不需要扩展
	 */
	public boolean isExtendedEnabled() {
		return extendedEnabled;
	}

	/**
	 * 检查当前所处理的知识点是否已经完整，如果是，则不再进一步处理，等待提交。
	 * 
	 * @return {@code true}表示是完整知识点，{@code false}表示其它情况
	 */
	public boolean isFixed() {
		return this.fixed;
	}

	/**
	 * 配置需要创建一个新的知识点
	 * 
	 * @return 当前实例
	 */
	public A newEvent() {
		this.newEvent = 0;
		return (A) this;
	}

	/**
	 * 配置需要克隆当前的知识点
	 * 
	 * @return 当前实例
	 */
	public A cloneEvent() {
		this.newEvent = 1;
		return (A) this;
	}

	/**
	 * 检查是否新创建一个知识点
	 * 
	 * @return {@code true}表示需要新创建一个知识点
	 */
	public boolean isNewEvent() {
		return newEvent == 0;
	}

	/**
	 * 检查是否克隆当前知识点
	 * 
	 * @return {@code true}表示需要克隆当前知识点，{@code false}表示其它情况
	 */
	public boolean isCloneEvent() {
		return newEvent > 0;
	}

	@Override
	protected final String getInstanceName() {
		return ACTION;
	}
}