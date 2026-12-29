package com.chwod.robot.action.general.service.mapping;

import java.util.HashMap;
import java.util.Map;

import com.chwod.robot.util.RobotUtils;

/**
 * 数据共享，可以在不同的映射(Mapping)、条件(Condition)和操作(Action)中传递和共享数据，以避免某些重复的数据获取或逻辑运算
 * 
 * @author liuxun
 *
 */
public abstract class AbstractDataService<S extends AbstractDataService<S>> extends AbstractHierarchyService<S> {

	private static final long serialVersionUID = -6423318556912540498L;

	private Map<String, Object> data;

	protected AbstractDataService(int id) {
		super(id);
	}

	/**
	 * 添加内容到最顶层映射中，用于共享或数据传递
	 * 
	 * @param key   有唯一标识的key
	 * @param value 对应内容
	 */
	@Override
	public final void set(String key, Object value) {
	}

	/**
	 * 根据给定key获取共享或传递的内容
	 * 
	 * @param <T> 内容的具体类型
	 * @param key 要获取的数据主键
	 * @return key对应的具体内容
	 */
	@Override
	@SuppressWarnings("unchecked")
	public final <T> T get(String key) {
		AbstractBaseService parent = this.getParent();
		if (parent != null) {
			return parent.get(key);
		}
		if (RobotUtils.isBlank(this.data) || !this.data.containsKey(key)) {
			return null;
		}
		return (T) this.data.get(key);
	}
}
