package com.chwod.robot.action.general.service.relation;

/**
 * 将给定属性所对应的单词进行前置
 * 
 * @author liuxun
 *
 */
public class TransferRelationAction extends RelationAction {

	private static final long serialVersionUID = 7121448835916356442L;

	/**
	 * 使用前置单词之前最近的单词属性所使用的key
	 */
	private String useKeyOfPrevOfFirstEventType;

	TransferRelationAction(int id) {
		super(id);
	}

	/**
	 * 设定使用前置单词之前最近的单词属性所使用的key
	 * 
	 * @param key 要设定的使用前置单词之前最近的单词属性所使用的key
	 * @return 当前实例
	 */
	TransferRelationAction useKeyOfPrevOfFirstEventType(String key) {
		this.useKeyOfPrevOfFirstEventType = key;
		return this;
	}

	/**
	 * 获取使用前置单词之前最近的单词属性所使用的key
	 * 
	 * @return 使用前置单词之前最近的单词属性所使用的key
	 */
	public String getUseKeyOfPrevOfFirstEventType() {
		return useKeyOfPrevOfFirstEventType;
	}
}
