package com.chwod.robot.action.general.service.relation;

import com.chwod.robot.action.general.service.mapping.AbstractBaseService;
import com.chwod.robot.action.general.service.mapping.AbstractMapping;
import com.chwod.robot.context.enumeration.WordType;
import com.chwod.robot.context.relation.enumeration.RelationType;
import com.chwod.robot.util.Robot;

/**
 * 定义关联关系详细内容的对象，包含具体的关联关系类型，满足关联关系必须具备的条件，以及后续可以处理的内容等。
 * 
 * @author liuxun
 *
 */
public class RelationMapping extends AbstractMapping<RelationCondition, RelationAction, RelationMapping> {

	private static final long serialVersionUID = -5914118692294028495L;

	/**
	 * 最后定性的代表一个或多个关联关系的数字代码
	 */
	private RelationType relationType;

	/**
	 * 定性的关联关系下前一个单词的词性
	 */
	private WordType firstWordType;

	/**
	 * 定性的关联关系下后一个单词的词性
	 */
	private WordType lastWordType;

	/**
	 * 初始化一个关联关系映射关系，并设定id，id主要用来识别不同的映射，不具备唯一性
	 * 
	 * @param id 映射id
	 */
	RelationMapping(int id) {
		super(id);
	}

	/**
	 * 设定当前关联关系
	 * 
	 * @param relationTypes 需要设定的关联关系
	 * @return 当前实例
	 */
	RelationMapping relationType(RelationType relationType) {
		this.relationType = relationType;
		return this;
	}

	/**
	 * 设定前置单词在当前关联关系下的词性
	 * 
	 * @param wordType 要设定的词性
	 * @return 当前实例
	 */
	RelationMapping first(WordType wordType) {
		this.firstWordType = wordType;
		return this;
	}

	/**
	 * 设定后置单词在当前关联关系下的词性
	 * 
	 * @param wordType 要设定的词性
	 * @return 当前实例
	 */
	RelationMapping last(WordType wordType) {
		this.lastWordType = wordType;
		return this;
	}

	/**
	 * 获取定性的关联关系，如果没有找到，则尝试获取上一层的关联关系
	 * 
	 * @return 关联关系，如果没有则返回{@code null}
	 */
	public RelationType getRelationType() {
		if (this.relationType == null) {
			AbstractBaseService parent = this.getParent();
			if (parent != null && parent instanceof RelationMapping) {
				return ((RelationMapping) parent).getRelationType();
			}
		}
		return this.relationType;
	}

	/**
	 * 获取前置单词词性
	 * 
	 * @return 前置单词词性
	 */
	public WordType getFirstWordType() {
		if (this.firstWordType == null) {
			AbstractBaseService parent = this.getParent();
			if (parent != null && parent instanceof RelationMapping) {
				return ((RelationMapping) parent).getFirstWordType();
			}
		}
		return firstWordType;
	}

	/**
	 * 获取后置单词词性
	 * 
	 * @return 后置单词词性
	 */
	public WordType getLastWordType() {
		if (this.lastWordType == null) {
			AbstractBaseService parent = this.getParent();
			if (parent != null && parent instanceof RelationMapping) {
				return ((RelationMapping) parent).getLastWordType();
			}
		}
		return lastWordType;
	}

	@Override
	protected final String getInstancePrefix() {
		return Robot.R;
	}
}
