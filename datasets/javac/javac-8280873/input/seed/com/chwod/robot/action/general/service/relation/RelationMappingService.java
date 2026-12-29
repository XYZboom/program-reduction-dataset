package com.chwod.robot.action.general.service.relation;

import com.chwod.robot.action.general.WordList.Scope;
import com.chwod.robot.context.enumeration.EventType;
import com.chwod.robot.context.enumeration.Punctuation;
import com.chwod.robot.context.enumeration.WordType;
import com.chwod.robot.context.relation.enumeration.RelationType;

public class RelationMappingService {

	static {
		//
		put(WordType.NOUN, WordType.NOUN, //
				mapping(8)//
						.conditions(//
								condition(1)//
										.adjacent())//
						.met(//
								mapping(1)//
										.conditions(//
												condition(1)//
														.firstSeted(EventType.OBJECT))
										.met(//
												mapping(1)//
														.conditions(//
																condition(1)//
																		.firstHasFollowTo())//
														.actions(//
																action(1)//
																		.resetFollowTo()//
																		.reset(), //
																action(2)//
																		.cloneEvent()//
																		.resetWithFirstSetedEventType()//
																		.transferToPrevType()//
																		.lastFollowFirstWithNextType())//
														.uActions(//
																action(3)//
																		.transferToPrevType()//
																		.lastFollowFirstWithNextType()))//
										.unmet(//
												mapping(2)//
														.conditions(//
																condition(1)//
																		.firstSeted(EventType.SUBJECT))//
														.met(//
																mapping(1)//
																		.conditions(//
																				condition(1)//
																						.first())
																		.met(//
																				mapping(1)//
																						.last(WordType.NOUN)//
																						.actions(//
																								action(1)//
																										.last(EventType.SUBJECT_COMPLEMENT)),
																				mapping(2)//
																						.last(WordType.NOUN)//
																						.actions(//
																								action(1)//
																										.transferToPrevType()//
																										.lastFollowFirstWithNextType()),
																				mapping(3)//
																						.conditions(//
																								condition(1)//
																										.lastIn(WordType.VERB))//
																						.last(WordType.VERB)//
																						.actions(//
																								action(1)//
																										.last(EventType.PREDICATE)))//
																		.unmet(//
																				mapping(4)//
																						.conditions(//
																								condition(1)//
																										.beforeContaints(
																												EventType.SUBJECT))
																						.met(//
																								mapping(1)//
																										.conditions(//
																												condition(
																														1)//
																																.firstImmediatelyAfterByPunctuation(
																																		Punctuation.DUNHAO))
																										.actions(//
																												action(1)//
																														.resetFollowTo()//
																														.reset())
																										.met(//
																												mapping(1)//
																														.actions(//
																																action(1)//
																																		.cloneEvent())
																														.met(//
																																mapping(1)
																																		.conditions(//
																																				condition(
																																						1)//
																																								.beforeContaints(
																																										EventType.ATTR_SUBJECT))
																																		.met(//
																																				mapping(1)//
																																						.conditions(//
																																								condition
																																										.createContaintsWordTypeByEventTypeCondition(
																																												1)
																																										.eventType(
																																												EventType.ATTR_SUBJECT)
																																										.wordType(
																																												WordType.STRUCTURAL_AUXILIARY)//
																																										.keyOfLastWordTypePosition(
																																												""))
																																						.actions(//
																																								action.createResetFollowRelationAction(
																																										1)//
																																										.resetFollowed()//
																																										.useKeyOfResetWordPosition(
																																												""))
																																						.met(//
																																								mapping(1)//
																																										.actions(//
																																												action(1)//
																																														.reset(//
																																																scope()//
																																																		.useKeyOfStartPosition(
																																																				"")//
																																																		.includeStartPosition(
																																																				false)//
																																																		.endToFirstPosition()))
																																										.met(//
																																												mapping(1)//
																																														.actions(//
																																																action(1)//
																																																		.first(EventType.ATTR_SUBJECT)//
																																																		.lastFollowFirstWithNextType()),
																																												mapping(1)//
																																														.actions(//
																																																action(1)//
																																																		.first(EventType.SUBJECT)//
																																																		.lastFollowFirstWithNextType())))))))
																						.unmet(//
																								mapping(2)//
																										.relationType(//
																												RelationType.MODIFICATION)//
																										.actions(//
																												action(1)//
																														.transferToPrevType()//
																														.lastFollowFirstWithNextType()),
																								mapping(3)//
																										.relationType(
																												RelationType.PROPERTY)//
																										.actions(//
																												action(1)//
																														.lastFollowFirstWithNextType()))))//
														.unmet(//
																mapping(3)//
																		.conditions(//
																				condition(1)//
																						.firstSeted(//
																								EventType.SUBJECT_COMPLEMENT,
																								EventType.OBJECT_COMPLEMENT))
																		.met(//
																				mapping(1)//
																						.conditions(//
																								condition(1)//
																										.firstEventTypeImmediatelyAfterPrevWord()//
																										.keyOfPrevOfFirstEventType(//
																												""))
																						.actions(//
																								RelationAction
																										.createTransferRelationAction(
																												1)//
																										.useKeyOfPrevOfFirstEventType(
																												""))//
																						.sub(//
																								mapping(1)//
																										.actions(//
																												action(1)//
																														.transferToPrevType()//
																														.lastFollowFirstWithNextType()))))))//
						.unmet(//
								mapping(2)//
										.conditions(//
												condition(1)//
														.middleContaintsOnly(Punctuation.DUNHAO))
										.actions(//
												action(1)//
														.lastFollowFirstWithSameType())));

	}

	private static void put(WordType firstWordtype, WordType lastWordType, RelationMapping... mappings) {
	}

	private static RelationCondition condition(int id) {
		return new RelationCondition(id);
	}

	private static RelationAction action(int id) {
		return new RelationAction(id);
	}

	private static RelationMapping mapping(int id) {
		return new RelationMapping(id);
	}

	private static Scope scope() {
		return new Scope();
	}

	private static class condition {

		static ContaintsWordTypeByEventTypeCondition createContaintsWordTypeByEventTypeCondition(int id) {
			return new ContaintsWordTypeByEventTypeCondition(id);
		}

		static ConstaintsByScopeRelationCondition createConstaintsByScopeRelationCondition(int id) {
			return new ConstaintsByScopeRelationCondition(id);
		}
	}

	private static class action {

		static ResetFollowRelationAction createResetFollowRelationAction(int id) {
			return new ResetFollowRelationAction(id);
		}

		static InvalidRelationAction createInvalidRelationAction(int id) {
			return new InvalidRelationAction(id);
		}

	}
}
