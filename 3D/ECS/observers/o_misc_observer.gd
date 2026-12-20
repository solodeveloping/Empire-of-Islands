extends Observer
class_name O_MiscObserver

# Info: add generic commands here

func sub_observers() -> Array[Array]:
	return [
		[
			q.with_any([
				C_ForECSEvents,
			]).on_event(ECSEvents.ADD_COMPONENT_TO_ENTITY_REQUESTED),
			_on_add_component_to_entity_requested
		],
		[
			# FIXME: find a generic with_*
			q.with_any([
				C_ForECSEvents,
			]).on_event(ECSEvents.ADD_COMPONENTS_TO_ENTITY_REQUESTED),
			_on_add_components_to_entity_requested
		],
		[
			# FIXME: find a generic with_*
			q.with_any([
				C_ForECSEvents,
			]).on_event(ECSEvents.ADD_RELATIONSHIP_TO_ENTITY_REQUESTED),
			_on_add_relationship_to_entity_requested
		],
	]

func _on_add_component_to_entity_requested(
	_event: Variant,
	_entity: Entity,
	## data.entity
	## data.component
	data: Variant
) -> void:
	cmd.add_component(data.entity, data.component)

func _on_add_components_to_entity_requested(
	_event: Variant,
	_entity: Entity,
	## data.entity
	## data.components
	data: Variant
) -> void:
	#print("_on_add_components_to_entity_requested %s" % [
		#data.entity.name,
	#])
	cmd.add_components(data.entity, data.components)

func _on_add_relationship_to_entity_requested(
	_event: Variant,
	_entity: Entity,
	## data.entity
	## data.relationship
	data: Variant,
) -> void:
	var entity: Entity = data.entity
	var relationship: Relationship = data.relationship
	cmd.add_relationship(
		entity,
		relationship
	)
