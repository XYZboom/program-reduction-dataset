package com.chwod.robot.action.general.service.mapping;

import java.util.ArrayList;
import java.util.Collection;
import java.util.List;

import com.chwod.robot.util.RobotUtils;

/**
 * 操作相关的映射关系，继承了条件映射
 * 
 * @author liuxun
 *
 */
@SuppressWarnings("unchecked")
public abstract class AbstractActionService<C extends AbstractCondition<C>, A extends AbstractAction<A>, S extends AbstractActionService<C, A, S>>
		extends AbstractConditionService<C, S> {

	private static final long serialVersionUID = 7187457874975408857L;

	/**
	 * 当符合要求时，一个或多个需要执行的动作或者操作
	 */
	private List<A> actions;

	/**
	 * 当不符合要求时，需要执行的一个或多个动作或者操作
	 */
	private List<A> unmetActions;

	/**
	 * 初始化一个含有操作的映射关系，并设定id，id主要用来识别不同的映射，不具备唯一性
	 * 
	 * @param id 映射id
	 */
	protected AbstractActionService(int id) {
		super(id);
	}

	/**
	 * 设定一个或多个需要执行的操作
	 * 
	 * @param actions 一个或多个操作
	 * @return 当前实例
	 */
	public S actions(A... actions) {
		this.addAction(actions);
		return (S) this;
	}

	/**
	 * 在不满足条件检查的要求下需要执行的一个或多个操作
	 * 
	 * @param actions 一个或多个操作
	 * @return 当前实例
	 */
	public S uActions(A... actions) {
		this.addUnmetAction(actions);
		return (S) this;
	}

	/**
	 * 添加一个或多个操作
	 * 
	 * @param actions 一个或多个操作
	 */
	protected void addAction(A... actions) {
		this.addAction(RobotUtils.asList(actions));
	}

	/**
	 * 添加一个或多个操作
	 * 
	 * @param actions 一个或多个操作
	 */
	protected void addAction(Collection<A> actions) {
	}

	/**
	 * 在不满足条件要求的情况下添加可使用的一个或多个操作或动作
	 * 
	 * @param actions 一个或多个操作或动作
	 */
	protected void addUnmetAction(A... actions) {
		this.addUnmetAction(RobotUtils.asList(actions));
	}

	/**
	 * 在不满足条件要求的情况下添加可使用的一个或多个操作或动作
	 * 
	 * @param actions 一个或多个操作或动作
	 */
	protected void addUnmetAction(Collection<A> actions) {
	}

	/**
	 * 获取所有在满足条件要求的情况下可执行的操作清单
	 * 
	 * @return 操作清单
	 */
	public List<A> getActions() {
		return actions;
	}

	/**
	 * 获取所有在不满足条件要求的情况下可执行的操作清单
	 * 
	 * @return 操作清单
	 */
	public List<A> getUnmetActions() {
		return unmetActions;
	}

	/**
	 * 按照条件要求获取所有可执行操作清单
	 * 
	 * @return 操作清单
	 */
	public List<A> getMeetActions() {
		return this.isMeet() ? this.getActions() : this.getUnmetActions();
	}

	/**
	 * 获取所有当前映射和子映射中所有可操作列表(不包含不符合条件的操作和子映射)
	 * 
	 * @return 操作清单，如果没有，则返回{@code null}
	 */
	public List<A> getAllMeetActions() {
		return null;
	}
}
