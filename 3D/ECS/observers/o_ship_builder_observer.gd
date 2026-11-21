extends Observer
class_name O_ShipBuilderObserver

var event_bus: EventBus

func _ready() -> void:
	var current_scene = get_tree().current_scene
	if current_scene.has_node("%EventBus"):
		event_bus = current_scene.get_node("%EventBus")

func sub_observers() -> Array[Array]:
	return [
		[
			q.with_all([C_ForECSEvents]).on_event(
				ECSEvents.BUILD_SHIP_REQUESTED
			),
			_on_build_ship_requested
		],
		[
			q.with_all([C_ForECSEvents]).on_event(
				ECSEvents.CANCEL_BUILD_SHIP_REQUESTED
			),
			_on_cancel_build_ship_requested
		],
	]

func _on_build_ship_requested(
	_event: Variant,
	_entity: Entity,
	data: Variant,
	#"ship_builder": Entity,
	#"ship_type": int,
) -> void:
	print("_on_build_ship_requested")
	var ship_builder: Entity = data["ship_builder"]
	var ship_type: int = data["ship_type"]
	
	var has_resources: bool = true
	for cost in Global.ship_definitions[ship_type].costs:
		if cost.resource == Resources.Types.Gold:
			if Global.local_player_c_faction.gold_count < cost.cost:
				has_resources = false
				break
			continue
		
		var has_resource = Global.local_player_storage.has_at_least(
			cost.resource,
			cost.cost
		)
		if !has_resource:
			has_resources = false
			break
	
	if !has_resources:
		return
	
	for cost in Global.ship_definitions[ship_type].costs:
		if cost.resource == Resources.Types.Gold:
			Global.local_player_c_faction.gold_count -= cost.cost
			
			#if Global.local_player_c_faction.gold_count < 0:
				#Global.local_player_c_faction.gold_count = 0
			
			event_bus.money_updated.emit(
				Global.local_player_c_faction.gold_count
			)
			
			continue
		
		var result = Global.local_player_storage.take_at_least(
			cost.resource,
			cost.cost
		)
		if !result.successful:
			push_error("!result.successful")
			return
		
		var current = Global.local_player_storage.get_storage(
			cost.resource,
		)
		
		event_bus.send_resource_updated.emit(
			current.item_id,
			current.quantity,
		)
		
	
	if ship_builder.has_component(C_ShipProduction):
		var queue: C_ShipProductionQueue = ship_builder.get_component(
			C_ShipProductionQueue
		)
		if queue == null:
			queue = C_ShipProductionQueue.new()
			cmd.add_component(
				ship_builder,
				queue
			)
		queue.queue.push_back(
			ShipToBuildDef.new(
				ship_type,
				10,
			)
		)
	else:
		cmd.add_component(
			ship_builder,
			C_ShipProduction.new(
				ship_type,
				10,
			)
		)
	

func _on_cancel_build_ship_requested(
	_event: Variant,
	_entity: Entity,
	data: Variant,
	#"ship_builder": Entity,
	#"c_ship_production": C_ShipProduction,
	#"ship_to_build_index": ship_to_build_index,
	#"ship_to_build_def": ShipToBuildDef,
) -> void:
	print("_on_cancel_build_ship_requested")
	var ship_builder: Entity = data["ship_builder"]
	# either this
	var c_ship_production: C_ShipProduction = data["c_ship_production"]
	# or these 2
	var ship_to_build_index: int = data["ship_to_build_index"]
	var ship_to_build_def: ShipToBuildDef = data["ship_to_build_def"]
	
	if c_ship_production:
		# TODO: could have proportional refund as an option
		#var full_refund: bool = false
		
		if is_equal_approx(0, c_ship_production.time):
			#full_refund = true
			_refund_ship_costs(
				c_ship_production.ship_type,
			)
		
		cmd.remove_component(
			ship_builder,
			c_ship_production
		)
		return
		
	var c_ship_production_queue: C_ShipProductionQueue = ship_builder.get_component(
		C_ShipProductionQueue,
	)
	if c_ship_production_queue:
		_refund_ship_costs(
			ship_to_build_def.ship_type,
		)
		
		c_ship_production_queue.queue.remove_at(ship_to_build_index)
		
		if c_ship_production_queue.queue.is_empty():
			cmd.remove_component(
				ship_builder,
				c_ship_production_queue
			)
	

func _refund_ship_costs(
	ship_type: int,
):
	for cost: CostDefinition in Global.ship_definitions[ship_type].costs:
		if cost.resource == Resources.Types.Gold:
			Global.local_player_c_faction.gold_count += cost.cost
			
			event_bus.money_updated.emit(
				Global.local_player_c_faction.gold_count
			)
			
			continue
		
		var _result = Global.local_player_storage.put_as_much_as_possible(
			cost.resource,
			cost.cost
		)
		#if !result.successful:
			#continue
		
		var current = Global.local_player_storage.get_storage(
			cost.resource,
		)
		
		event_bus.send_resource_updated.emit(
			current.item_id,
			current.quantity,
		)
