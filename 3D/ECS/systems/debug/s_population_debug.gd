extends System
class_name PopulationDebugSystem

# TODO:
# Add a way to debug islands
# Elsewhere

func sub_systems():
	return [
		[
			ECS.world.query.with_all([
				C_PopUnit,
			])\
			,
			#.without_relationship([
				#Rels.built_on,
			#]),
			debug_pop_units
		],
	]

func setup():
	print("PopulationDebugSystem:setup")
	set_tick_rate(5.0)

# Info: this is called immediately when the query match
func debug_pop_units(
	entities: Array[Entity],
	_components: Array,
	_delta: float
):
	# FIXME: some problems
	# it's called instantly
	# and it was generating errors when it should not have been (I think)
	#print("PopulationDebugSystem:debug_pop_units %s" % [
		#entities.size()
	#])
	return
	#print("debug_pop_units")
	for entity in entities:
		#LogMonitor.info(entity.name, "entity found", entity)
		if entity.has_component(C_LookingForMoveTarget):
			LogMonitor.info(entity.name, "pop_unit has C_LookingForMoveTarget", entity)
			if !entity.has_component(C_JobLess):
				if !entity.has_component(C_LookingForHousing):
					print("this might be weird %s" % [
						entity.name,
					])
		var c_pop_unit: C_PopUnit = entity.get_component(
			C_PopUnit
		)
		assert(c_pop_unit != null)
		
		var works_at: Relationship = entity.get_relationship(
			Rels.works_at
		)
		
		if c_pop_unit.is_working == true:
			assert(works_at != null)
			assert(works_at.target != null)
			var c_jobless: C_JobLess = entity.get_component(
				C_JobLess
			)
			assert(c_jobless == null)
		
		# if the relation exist
		if works_at != null and works_at.target != null:
			assert(c_pop_unit.is_working == true)
			var c_jobless: C_JobLess = entity.get_component(
				C_JobLess
			)
			assert(c_jobless == null)
		
