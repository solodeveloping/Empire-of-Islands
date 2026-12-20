extends Node
class_name Queries

static func find_docks_of_island(island: Entity) -> Array:
	var docks = ECS.world.query.with_all([C_Dock])\
		.with_relationship([Rels.create_built_on(island)])\
		.execute()
	return docks

static func find_main_squares_of_island(island: Entity) -> Array:
	var entities = ECS.world.query.with_all([C_MainSquare])\
		.with_relationship([Rels.create_built_on(island)])\
		.execute()
	return entities
	
static func find_spawns() -> Array:
	var entities = ECS.world.query.with_all([C_SpawnByTag])\
		.execute()
	return entities

static func find_all_factions() -> Array:
	var entities = ECS.world.query.with_all([C_Faction])\
		.execute()
	return entities

static func find_pop_units_of_faction(faction: Entity) -> Array:
	var entities = ECS.world.query.with_all([
			C_PopUnit
		])\
		.with_relationship([
			Rels.create_belongs_to_faction(faction)
		])\
		.execute()
	return entities
