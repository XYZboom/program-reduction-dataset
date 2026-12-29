package com.chwod.robot.action.general.service.mapping;

import java.io.Serializable;
import java.util.List;

import com.chwod.robot.context.enumeration.EventType;
import com.chwod.robot.util.RobotUtils;

/**
 * 向下提供一个包含一个或多个属性清单的集合类
 * 
 * @author liuxun
 */
public abstract class AbstractCodeService extends AbstractBaseService {

	private static final long serialVersionUID = 2226541749188781114L;

	AbstractCodeService(int id) {
		super(id);
	}

	/**
	 * 当前知识点配置信息
	 * 
	 * @author liuxun
	 *
	 */
	public static class Current extends CodeParent {

		private static final long serialVersionUID = -7232608432855591722L;

		/**
		 * 初始化一个空的当前知识点配置信息
		 */
		Current() {
		}

		/**
		 * 初始化一个直接包含一个或多个具体属性的当前知识点配置信息对象
		 * 
		 * @param eventTypes 一个或多个属性清单
		 */
		public Current(EventType... eventTypes) {
			this.add(eventTypes);
		}
	}

	/**
	 * 含有一个或多个属性清单和相关操作的基础类
	 * 
	 * @author liuxun
	 *
	 */
	protected static class CodeParent implements Serializable {

		private static final long serialVersionUID = 551589685585295881L;

		/**
		 * 代表零个或多个属性清单的数字吗
		 */
		private int code = 0x0;

		/**
		 * 添加一个或多个属性清单
		 * 
		 * @param eventTypes 一个或多个属性清单
		 */
		public void add(EventType... eventTypes) {
			if (RobotUtils.isNotBlank(eventTypes)) {
				for (EventType type : eventTypes) {
					this.code |= type.code();
				}
			}
		}

		/**
		 * 添加一个或多个属性清单
		 * 
		 * @param eventTypes 一个或多个属性清单
		 */
		public void add(List<EventType> eventTypes) {
			if (RobotUtils.isNotBlank(eventTypes)) {
				for (EventType type : eventTypes) {
					this.code |= type.code();
				}
			}
		}

		/**
		 * 获取所有的属性清单
		 * 
		 * @return 属性清单，如果没有则返回{@code null}
		 */
		public List<EventType> getEventTypes() {
			return EventType.get(this.code);
		}
	}
}
