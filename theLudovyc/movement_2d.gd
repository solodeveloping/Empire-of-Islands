extends Node2D
class_name Movement2D

@onready var event_bus: EventBus = %EventBus

# Info: this is the factions that the local player
# is allowed to move
var allowed_to_move_faction_ids: Array[int] = []

## For now it's [Ship2D_ECS]
var selected_entity: Entity
var can_move_selected_ship: bool = false

func _ready() -> void:
	event_bus.send_selection_changed.connect(
		_on_event_bus_send_selection_changed
	)

func _process(_delta: float) -> void:
	if !selected_entity:
		return
	if !can_move_selected_ship:
		return
	if Input.is_action_just_pressed("right_click"):
		#print("right_click")
		var position_ = get_global_mouse_position()
		#selected_entity.set_movement_target(position_)
		
		var c_health: C_Health = selected_entity.get_component(
			C_Health
		)
		if c_health.current <= 0:
			print("c_health.current <= 0")
			return
		
		var components: Array = []
		
		# TODO: check if visible
		
		# TODO: make an util for this
		var circle := CircleShape2D.new()
		# TODO: make it a setting
		circle.radius = 50.0
		
		var query := PhysicsShapeQueryParameters2D.new()
		query.shape = circle
		query.transform = Transform2D(0.0, position_)
		query.collision_mask = Global.physics_units_layers_2d
		# should be area because body might be too small
		query.collide_with_areas = true
		query.collide_with_bodies = false
		
		var found_target: bool = false
		var hits: Array[Dictionary] = get_world_2d().direct_space_state.intersect_shape(
			query
		)
		for hit in hits:
			print("hit %s" % [
				hit.collider.get_path(),
			])
			var parent_ = hit.collider.get_parent() as Entity
			if parent_:
				var r_faction = parent_.get_relationship(
					Rels.belongs_to_faction
				)
				if !r_faction or !r_faction.target:
					push_error("no faction")
					continue
				var target_c_faction: C_Faction = r_faction.target.get_component(
					C_Faction
				)
				# TODO: make a method out of this
				#var relation: FactionRelationDef = Global.local_player_c_faction.relationships[target_c_faction.faction_id]
				#if relation.get_relation_type() != FactionRelationDef.RelationType.Hostile:
					#print("relationship is not hostile %s %s %s" % [
						#selected_entity.name,
						#parent_.name,
						#relation.relation_value,
					#])
					#continue
				
				print("found target")
				
				found_target = true
				
				selected_entity.set_meta("aggro_target", parent_)
				
				if !selected_entity.has_component(C_HasAggro):
					components.push_back(C_HasAggro.new())
				
				if selected_entity.has_component(C_GainSpeedWhenAggroing):
					# TODO: something better
					# once we have slows
					var c_gain: C_GainSpeedWhenAggroing = selected_entity.get_component(
						C_GainSpeedWhenAggroing
					)
					var c_movement: C_Movement = selected_entity.get_component(
						C_Movement
					)
					c_movement.speed += c_gain.speed_gain
				
				if selected_entity.has_component(C_NavigationDestination2D):
					var c_dest: C_NavigationDestination2D = selected_entity.get_component(
						C_NavigationDestination2D
					)
					c_dest.target = parent_.global_position
				else:
					components.push_back(
						C_NavigationDestination2D.new(parent_.global_position)
					)
				
				break
				
		
		# TODO: implement this for 2D
		# TODO: only possible with Raycast?
		#var collider: Node3D = raycast_result["collider"]
		#var _collider_as_entity = collider as Variant as Entity
		#if _collider_as_entity:
			#print("something is entity")
			#if _collider_as_entity.has_component(
				#C_IsLoot
			#):
				#print("clicked on loot")
				#ECS.world.emit_event(
					#ECSEvents.ADD_COMPONENT_TO_ENTITY_REQUESTED,
					#selected_ship,
					#{
						#"component": C_LookingForLoot.new(),
					#}
				#)
			#elif _collider_as_entity.has_component(C_PopUnit):
				#print("clicked on pop unit")
		#elif collider.get_parent() is Entity:
			#print("something is entity")
			#var entity: Entity = collider.get_parent()
			#if entity.has_component(
				#C_IsLoot
			#):
				#print("clicked on loot (2)")
				#ECS.world.emit_event(
					#ECSEvents.ADD_COMPONENT_TO_ENTITY_REQUESTED,
					#selected_ship,
					#{
						#"component": C_LookingForLoot.new(),
					#}
				#)
			#elif entity.has_component(C_PopUnit):
				#print("clicked on pop unit")
		#else:
			#print("not an entity")
			#pass
		
		if !found_target:
			var dest: C_NavigationDestination2D = selected_entity.get_component(
				C_NavigationDestination2D
			)
			if dest:
				dest.target = position_
			else:
				var target: C_NavigationDestination2D = C_NavigationDestination2D.new(
					position_
				)
				components.push_back(target)
		
		print("add components %s" % [
			components.size(),
		])
		ECSEvents.emit_event(
			ECSEvents.ADD_COMPONENTS_TO_ENTITY_REQUESTED,
			{
				"entity": selected_entity,
				"components": components,
			}
		)
	# Not the right place?
	#if Input.is_action_just_pressed("left_click"):
		#_deselect_ship()

func _deselect_ship():
	# This is recursive somewhat
	event_bus.send_ecs_ship_deselected.emit(selected_entity)
	selected_entity = null

func _on_event_bus_send_selection_changed(
	entity: Entity,
):
	if entity:
		print("Movement2D:_on_event_bus_send_selection_changed %s" % [
			entity.get_path(),
		])
	else:
		print("Movement2D:_on_event_bus_send_selection_changed %s" % [
			null,
		])
	if !entity:
		print("!entity")
		selected_entity = null
		return
	
	var r_faction = entity.get_relationship(
		Rels.belongs_to_faction
	)
	if !r_faction or !r_faction.target:
		push_error("no faction")
		return
	
	var c_faction: C_Faction = r_faction.target.get_component(
		C_Faction
	)
	if c_faction.faction_id in allowed_to_move_faction_ids:
		can_move_selected_ship = true
	else:
		can_move_selected_ship = false
		print("can_move_selected_ship = false")
		return
	
	var c_movement: C_Movement = entity.get_component(
		C_Movement
	)
	if !c_movement:
		print("!c_movement")
		return
	
	print("selecting")
	selected_entity = entity
	

# FIXME: not a fan of having to bind multiple things
# Should have one even ideally
func _on_event_bus_send_building_selected(
	_building
):
	# Info: If something else is select, we set this to null
	selected_entity = null

func _on_event_bus_send_natural_resource_selected(
	_natural_resource
):
	selected_entity = null

func _on_event_bus_send_ecs_ship_selected(
	entity: Entity
):
	selected_entity = entity
	
	var r_faction = selected_entity.get_relationship(
		Rels.belongs_to_faction
	)
	if !r_faction or !r_faction.target:
		push_error("no faction")
		return
	
	var c_faction: C_Faction = r_faction.target.get_component(
		C_Faction
	)
	if c_faction.faction_id in allowed_to_move_faction_ids:
		can_move_selected_ship = true
	else:
		can_move_selected_ship = false
	

func _on_event_bus_send_ecs_ship_deselected(
	_entity: Entity
):
	selected_entity = null
