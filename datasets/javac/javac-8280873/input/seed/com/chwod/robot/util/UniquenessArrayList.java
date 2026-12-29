package com.chwod.robot.util;

import java.util.ArrayList;
import java.util.Collection;
import java.util.List;

/**
 * 内容不重复，并且保持先后顺序的列表对象
 * 
 * @author liuxun
 *
 * @param <E> 内容的具体类型
 */
public class UniquenessArrayList<E> extends ArrayList<E> {

	private static final long serialVersionUID = 3064379642633936125L;

	/**
	 * 初始化一个空的内容不重复的清单对象
	 */
	public UniquenessArrayList() {
	}

	/**
	 * 充实话一个内容不重复的清单
	 * 
	 * @param c 给定的一个或多个需要初始化的内容
	 */
	public UniquenessArrayList(Collection<? extends E> c) {
		super(RobotUtils.removeDuplicateItems(c));
	}

	/**
	 * 充实话一个内容不重复的清单
	 * 
	 * @param c 给定的一个或多个需要初始化的内容
	 */
	@SafeVarargs
	public UniquenessArrayList(E... c) {
		this(RobotUtils.asList(c));
	}

	/**
	 * 便捷用法.获取清单中的第一个内容.<br/>
	 * 
	 * @return 清单中的第一个内容
	 */
	public E getFirst() {
		return this.size() > 0 ? this.get(0) : null;
	}

	/**
	 * 便捷用法.获取清单中的最后一个内容.<br/>
	 * 
	 * @return 清单中的最后一个内容
	 */
	public E getLast() {
		return this.size() > 0 ? this.get(this.size() - 1) : null;
	}

	/**
	 * 一次性添加多个内容
	 * 
	 * @param e 要添加的内容
	 * @return {@code true}表示有内容添加,{@code false}表示当前清单无变化
	 */
	public boolean addAll(@SuppressWarnings("unchecked") E... e) {
		return this.addAll(RobotUtils.asList(e));
	}

	@Override
	public boolean add(E e) {
		if (e == null) {
			return false;
		}
		if (this.contains(e)) {
			return false;
		}
		return super.add(e);
	}

	@Override
	public void add(int index, E element) {
		if (!this.contains(element))
			super.add(index, element);
	}

	@Override
	public boolean addAll(Collection<? extends E> c) {
		return false;
	}

	@Override
	public boolean addAll(int index, Collection<? extends E> c) {
		return false;
	}
}
