package com.chwod.robot.action.general.service.mapping;

import java.util.ArrayList;
import java.util.Collection;
import java.util.List;

import com.chwod.robot.util.RobotUtils;

/**
 * 层级服务，包含状态控制和上下级关系
 * 
 * @author liuxun
 *
 * @param <H> 映射的具体类型
 */
@SuppressWarnings("unchecked")
public abstract class AbstractHierarchyService<H extends AbstractHierarchyService<H>>
		extends AbstractConformanceService<H> {

	private static final long serialVersionUID = 9070048585249654593L;

	/**
	 * 是否满足所有要求，{@code true}表示满足条件，结果有效，{@code false}表示未满足条件，或者还没有进行条件检查
	 */
	private boolean meet = false;

	/**
	 * 当符合当前要求下的进一步映射关系清单
	 */
	private List<H> metMappings;

	/**
	 * 当不符合当期要求下的进一步映射关系清单
	 */
	private List<H> unmetMappings;

	/**
	 * 无论是否符合当前要求，只要存在，则可以继续处理的映射关系清单
	 */
	private List<H> subMappings;

	/**
	 * 初始化一个映射关系，并设定id，id主要用来识别不同的映射，不具备唯一性
	 * 
	 * @param id 映射id
	 */
	protected AbstractHierarchyService(int id) {
		super(id);
	}

	/**
	 * 设定是否符合要求
	 * 
	 * @param meet {@code true}表示符合所有要求，{@code false}表示不符合所有要求，或者还未进行条件检查
	 */
	public void setMeet(boolean meet) {
		this.meet = meet;
	}

	/**
	 * 当满足当前条件下时可继续进一步映射的子映射
	 * 
	 * @param mappings 一个或多个子映射
	 * @return 当前实例
	 */
	public H met(H... mappings) {
		this.addMetMapping(mappings);
		return (H) this;
	}

	/**
	 * 在不满足当前条件时可继续处理的子映射
	 * 
	 * @param mappings 一个或多个子映射
	 * @return 当前实例
	 */
	public H unmet(H... mappings) {
		this.addUnmetMapping(mappings);
		return (H) this;
	}

	/**
	 * 无论是否符合当前要求，只要存在，则可以继续处理的映射关系清单
	 * 
	 * @param mappings 一个或多个子映射
	 * @return 当前实例
	 */
	public H sub(H... mappings) {
		this.addSubMapping(mappings);
		return (H) this;
	}

	/**
	 * 在满足条件要求的情况下添加一个或多个可进一步执行的一个或多个同类型的子映射
	 * 
	 * @param mappings 一个或多个同类型的子映射
	 */
	private void addMetMapping(H... mappings) {
		this.addMetMapping(RobotUtils.asList(mappings));
	}

	/**
	 * 在满足条件要求的情况下添加一个或多个可进一步执行的一个或多个同类型的子映射
	 * 
	 * @param mappings 一个或多个同类型的子映射
	 */
	private void addMetMapping(Collection<H> mappings) {
	}

	/**
	 * 在不满足条件要求的情况下添加一个或多个可进一步执行的一个或多个同类型的子映射
	 * 
	 * @param mappings 一个或多个同类型的子映射
	 */
	private void addUnmetMapping(H... mappings) {
		this.addUnmetMapping(RobotUtils.asList(mappings));
	}

	/**
	 * 在不满足条件要求的情况下添加一个或多个可进一步执行的一个或多个同类型的子映射
	 * 
	 * @param mappings 一个或多个同类型的子映射
	 */
	private void addUnmetMapping(Collection<H> mappings) {
	}

	/**
	 * 无论是否符合当前要求，只要存在，则可以继续处理的映射关系清单
	 * 
	 * @param mappings 一个或多个同类型的子映射
	 */
	private void addSubMapping(H... mappings) {
		this.addSubMapping(RobotUtils.asList(mappings));
	}

	/**
	 * 无论是否符合当前要求，只要存在，则可以继续处理的映射关系清单
	 * 
	 * @param mappings 一个或多个同类型的子映射
	 */
	private void addSubMapping(Collection<H> mappings) {
	}

	/**
	 * 是否符合所有要求
	 * 
	 * @return {@code true}表示符合所有要求，{@code false}表示不符合所有要求，或者还未进行条件检查
	 */
	public boolean isMeet() {
		return meet;
	}

	/**
	 * 设定不满足条件
	 */
	public void unMeet() {
		this.setMeet(false);
	}

	/**
	 * 获取所有在满足条件要求的情况下可进一步处理的子映射清单
	 * 
	 * @return 映射清单
	 */
	private List<H> getMetMappings() {
		return metMappings;
	}

	/**
	 * 获取所有不在满足条件要求的情况下可进一步处理的子映射清单
	 * 
	 * @return 映射清单
	 */
	private List<H> getUnmetMappings() {
		return unmetMappings;
	}

	/**
	 * 获取不依赖条件的可进一步处理的子映射清单
	 * 
	 * @return 映射清单
	 */
	private List<H> getSubMappings() {
		return this.subMappings;
	}

	/**
	 * 按照条件要求获取所有可进一步处理的子映射清单
	 * 
	 * @return 映射清单
	 */
	public List<H> getMeetMappings() {
		List<H> result = this.isMeet() ? this.getMetMappings() : this.getUnmetMappings();
		if (RobotUtils.isBlank(result)) {
			return this.getSubMappings();
		}
		List<H> subs = this.getSubMappings();
		if (RobotUtils.isNotBlank(subs))
			result.addAll(subs);
		return result;
	}
}
