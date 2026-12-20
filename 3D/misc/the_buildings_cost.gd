extends Node
class_name TheBuildingsCost

# FIXME: use a typed object
# TODO: reorder with gold first

# Info: we are doing array of ints for now
var costs: Dictionary[int, Array] = {}

func get_building_costs(building_id: int) -> Array:
	if costs.has(building_id):
		var cost: Array = costs.get(building_id)
		return cost.duplicate(true)
	return []

## Only for the local player
func get_building_costs_with_availability(
	building_id: int,
	extra_gold_cost: int = 0,
) -> Array:
	if costs.has(building_id):
		var added_gold: bool = false
		var cost_: Array = costs.get(building_id).duplicate(true)
		for cost: Array in cost_:
			var has_resource: bool = false
			if cost[0] == Resources.Types.Gold:
				if extra_gold_cost > 0:
					cost[1] += extra_gold_cost
					added_gold = true
				has_resource = cost[1] <= Global.local_player_c_faction.gold_count
			else:
				has_resource = Global.local_player_storage.has_at_least(
					cost[0],
					cost[1]
				)
			cost.push_back(
				has_resource
			)
		if !added_gold and extra_gold_cost > 0:
			var gold_cost: Array = [
				Resources.Types.Gold,
				extra_gold_cost,
				extra_gold_cost <= Global.local_player_c_faction.gold_count
			]
			cost_.push_front(gold_cost)
		
		return cost_
			
	return []
	
## Only for the local player
func get_building_costs_with_availability2(
	building_id: int,
	extra_gold_cost: int = 0,
) -> BuildingBuildCost:
	var result: BuildingBuildCost = BuildingBuildCost.new()
	result.has_all_the_resources = true
	
	if costs.has(building_id):
		var added_gold: bool = false
		var cost_: Array = costs.get(building_id).duplicate(true)
		for cost: Array in cost_:
			var has_resource: bool = false
			if cost[0] == Resources.Types.Gold:
				if extra_gold_cost > 0:
					cost[1] += extra_gold_cost
					added_gold = true
				has_resource = cost[1] <= Global.local_player_c_faction.gold_count
			else:
				has_resource = Global.local_player_storage.has_at_least(
					cost[0],
					-cost[1]
				)
			
			result.costs.push_back(
				CostAndAvailability.new(
					cost[0],
					-cost[1],
					has_resource,
				)
			)
			
			if !has_resource:
				result.has_all_the_resources = false
			
		if !added_gold and extra_gold_cost > 0:
			var has_resource: bool = extra_gold_cost <= Global.local_player_c_faction.gold_count
			
			result.costs.push_front(
				CostAndAvailability.new(
					Resources.Types.Gold,
					-extra_gold_cost,
					has_resource,
				)
			)
			
			if !has_resource:
				result.has_all_the_resources = false
		
		return result
			
	return result

func has_resources(
	building_id: int
) -> bool:
	if costs.has(building_id):
		var cost_: Array = costs.get(building_id)
		var has_all_resources: bool = true
		for cost: Array in cost_:
			var has_resource: bool = false
			if cost[0] == Resources.Types.Gold:
				has_resource = cost[1] <= Global.local_player_c_faction.gold_count
			else:
				has_resource = Global.local_player_storage.has_at_least(
					cost[0],
					cost[1]
				)
			
			if !has_resource:
				has_all_resources = false
				break
		return has_all_resources
	return false

func set_costs(
	building_list: BuildingListDefinition,
):
	costs = {}
	for building_key in building_list.builtin_buildings.keys():
		var building: BuildingDefinition = building_list.builtin_buildings.get(
			building_key
		)
		var building_costs: Array = []
		for cost in building.costs:
			building_costs.push_back([
				cost.resource,
				cost.cost,
			])
		costs.set(building_key, building_costs)
	for building_key in building_list.extra_buildings.keys():
		var building: BuildingDefinition = building_list.builtin_buildings.get(
			building_key
		)
		var building_costs: Array = []
		for cost in building.costs:
			building_costs.push_back([
				cost.resource,
				cost.cost,
			])
		costs.set(building_key, building_costs)

	if costs.is_empty():
		push_error("no costs were set")
	
	_verify_buildings_settings(building_list)
	

func _verify_buildings_settings(
	building_list: BuildingListDefinition,
):
	for building_key in building_list.builtin_buildings.keys():
		var building: BuildingDefinition = building_list.builtin_buildings.get(
			building_key
		)
		var _name = Buildings.get_building_name(
			building_key
		)
		if building.scene == null:
			printerr("scene of building is null %s %s" % [
				building_key,
				_name,
			])
		if building.scene_2d == null:
			printerr("scene_2d of building is null %s %s" % [
				building_key,
				_name,
			])
		if building.costs == null or building.costs.is_empty():
			printerr("scene of building is null or empty %s %s" % [
				building_key,
				_name,
			])

	for building_key in building_list.extra_buildings.keys():
		var building: BuildingDefinition = building_list.extra_buildings.get(
			building_key
		)
		# TODO: name for extra buildings
		#var _name = Buildings.get_building_name(
			#building_key
		#)
		if building.scene == null:
			printerr("scene of building is null %s" % [
				building_key,
				#_name,
			])
		if building.scene_2d == null:
			printerr("scene_2d of building is null %s" % [
				building_key,
				#_name,
			])
		if building.costs == null or building.costs.is_empty():
			printerr("scene of building is null or empty %s" % [
				building_key,
				#_name,
			])
