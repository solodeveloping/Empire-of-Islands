extends Node
class_name ThePopulation2
## This is the new "ThePopulation"
## It works for the ECS version
## Might still be temporary though

@onready var o_population_observer: O_PopulationObserver = $"../World/Systems/gameplay/O_PopulationObserver"
@onready var o_building_added_observer: O_BuildingAddedObserver = $"../World/Systems/gameplay/O_BuildingAddedObserver"
@onready var o_building_removed_observer: O_BuildingRemovedObserver = $"../World/Systems/gameplay/O_BuildingRemovedObserver"
@onready var feed_system: FeedSystem = $"../World/Systems/gameplay/FeedSystem"

var event_bus: EventBus

var current_island_for_building: Entity

func _ready() -> void:
	var current_scene = get_tree().current_scene
	if current_scene.has_node(EventBus.EVENT_BUS_ID):
		event_bus = current_scene.get_node(EventBus.EVENT_BUS_ID)
		
	o_population_observer.new_pop_unit_joined.connect(
		_on_OPopulationObserver_new_pop_unit_joined
	)
	o_population_observer.pop_unit_found_work.connect(
		_on_OPopulationObserver_pop_unit_found_work
	)
	o_population_observer.pop_unit_left_work.connect(
		_on_OPopulationObserver_pop_unit_left_work
	)
	
	o_building_added_observer.housing_capacity_increased.connect(
		_on_OBuildingAddedObserver_housing_capacity_increased
	)
	o_building_added_observer.pop_unit_found_work.connect(
		_on_OBuildingAddedObserver_pop_unit_found_work
	)
	o_building_added_observer.workers_capacity_increased.connect(
		_on_OBuildingAddedObserver_workers_capacity_increased
	)
	
	o_building_removed_observer.housing_capacity_decreased.connect(
		_on_OBuildingRemovedObserver_housing_capacity_decreased
	)
	o_building_removed_observer.workers_capacity_decreased.connect(
		_on_OBuildingRemovedObserver_workers_capacity_decreased
	)
	
	feed_system.pop_units_died.connect(
		_on_FeedSystem_pop_units_died
	)
	

# FIXME: have to update it all the time
# If forget: it breaks

# TODO: we'll have to make this per city / island

# TODO : it's shit for now, worker does not work
# Need population vs needed
# FIXME: can't use population because of call to the_factory
var populations: Array[int] = [0, 0, 0, 0, 0]:
	set(value):
		populations = value
		#notify_population_updated()

var housing_capacities: Array[int] = [0, 0, 0, 0, 0]:
	set(value):
		housing_capacities = value
		#notify_housing_capacity_updated()

var workers: Array[int] = [0, 0, 0, 0, 0]:
	set(value):
		workers = value
		#notify_workers_updated()

var worker_capacities: Array[int] = [0, 0, 0, 0, 0]:
	set(value):
		worker_capacities = value
		#notify_worker_capacities_updated()

func population_increase(population_type: Populations.Types, amount: int):
	populations[population_type] += amount
	#notify_population_updated()

func population_decrease(population_type: Populations.Types, amount: int):
	populations[population_type] -= amount
	#notify_population_updated()

func notify_population_updated():
	# FIXME: should we duplicate it
	# just put a warning?
	event_bus.population_updated.emit(populations)

func housing_capacity_increase(population_type: Populations.Types, amount: int):
	housing_capacities[population_type] += amount
	#notify_housing_capacity_updated()

func housing_capacity_decrease(population_type: Populations.Types, amount: int):
	housing_capacities[population_type] -= amount
	#notify_housing_capacity_updated()

func notify_housing_capacity_updated():
	event_bus.housing_capacity_updated.emit(housing_capacities)

func workers_increase(population_type: Populations.Types, amount: int):
	workers[population_type] += amount
	#notify_workers_updated()

func workers_decrease(population_type: Populations.Types, amount: int):
	workers[population_type] -= amount
	#notify_workers_updated()

func notify_workers_updated():
	event_bus.available_workers_updated.emit(
		workers
	)

func worker_capacities_increase(population_type: Populations.Types, amount: int):
	worker_capacities[population_type] += amount
	#notify_worker_capacities_updated()

func worker_capacities_decrease(population_type: Populations.Types, amount: int):
	worker_capacities[population_type] -= amount
	#notify_worker_capacities_updated()

func notify_worker_capacities_updated():
	event_bus.worker_capacities_updated.emit(
		worker_capacities
	)

func _on_OPopulationObserver_new_pop_unit_joined(
	pop_type: int,
	island: Entity,
) -> void:
	print("Game2D:_on_OPopulationObserver_new_pop_unit_joined")
	if island == current_island_for_building:
		var summary: C_PopulationSummary = island.get_component(
			C_PopulationSummary
		)
		if summary:
			event_bus.population_updated.emit(
				summary.populations
			)
	population_increase(pop_type, 1)

func _on_OBuildingAddedObserver_housing_capacity_increased(
	pop_type: int,
	amount: int,
	island: Entity,
) -> void:
	if island == current_island_for_building:
		print("current island housing_capacity_increased")
		var summary: C_PopulationSummary = island.get_component(
			C_PopulationSummary
		)
		if summary:
			event_bus.housing_capacity_updated.emit(
				summary.housing_capacities
			)
			
	housing_capacity_increase(
		pop_type,
		amount,
	)

func _on_OBuildingAddedObserver_pop_unit_found_work(
	pop_type: int,
	island: Entity
) -> void:
	_handle_pop_unit_found_work(
		pop_type,
		island,
	)

func _on_OPopulationObserver_pop_unit_found_work(
	pop_type: int,
	island: Entity,
) -> void:
	_handle_pop_unit_found_work(
		pop_type,
		island,
	)

func _handle_pop_unit_found_work(
	pop_type: int,
	island: Entity,
):
	if island == current_island_for_building:
		print("current island workers increased")
		var summary: C_PopulationSummary = island.get_component(
			C_PopulationSummary
		)
		if summary:
			event_bus.available_workers_updated.emit(
				summary.workers
			)
	workers_increase(pop_type, 1)

# FIXME: could pass the C_PopulationSummary
func _on_OPopulationObserver_pop_unit_left_work(
	pop_type: int,
	island: Entity
) -> void:
	if island == current_island_for_building:
		print("current island workers decreased")
		var summary: C_PopulationSummary = island.get_component(
			C_PopulationSummary
		)
		if summary:
			event_bus.available_workers_updated.emit(
				summary.workers
			)
	workers_decrease(pop_type, 1)

func _on_OBuildingAddedObserver_workers_capacity_increased(
	pop_type: int,
	amount: int,
	island: Entity,
) -> void:
	if island == current_island_for_building:
		print("current island workers_capacity_increased")
		var summary: C_PopulationSummary = island.get_component(
			C_PopulationSummary
		)
		if summary:
			event_bus.worker_capacities_updated.emit(
				summary.worker_capacities
			)
		
	worker_capacities_increase(
		pop_type,
		amount,
	)

func _on_OBuildingRemovedObserver_housing_capacity_decreased(
	pop_type: int,
	amount: int,
	island: Entity
) -> void:
	if island == current_island_for_building:
		print("current island housing_capacity_decreased")
		var summary: C_PopulationSummary = island.get_component(
			C_PopulationSummary
		)
		if summary:
			event_bus.housing_capacity_updated.emit(
				summary.housing_capacities
			)
			
	housing_capacity_decrease(
		pop_type,
		amount,
	)

func _on_OBuildingRemovedObserver_workers_capacity_decreased(
	pop_type: int,
	amount: int,
	island: Entity
) -> void:
	if island == current_island_for_building:
		print("current island workers_capacity_decreased")
		var summary: C_PopulationSummary = island.get_component(
			C_PopulationSummary
		)
		if summary:
			event_bus.worker_capacities_updated.emit(
				summary.worker_capacities
			)
		
	worker_capacities_decrease(
		pop_type,
		amount,
	)

func notify_summary_changed():
	if current_island_for_building:
		var summary: C_PopulationSummary = current_island_for_building.get_component(
			C_PopulationSummary
		)
		if summary:
			event_bus.population_updated.emit(
				summary.populations
			)
			event_bus.housing_capacity_updated.emit(
				summary.housing_capacities
			)
			event_bus.available_workers_updated.emit(
				summary.workers
			)
			event_bus.worker_capacities_updated.emit(
				summary.worker_capacities
			)
		var c_island: C_Island = current_island_for_building.get_component(C_Island)
		if c_island:
			event_bus.send_city_name_changed.emit(
				c_island.island_name,
			)
			event_bus.send_mouse_over_object_changed.emit(
				c_island.island_name,
				current_island_for_building,
			)
	else:
		event_bus.population_updated.emit(
			[0,0,0,0]
		)
		event_bus.housing_capacity_updated.emit(
			[0,0,0,0]
		)
		event_bus.available_workers_updated.emit(
			[0,0,0,0]
		)
		event_bus.worker_capacities_updated.emit(
			[0,0,0,0]
		)

func _on_FeedSystem_pop_units_died(
	changes_per_faction: Dictionary[int, Dictionary]
) -> void:
	print("_on_FeedSystem_pop_units_died")
	for changes: Dictionary[int, int] in changes_per_faction.values():
		for key in changes.keys():
			population_decrease(
				key,
				changes.get(key)
			)

func _on_FeedSystem_workers_died(
	changes_per_faction: Dictionary[int, Dictionary]
) -> void:
	print("_on_FeedSystem_workers_died")
	for changes: Dictionary[int, int] in changes_per_faction.values():
		for key in changes.keys():
			workers_decrease(
				key,
				changes.get(key)
			)
