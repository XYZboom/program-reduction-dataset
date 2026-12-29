package com.chwod.robot.action.general.service.mapping;

public abstract class AbstractMapping<C extends AbstractCondition<C>, A extends AbstractAction<A>, M extends AbstractMapping<C, A, M>>
		extends AbstractActionService<C, A, M> {

	private static final long serialVersionUID = -1267516686749608866L;

	protected AbstractMapping(int id) {
		super(id);
	}

	@Override
	protected String getInstanceName() {
		return MAPPING;
	}

}
