extends System
class_name FeedSystem

signal consumed_resources(changes_per_faction: Dictionary[int, Dictionary])
signal pop_units_died(changes_per_faction: Dictionary[int, Dictionary])
signal workers_died(changes_per_faction: Dictionary[int, Dictionary])
signal island_population_changed(islands: Dictionary[Entity, int])

# TODO: this probably should control the instantiation of a system
enum FeedSystemOption {
	USE_UNIT_FACTION_GLOBAL_FOOD,
}

# TODO: system where the entity bought it at a store
# and consume it when hungry

@export
var feed_system_option: FeedSystemOption = FeedSystemOption.USE_UNIT_FACTION_GLOBAL_FOOD

@export
var pop_pays_for_resource: bool = true

# TODO: could be better to have all these in same place
# Production & Consumption
# TODO: could be per entity
# If we need it
@export
var consume_resources_time_limit: float = 10

@export
var starving_death_time_limit: float = 30

# TODO: satisfaction stuff
# TODO: find a way to have autocompletion in the Editor
@export
var food_consumptions: Dictionary[Populations.Types, ConsumptionList] = {}

func sub_systems():
	return [
		[
			ECS.world.query.with_all([
				C_ConsumeResources,
				C_PopUnit,
			]).enabled().iterate([
				C_ConsumeResources,
				C_PopUnit,
			]),
			feed_entities
		],
		[
			ECS.world.query.with_all([
				C_IsStarving,
				C_PopUnit,
			]).with_none([
				C_IsDead,
			]).enabled().iterate([
				C_IsStarving,
				C_PopUnit,
			]),
			process_starving_entities
		],
	]

func feed_entities(
	entities: Array[Entity],
	components: Array,
	delta: float
):
	#print("feed_entities %s" % [
		#entities.size(),
	#])
	var C_ConsumeResources_Index: int = 0
	var C_PopUnit_Index: int = 1
	var changes_per_faction: Dictionary[int, Dictionary] = {}
	
	for i in entities.size():
		var entity: Entity = entities[i]
		var c_consume_resources: C_ConsumeResources = components[C_ConsumeResources_Index][i]
		c_consume_resources.time += delta
		if c_consume_resources.time <= consume_resources_time_limit:
			continue
		
		# TODO: optimize this
		match feed_system_option:
			FeedSystemOption.USE_UNIT_FACTION_GLOBAL_FOOD:
				#print("USE_UNIT_FACTION_GLOBAL_FOOD")
				var r_faction = entity.get_relationship(
					Rels.belongs_to_faction
				)
				var faction: Faction_ECS = r_faction.target
				var c_faction: C_Faction = faction.get_component(
					C_Faction
				)
				
				if c_faction.def.is_neutral_faction:
					print("is_neutral_faction")
					var r_works_at = entity.get_relationship(
						Rels.works_at
					)
					if r_works_at:
						var r_faction_2 = r_works_at.target.get_relationship(
							Rels.belongs_to_faction
						)
						faction = r_faction_2.target
						c_faction = faction.get_component(
							C_Faction
						)
					else:
						# TODO: option to take housing if present
						pass
					
				var c_pop_unit: C_PopUnit = components[C_PopUnit_Index][i]
				var c_storage: C_Storage = entity.get_component(
					C_Storage
				)
				
				var consumption_list: ConsumptionList = food_consumptions.get(
					c_pop_unit.pop_type
				)
				
				var found_all: bool = true
				for consumption: Builtin_Resource_Requirement in consumption_list.needed:
					var consumed: bool = _attempt_to_consume(
						consumption,
						faction,
						c_faction,
						c_storage,
						changes_per_faction,
					)
					if !consumed:
						found_all = false
						# TODO?: break as an option?
						break
				
				# FIXME: don't consume is already false?
				if !consumption_list.any_of.is_empty():
					# TODO: could log what we don't find
					var found_any_of: bool = false
					for consumption: Builtin_Resource_Requirement in consumption_list.any_of:
						var consumed: bool = _attempt_to_consume(
							consumption,
							faction,
							c_faction,
							c_storage,
							changes_per_faction,
						)
						if consumed:
							found_any_of = true
							break
					
					if !found_any_of:
						found_all = false
						
				if !found_all:
					#print("is_starving %s %s" % [
						#entity.name,
						#entity.get_path(),
					#])
					if !entity.has_component(C_IsStarving):
						cmd.add_component(
							entity,
							C_IsStarving.new()
						)
				else:
					c_consume_resources.time = 0
					if entity.has_component(C_IsStarving):
						cmd.remove_component(
							entity,
							C_IsStarving
						)
			_:
				printerr("unknown feed_system_option %s" % [
					feed_system_option,
				])
	
	# TODO: find a way to display the gold gained
	
	if !changes_per_faction.is_empty():
		consumed_resources.emit(changes_per_faction)

func _attempt_to_consume(
	consumption: Builtin_Resource_Requirement,
	faction: Faction_ECS,
	c_faction: C_Faction,
	c_storage: C_Storage,
	changes_per_faction: Dictionary[int, Dictionary],
) -> bool:
	print("_attempt_to_consume %s %s" % [
		consumption.resource_type,
		consumption.resource_count,
	])
	# TODO: could have consume at least as an option
	if faction.storage_node.has_at_least(
		consumption.resource_type,
		consumption.resource_count,
	):
		# FIXME: different version dependig
		# on pop_pays_for_resource ?
		var price: TradeResourceDefinition = c_faction.main_square_trades_as_dict.get(
			consumption.resource_type
		)
		if pop_pays_for_resource:
			print("pop_pays_for_resource")
			if !price:
				print("!price")
				return false
			if !price.enabled:
				print("!price.enabled")
				return false
			
			if price.sell_min_quantity > 0 and !faction.storage_node.has_at_least(
				consumption.resource_type,
				price.sell_min_quantity,
			):
				return false
			
			if c_storage.gold_count < price.sell_min_price:
				return false
			
		
		var result = faction.storage_node.take_at_least(
			consumption.resource_type,
			consumption.resource_count,
		)
		if !result.successful:
			printerr("!result.successful when taking food")
			return false
		
		if pop_pays_for_resource:
			c_storage.gold_count -= price.sell_min_price
			c_faction.gold_count += price.sell_min_price
			
		
		var changes: Dictionary[int, int]
		if changes_per_faction.has(c_faction.faction_id):
			changes = changes_per_faction.get(
				c_faction.faction_id
			)
		else:
			changes = {}
			changes_per_faction.set(
				c_faction.faction_id,
				changes
			)
		
		if changes.has(consumption.resource_type):
			changes[consumption.resource_type] -= consumption.resource_count
		else:
			changes.set(
				consumption.resource_type,
				-consumption.resource_count
			)
		
		if pop_pays_for_resource:
			if changes.has(Resources.Types.Gold):
				changes[consumption.resource_type] += price.sell_min_price
			else:
				changes.set(
					consumption.resource_type,
					price.sell_min_price
				)
		
		return true
		
	else:
		if c_faction.def.is_neutral_faction:
			printerr("neutral faction does not have food %s" % [
				c_faction.faction_id,
			])
		return false

func process_starving_entities(
	entities: Array[Entity],
	components: Array,
	delta: float,
):
	#print("process_starving_entities %s" % [
		#entities.size(),
	#])
	var C_IsStarving_Index: int = 0
	# TODO: ask discord about that, maybe update
	# things that we don't necessarily use
	# I had errors multiple times
	var C_PopUnit_Index: int = 1
	
	var pop_units_died_per_faction: Dictionary[int, Dictionary] = {}
	var workers_died_per_faction: Dictionary[int, Dictionary] = {}
	var islands: Dictionary[Entity, int] = {}
	for i in entities.size():
		var entity: Entity = entities[i]
		var c_starving: C_IsStarving = components[C_IsStarving_Index][i]
		
		c_starving.starving_time += delta
		
		if c_starving.starving_time <= starving_death_time_limit:
			continue
		
		print("pop_unit died")
		
		#var c_pop_unit: C_PopUnit = entity.get_component(
			#C_PopUnit
		#)
		var c_pop_unit: C_PopUnit = components[C_PopUnit_Index][i]
		
		var r_works_at = entity.get_relationship(Rels.works_at)
		if r_works_at:
			var c_workers: C_Workers = r_works_at.target.get_component(
				C_Workers
			)
			var workers: WorkerQuantity = c_workers.workers.get(
				c_pop_unit.pop_type
			)
			var present_workers: WorkerQuantity = c_workers.present_workers.get(
				c_pop_unit.pop_type
			)
			workers.worker_count -= 1
			present_workers.worker_count -= 1
			
			var worker_r_faction = r_works_at.target.get_relationship(
				Rels.belongs_to_faction
			)
			var worker_faction: C_Faction = worker_r_faction.target.get_component(
				C_Faction
			)
			var changes_1: Dictionary[int, int]
			if workers_died_per_faction.has(worker_faction.faction_id):
				changes_1 = workers_died_per_faction.get(worker_faction.faction_id)
				if changes_1.has(c_pop_unit.pop_type):
					changes_1[c_pop_unit.pop_type] += 1
				else:
					changes_1.set(
						c_pop_unit.pop_type,
						1
					)
			else:
				changes_1 = {}
				workers_died_per_faction.set(
					worker_faction.faction_id,
					changes_1,
				)
				changes_1.set(
					c_pop_unit.pop_type,
					1
				)
			
			ECSUtils.remove_working_data(
				cmd,
				entity,
				c_pop_unit,
			)
		
		var r_lives_in = entity.get_relationship(Rels.lives_in)
		if r_lives_in:
			var c_housing: C_HousingCapacity = r_lives_in.target.get_component(
				C_HousingCapacity
			)
			c_housing.current -= 1
			
			#print("remove_relationship")
			cmd.remove_relationship(
				entity,
				Rels.lives_in
			)
			
			# TODO : emit event
		
		var r_travels_in = entity.get_relationship(Rels.travels_in)
		if r_travels_in:
			var c_ship_population: C_ShipPopulation = r_travels_in.target.get_component(
				C_ShipPopulation
			)
			c_ship_population.current -= 1
			
			#print("remove_relationship")
			cmd.remove_relationship(
				entity,
				Rels.travels_in
			)
			
			if entity.has_component(C_PopUnitWithVisual):
				entity.global_position = r_travels_in.target.global_position
			
			# TODO: custom animation for sea?
		
		var r_island = entity.get_relationship(Rels.is_on_island)
		if r_island:
			var summary: C_PopulationSummary = r_island.target.get_component(
				C_PopulationSummary,
			)
			summary.population_decrease(
				c_pop_unit.pop_type,
				1,
			)
			summary.workers_decrease(
				c_pop_unit.pop_type,
				1,
			)
			
			if !islands.has(r_island.target):
				islands.set(r_island.target, 0)
		
		cmd.remove_component(
			entity,
			C_IsStarving
		)
		
		if "visible" in entity:
			if !entity.visible:
				entity.show()
		
		if entity.has_method("disable_physics"):
			entity.disable_physics()
		
		if entity.has_method("play_death"):
			entity.play_death()
		
		#print("ask to remove entity")
		# TODO: should be a setting of sort
		if entity.has_component(C_PopUnitWithVisual):
			cmd.add_component(
				entity,
				C_RemoveEntity.new(
					false,
					10
				)
			)
			cmd.add_component(
				entity,
				C_IsDead.new()
			)
		else:
			cmd.add_component(
				entity,
				C_RemoveEntity.new(
					false,
					1
				)
			)
			cmd.add_component(
				entity,
				C_IsDead.new()
			)
		
		if entity.has_component(C_NavigationDestination):
			cmd.remove_component(
				entity,
				C_NavigationDestination,
			)
		
		var r_faction = entity.get_relationship(
			Rels.belongs_to_faction
		)
		var pop_unit_faction: C_Faction = r_faction.target.get_component(
			C_Faction
		)
		var changes: Dictionary[int, int]
		if pop_units_died_per_faction.has(pop_unit_faction.faction_id):
			changes = pop_units_died_per_faction.get(pop_unit_faction.faction_id)
			if changes.has(c_pop_unit.pop_type):
				changes[c_pop_unit.pop_type] += 1
			else:
				changes.set(
					c_pop_unit.pop_type,
					1
				)
		else:
			changes = {}
			pop_units_died_per_faction.set(
				pop_unit_faction.faction_id,
				changes,
			)
			changes.set(
				c_pop_unit.pop_type,
				1
			)
	
	if !pop_units_died_per_faction.is_empty():
		pop_units_died.emit(pop_units_died_per_faction)
	if !workers_died_per_faction.is_empty():
		workers_died.emit(workers_died_per_faction)
	if !islands.is_empty():
		island_population_changed.emit(islands)
	
