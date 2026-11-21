extends System
class_name ShipProductionSystem

# TODO: emit a sound?
signal produced_ships(
	changes: Array[ShipProductionChangeDef]
)

# TODO: system where we consume the resources when we produce
# instead of needing all directly

func sub_systems():
	return [
		# FIXME: do we need both components
		[
			ECS.world.query.with_all([
				C_ShipProduction,
			])
			.enabled()
			.iterate([
				C_ShipProduction,
			]),
			produce_ships
		],
		[
			ECS.world.query.with_all([
				C_ShipProductionQueue,
			])
			.with_none([
				C_ShipProduction,
			])
			.enabled()
			.iterate([
				C_ShipProductionQueue,
			]),
			dequeue_ship_production_queue
		],
	]

# FIXME
# delta is bad in current version
#func setup():
	#set_tick_rate(0.25)

func produce_ships(
	entities: Array[Entity],
	components: Array,
	delta: float
):
	print("produce_ships %s" % [
		entities.size(),
	])
	var C_ShipProduction_Index: int = 0
	
	var changes: Array[ShipProductionChangeDef] = []
	
	for i in entities.size():
		var building: Entity = entities[i]
		var c_ship_production: C_ShipProduction = components[C_ShipProduction_Index][i]
		
		var efficiency: float = 1
		# do avg of all efficiency
		if building.has_component(C_WorkerRequirement):
			#print("has C_WorkerRequirement")
			var c_requirement: C_WorkerRequirement = building.get_component(
				C_WorkerRequirement
			)
			if !building.has_component(C_Workers):
				print("no workers")
				continue
			
			var total = 0
			var missing_workers = false
			var c_workers: C_Workers = building.get_component(
				C_Workers
			)
			for req in c_requirement.requirements.values():
				var workers = c_workers.present_workers[req.worker_type]
				# FIXME : use min_count
				if workers.worker_count < req.min_count:
					print("missing workers %s %s %s/%s" % [
						building.name,
						building.get_path(),
						workers.worker_count,
						req.min_count,
					])
					missing_workers = true
					break
					
				total += (workers.worker_count / req.worker_count)
		
			if missing_workers:
				print("missing_workers")
				continue
		
			efficiency = (total / c_requirement.requirements.size())
		
		#print("increasing time %s %s" % [
			#c_ship_production.time,
			#delta,
		#])
		
		# Info: it's the reverse way of the resource production system
		c_ship_production.time += (delta * efficiency)
		
		if c_ship_production.time < c_ship_production.production_time:
			#print("time", c_production.time)
			continue
		
		cmd.remove_component(
			building,
			C_ShipProduction
		)
		
		# We could use this is we do some other types of production
		# Info: this is for production building transforming resources
		#var c_has_resources = building.get_component(C_HasResources)
		#if c_has_resources:
			#cmd.remove_component(building, C_HasResources)
			#cmd.add_component(building, C_AwaitingResources)
		
		var change: ShipProductionChangeDef = ShipProductionChangeDef.new()
		change.production_building = building
		change.ship_type = c_ship_production.ship_type
		changes.push_back(change)
	
	if changes.size() > 0:
		produced_ships.emit(changes)

func dequeue_ship_production_queue(
	entities: Array[Entity],
	components: Array,
	_delta: float,
):
	print("dequeue_ship_production_queue %s" % [
		entities.size(),
	])
	var C_ShipProductionQueue_Index: int = 0
	
	for i in entities.size():
		var building: Entity = entities[i]
		var c_ship_production: C_ShipProductionQueue = components[
			C_ShipProductionQueue_Index
		][i]
		
		var ship_to_build_def: ShipToBuildDef = c_ship_production.queue.pop_front()
		
		cmd.add_component(
			building,
			C_ShipProduction.new(
				ship_to_build_def.ship_type,
				ship_to_build_def.production_time
			)
		)
		if c_ship_production.queue.is_empty():
			cmd.remove_component(
				building,
				c_ship_production
			)
		
