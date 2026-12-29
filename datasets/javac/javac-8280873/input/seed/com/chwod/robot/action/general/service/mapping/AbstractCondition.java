package com.chwod.robot.action.general.service.mapping;

/**
 * 条件的基础类，继承了三态控制器
 * 
 * @author liuxun
 *
 */
public abstract class AbstractCondition<C extends AbstractCondition<C>> extends AbstractActionConditionService<C> {

	private static final long serialVersionUID = -6551447283635957334L;

	/**
	 * 初始化条件对象，并设定id，当前id不具备唯一性
	 * 
	 * @param id 条件id
	 */
	protected AbstractCondition(int id) {
		super(id);
	}

	@Override
	protected final String getInstanceName() {
		return CONDITION;
	}
}
