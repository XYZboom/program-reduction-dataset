package com.chwod.robot.action.general.service.mapping;


/**
 * 鏉′欢(Condition)鍜屾搷浣�(Action)閫氱敤鎶借薄绫�
 * 
 * @author liuxun
 *
 */
public abstract class AbstractActionConditionService<A extends AbstractActionConditionService<A>>
		extends AbstractConformanceService<A> {

	private static final long serialVersionUID = -7324840288222682517L;

	AbstractActionConditionService(int id) {
		super(id);
	}

	@Override
	public final void set(String key, Object value) {
	}

	@Override
	public final <T> T get(String key) {
		AbstractBaseService parent = this.getParent();
		if (parent != null)
			return parent.get(key);
		return null;
	}

}
