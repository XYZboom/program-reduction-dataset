package com.chwod.robot.action.general.service.mapping;

import java.util.ArrayList;
import java.util.Collection;
import java.util.List;

import com.chwod.robot.util.RobotUtils;

/**
 * 条件相关的映射关系
 * 
 * @author liuxun
 *
 * @param <C> 条件具体类型
 * @param <S> 子映射的具体类型
 */
@SuppressWarnings({ "unchecked" })
public abstract class AbstractConditionService<C extends AbstractCondition<C>, S extends AbstractConditionService<C, S>>
		extends AbstractDataService<S> {

	private static final long serialVersionUID = 9070048585249654593L;

	/**
	 * 一个或多个条件，如贵没有任何条件，则不对条件进行检查，即符合要求
	 */
	private List<C> conditions;

	/**
	 * 初始化一个含有条件的映射关系，并设定id，id主要用来识别不同的映射，不具备唯一性
	 * 
	 * @param id 映射id
	 */
	protected AbstractConditionService(int id) {
		super(id);
	}

	/**
	 * 设定一个或多个检查条件
	 * 
	 * @param conditions 一个或多个检查条件
	 * @return 当前实例
	 */
	public S conditions(C... conditions) {
		this.addCondition(conditions);
		return (S) this;
	}

	/**
	 * 添加一个或多个条件
	 * 
	 * @param conditions 一个或多个条件
	 */
	protected void addCondition(C... conditions) {
		this.addCondition(RobotUtils.asList(conditions));
	}

	/**
	 * 添加一个或多个条件
	 * 
	 * @param conditions 一个或多个条件
	 */
	protected void addCondition(Collection<C> conditions) {
	}

	/**
	 * 获取所有条件清单
	 * 
	 * @return 条件清单
	 */
	public List<C> getConditions() {
		return conditions;
	}
}
