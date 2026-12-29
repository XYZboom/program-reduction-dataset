package com.chwod.robot.action.general.service.relation;

/**
 * 重置关联关系的操作
 * 
 * @author liuxun
 *
 */
public class ResetFollowRelationAction extends RelationAction {

	private static final long serialVersionUID = 5141860554036548549L;

	/**
	 * 重置操作的方向： {@code true} - 默认重置跟随目标，即断开当前的跟随关系,<br>
	 * {@code false} - 表示断开后续的跟随关系
	 */
	private boolean resetFollowing = true;

	/**
	 * 操作的单词位置
	 */
	private int position = -1;

	/**
	 * 使用保存在上下文环境中定义的key所对应的位置信息，其内容必须是位置信息。<br/>
	 * 
	 * 如果{@link #position}明确指定了位置信息，则当前信息将被忽略。
	 */
	private String useKeyOfResetWordPosition;

	ResetFollowRelationAction(int id) {
		super(id);
	}

	/**
	 * 设定在上下文环境中查找的位置信息所对应的主键。主键所对应的内容必须是合法有效得多位置信息
	 * 
	 * @param key 要设定的主键
	 * @return 当前实例
	 */
	ResetFollowRelationAction useKeyOfResetWordPosition(String key) {
		this.useKeyOfResetWordPosition = key;
		return this;
	}

	/**
	 * 设定需要重置的单词位置信息
	 * 
	 * @param resetPosition 要设定的单词的位置信息
	 * @return 当前实例
	 */
	ResetFollowRelationAction position(int resetPosition) {
		this.position = resetPosition;
		return this;
	}

	/**
	 * 设定为对被跟随关系操作。默认情况下对跟随关系操作
	 * 
	 * @return 当前实例
	 */
	ResetFollowRelationAction resetFollowed() {
		this.resetFollowing = false;
		return this;
	}

	/**
	 * 检查要重置的方向是向前，还是向后。
	 * 
	 * @return {@code true}表示重置跟随关系，{@code false}表示重置被跟随关系
	 */
	public boolean isResetFollowing() {
		return resetFollowing;
	}

	/**
	 * 获取要设定单词的位置信息
	 * 
	 * @return 要设定单词的位置信息
	 */
	public int getPosition() {
		return position;
	}

	/**
	 * 获取要设定单词在上下文环境中记录的位置信息所使用的主键
	 * 
	 * @return 要设定单词在上下文环境中记录的位置信息所使用的主键
	 */
	public String getUseKeyOfResetWordPosition() {
		return useKeyOfResetWordPosition;
	}
}