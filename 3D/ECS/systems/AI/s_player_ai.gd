extends System
class_name PlayerAISystem

var map_size: Vector2
var map_origin: Vector2

# Place buildings
# we need to know if the tile is visible
# we can pop things around known entities

# We can have a build state system
# Once completed, move to another
# Like a tree

func sub_systems():
	return [
		[
			ECS.world.query.with_all([
				C_CircularVision,
			]).enabled().iterate([
				C_CircularVision,
			]),
			spawn_buildings
		],
	]

func spawn_buildings(
	entities: Array[Entity],
	components: Array,
	delta: float
):
	#print("spawn_buildings %s" % [
		#entities.size(),
	#])
	var C_CircularVision_Index: int = 0
	#var C_CircularVision_Index: int = 1
	#var changes_per_faction: Dictionary[int, Dictionary] = {}
	
	for i in entities.size():
		var entity: Entity = entities[i]
		var c_consume_resources: C_CircularVision = components[C_CircularVision_Index][i]
		
