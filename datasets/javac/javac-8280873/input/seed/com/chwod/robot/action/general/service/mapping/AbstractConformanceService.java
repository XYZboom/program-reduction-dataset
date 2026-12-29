package com.chwod.robot.action.general.service.mapping;

/**
 * 三态状态控制器，继承了知识点分数管理器
 * 
 * @author liuxun
 *
 */
public abstract class AbstractConformanceService<C extends AbstractConformanceService<C>>
		extends AbstractCodeService {

	private static final long serialVersionUID = -1500422851000301068L;

	/**
	 * 所有条件必须全部检查通过
	 */
	public static final short CONFORMANCE = 1;
	/**
	 * 至少有一个条件检查通过
	 */
	public static final short OPTION = 0;
	/**
	 * 所有条件检查均未通过
	 */
	public static final short NONE = -1;

	/**
	 * 条件检查的设定
	 */
	private short conformance = CONFORMANCE;

	AbstractConformanceService(int id) {
		super(id);
	}

	/**
	 * 设定条件检查的规则，只要满足至少一个条件即可
	 * 
	 * @return 当前实例
	 */
	@SuppressWarnings("unchecked")
	public C option() {
		this.setConformance(OPTION);
		return (C) this;
	}

	/**
	 * 设定条件检查规则，不满足所有条件才可以
	 * 
	 * @return 当前实例
	 */
	@SuppressWarnings("unchecked")
	public C not() {
		this.setConformance(NONE);
		return (C) this;
	}

	/**
	 * 设定条件检查规则
	 * 
	 * @param status 清参考{@link #CONFORMANCE},{@link #OPTION},{@link #NONE}
	 */
	protected void setConformance(short status) {
		this.conformance = status;
	}

	/**
	 * 是否所有条件检查均通过
	 * 
	 * @return {@code true}表示全部条件均通过，{@code false}表示其它情况
	 */
	public boolean isConformance() {
		return this.conformance == CONFORMANCE;
	}

	/**
	 * 是否至少有一个条件检查通过，如果条件检查全部通过，则一定符合当前状态
	 * 
	 * @return {@code false}表示至少有一个条件检查通过，{@code false}表示其它情况
	 */
	public boolean isOption() {
		return this.conformance == OPTION;
	}

	/**
	 * 是否所有条件检查均未通过
	 * 
	 * @return {@code false}表示所有条件检查均未通过，{@code false}表示其它情况
	 */
	public boolean isNone() {
		return this.conformance == NONE;
	}

	/**
	 * 获取条件检查状态码，清采纳靠{@link #CONFORMANCE},{@link #OPTION},{@link #NONE}
	 * 
	 * @return 状态码，
	 */
	public int getConformance() {
		return this.conformance;
	}

	/**
	 * 判断是否是完全匹配
	 * 
	 * @param conformanceCode 需要检查的是否完全匹配的代码
	 * @return {@code true}表示完全匹配，{@code false}表示其它情况
	 */
	public static boolean isConformance(int conformanceCode) {
		return CONFORMANCE == conformanceCode;
	}

	/**
	 * 判断是否是部分匹配
	 * 
	 * @param optionCode 需要检查的是否部分匹配的代码
	 * @return {@code true}表示部分匹配，{@code false}表示其它情况
	 */
	public static boolean isOption(int optionCode) {
		return OPTION == optionCode;
	}

	/**
	 * 判断是否是完全不匹配
	 * 
	 * @param optionCode 需要检查的是否完全不匹配的代码
	 * @return {@code true}表示完全不匹配，{@code false}表示其它情况
	 */
	public static boolean isNone(int noneCode) {
		return NONE == noneCode;
	}
}
