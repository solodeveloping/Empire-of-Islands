extends Observer
class_name O_NatureMiscObserver

# Info: add generic building commands here

func sub_observers() -> Array[Array]:
	return [
		[
			q.with_all([C_ForECSEvents]).on_event(
				ECSEvents.REMOVE_BUILDING_REL_FROM_TREE_REQUESTED
			),
			_on_remove_building_rel_from_tree_requested
		],
	]

func _on_remove_building_rel_from_tree_requested(
	_event: Variant,
	_entity: Entity,
	data: Variant,
	#{
		#"tree": Entity,
		#"building": Entity,
	#}
) -> void:
	var tree: Entity = data.tree
	var building: Entity = data.building
	
	var c_slot_production: C_SlotProduction = building.get_component(
		C_SlotProduction
	)
	c_slot_production.remove_one_slot()
	
	cmd.remove_relationship(
		tree,
		Rels.belongs_to,
	)
	
	
