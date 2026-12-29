package com.chwod.robot.action.general.service.mapping;

import java.io.Serializable;

import com.chwod.robot.util.Robot;
import com.chwod.robot.util.RobotUtils;

/**
 * 映射的抽象基类，只提供基本的id、编码和key服务等基本功能
 * 
 * @author liuxun
 *
 * @param <B>
 */
public abstract class AbstractBaseService implements Serializable {

	private static final long serialVersionUID = -2807064515227379194L;

	protected static final String MAPPING = "M";
	protected static final String CONDITION = "C";
	protected static final String ACTION = "A";

	/**
	 * 一个用来作为标记的id，不具有唯一性，只是方便区分不同内容
	 */
	private int id;

	/**
	 * 含有路径信息的编码，用来确认具体的映射，条件或者操作，有具体id形成
	 */
	private String pathName;

	/**
	 * 当前映射的上一级映射
	 */
	private AbstractBaseService parent;

	/**
	 * 初始化一个映射关系，并设定id，id主要用来识别不同映射，操作或者条件，不具备唯一性
	 * 
	 * @param id 映射id
	 */
	protected AbstractBaseService(int id) {
		this.id = id;
	}

	/**
	 * 获取映射id, id主要用来辨识不同的映射所用，并不具备唯一性
	 * 
	 * @return 映射id
	 */
	public int getId() {
		return id;
	}

	/**
	 * 获取含有路径信息的编码，用来确认具体的映射，条件或者操作
	 * 
	 * @return 含有路径信息的编码，用来确认具体的映射，条件或者操作
	 */
	public String getPathName() {
		if (pathName == null)
			pathName = this.generatePathName();
		return pathName;
	}

	/**
	 * 获取当前对象的上一级对象
	 * 
	 * @return 上一级对象
	 */
	public AbstractBaseService getParent() {
		return this.parent;
	}

	/**
	 * 设定当前对象的上一级对象
	 * 
	 * @param parent 要设定的上一级对象
	 */
	public void setParent(AbstractBaseService parent) {
		this.parent = parent;
	}

	/**
	 * 创建编码，通过具体的映射，操作或者条件的id，以及其与上层之间的关系而形成一个包含路径信息的编码
	 * 
	 * @return 含有路径信息的编码，用来确认具体的映射，条件或者操作
	 */
	private String generatePathName() {
		AbstractBaseService parent = this.getParent();
		return parent != null
				? RobotUtils.asString(parent.getPathName(),
						parent.getInstanceName() == this.getInstanceName() ? Robot.EMPTY : this.getInstanceName(),
						String.format("%02d", this.getId()))
				: RobotUtils.asString(this.getInstancePrefix(), this.getInstanceName(),
						String.format("%02d", this.getId()));
	}

	/**
	 * 获取具体的实例类型名称,是ACTION(A)或CONDITION(C)或MAPPING(M)
	 * 
	 * @return 实例的类型名称
	 */
	protected abstract String getInstanceName();

	/**
	 * 获取具体实例的前缀，主要用来在日志中体现具体类型，比如EVENT(E)相关, RELATION(R)相关
	 * 
	 * @return 具体实例前缀
	 */
	protected abstract String getInstancePrefix();

	/**
	 * 设定动态内容到最顶层映射中，用于共享或数据传递
	 * 
	 * @param key   有唯一标识的key
	 * @param value 对应内容
	 */
	public abstract void set(String key, Object value);

	/**
	 * 根据给定key获取共享或传递的内容
	 * 
	 * @param <T> 内容的具体类型
	 * @param key 要获取的数据主键
	 * @return key对应的具体内容
	 */
	public abstract <T> T get(String key);
}
