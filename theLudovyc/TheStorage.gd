extends Node
class_name TheStorage

var storage := {}

@onready var event_bus: EventBus = %EventBus
@onready var the_factory: TheFactory = %TheFactory
@onready var the_market: Node = %TheMarket
@onready var the_builder: Node = %TheBuilder
@onready var the_ticker: Timer = %TheTicker

func add_resource(resource_type: Resources.Types, amount: int):
	if sign(amount) < 0 and abs(amount) > storage[resource_type]:
		push_error(name, "Error: cannot consume " + str(amount) + " of " + str(resource_type))

		storage[resource_type] = 0
	else:
		if storage.has(resource_type):
			storage[resource_type] += amount
		else:
			storage[resource_type] = amount

	event_bus.send_resource_updated.emit(resource_type, storage[resource_type])

	if storage[resource_type] == 0:
		storage.erase(resource_type)


func get_resource_amount(resource_type: Resources.Types):
	if not storage.has(resource_type):
		return 0

	return storage[resource_type]


func try_to_sell_resource(resource_type: Resources.Types, amount: int) -> bool:
	if not storage.has(resource_type) or amount <= 0:
		return false

	if storage[resource_type] >= amount:
		storage[resource_type] -= amount

		event_bus.send_resource_updated.emit(resource_type, storage[resource_type])

		if storage[resource_type] == 0:
			storage.erase(resource_type)

		return true

	return false

# FIXME : exactly the same as try_to_sell_resource
func try_to_remove_resource(
	resource_type: Resources.Types,
	amount: int
) -> bool:
	if not storage.has(resource_type) or amount <= 0:
		return false

	if storage[resource_type] >= amount:
		storage[resource_type] -= amount

		event_bus.send_resource_updated.emit(resource_type, storage[resource_type])

		if storage[resource_type] == 0:
			storage.erase(resource_type)

		return true

	return false

# FUXME : this will probably spam events
func try_to_consume_resource(resource_type: Resources.Types, amount: int) -> Array[int]:
	if not storage.has(resource_type) or amount <= 0:
		return [amount, 0]
	
	var resource_cost: int = the_market.get_resource_cost(resource_type)
	storage[resource_type] -= amount
	
	if storage[resource_type] <= 0:
		var remaining = abs(storage[resource_type])
		storage[resource_type] = 0
		
		event_bus.send_resource_updated.emit(resource_type, storage[resource_type])
		
		if storage[resource_type] == 0:
			storage.erase(resource_type)
		
		return [remaining, resource_cost * (amount - remaining)]
	
	event_bus.send_resource_updated.emit(resource_type, storage[resource_type])
	
	return [0, resource_cost * amount]

func try_to_consume_most_available_food(amount: int) -> Array:
	var foods = storage.keys() \
		.filter(Resources.is_food) \
		.map(func(type): return [type, storage[type]])
	foods.sort_custom(sort_by_quantity_descending)
	
	var consumption = {}
	var money = 0
	var remaining = amount
	for food in foods:
		var type = food[0]
		var after_consume = try_to_consume_resource(type, remaining)
		# everything needed was consumed, we do it this way because it could be 0
		if after_consume[0] == 0:
			consumption[type] = remaining
			return [0, after_consume[1], consumption]
		# at this point, we still need food and the food type is exhausted
		remaining -= after_consume[0]
		consumption[type] = after_consume[0]
		# early return if we have consumed everything needed
		if remaining <= 0:
			return [abs(remaining), after_consume[1], consumption]
		
		money += after_consume[1]
	
	return [remaining, money, consumption]

func sort_by_quantity_ascending(a, b):
	if a[1] < b[1]:
		return true
	return false
	
func sort_by_quantity_descending(a, b):
	return !sort_by_quantity_ascending(a, b)

func update_global_production_rate(resource_type: Resources.Types):
	var factory_per_cycle = (
		the_factory.get_production_rate_per_tick(resource_type) * the_ticker.cycle_cooldown
	)
	var amount = factory_per_cycle + the_market.get_production_rate_per_cycle(resource_type)
	amount -= the_builder.get_consumption_per_cycle(resource_type)

	event_bus.send_resource_prodution_rate_updated.emit(
		resource_type, amount
	)


func has_resources_to_construct_building(building_cost: Array) -> bool:
	if building_cost.is_empty():
		return true

	for cost in building_cost:
		if abs(cost[1]) > storage.get(cost[0], 0):
			return false

	return true


func conclude_building_construction(building_cost: Array):
	if building_cost.is_empty():
		return

	for cost in building_cost:
		add_resource(cost[0], cost[1])


func recover_building_construction(building_id: Buildings.Ids):
	var building_cost = Buildings.get_building_cost(building_id)

	if building_cost.is_empty():
		return

	for cost in building_cost:
		add_resource(cost[0], cost[1])

func get_storage_save() -> Dictionary:
	return {"Storage":storage}
	
func load_storage_save() -> Error:
	if SaveHelper.last_loaded_data.is_empty():
		return FAILED
		
	var storage_data:Dictionary = SaveHelper.last_loaded_data.get("Storage", {})
	
	if storage_data.is_empty():
		return FAILED
	
	for resource_type_str:String in storage_data:
		add_resource(resource_type_str.to_int(), storage_data[resource_type_str])
	
	return OK
