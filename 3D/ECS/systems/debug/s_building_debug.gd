extends System
class_name BuildingDebugSystem

func sub_systems():
	return [
		[
			ECS.world.query.with_all([
				C_Building,
			])\
			,
			#.without_relationship([
				#Rels.built_on,
			#]),
			debug_buildings
		],
	]

func setup():
	print("BuildingDebugSystem:setup")
	set_tick_rate(5.0)

func debug_buildings(
	entities: Array[Entity],
	_components: Array,
	_delta: float
):
	print("BuildingDebugSystem:debug_buildings %s" % [
		entities.size()
	])
	for entity in entities:
		#var c_building: C_Building = entity.get_component(
			#C_Building
		#)
		var c_workers: C_Workers = entity.get_component(
			C_Workers
		)
		if c_workers:
			var pop_units = ECS.world.query.with_all([
					C_PopUnit,
					#C_LocalFaction,
				])\
				.with_relationship([
					Rels.create_works_at(entity)
				])\
				.execute()
			#assert(c_workers.workers.size() == pop_units.size())
		
