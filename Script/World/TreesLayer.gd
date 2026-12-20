@tool
extends TileMapLayer
class_name TreesLayer

# Info: 
# in the original repository:
# https://github.com/unknown-horizons/unknown-horizons/tree/master/content/gfx/terrain/trees
# in this repositiory: res://Art/Image/Trees/

# TODO: same for natural resources
@export_tool_button("generate_trees")
var generate_trees_action = _generate_trees

@export
var noise_seed: int = 0

@export
var noise_frequency: float = 0.3

@export_range(0, 1)
var random_number_threshold: float = 0.2

@onready var tileMap := get_parent()

@onready var ground_layer: TileMapLayer = $"../GroundLayer"

var coords: Array[Vector2i] = [
	Vector2i(0, 1),
	# FIXME: they're not all the same
	#Vector2i(1, 1),
	#Vector2i(0, 5),
	#Vector2i(1, 5),
]

# TODO: tool to see the coords

# TODO: open issue: named z_indexes

# TODO: open issue: tileset merge
# if no tile sets
# does not merge images

func _generate_trees():
	create_trees_editor()
	
func create_trees_editor():
	print("create_trees_editor")
	
	# Info: we have to generate it from the tiles
	
	# TOOD: mutualize / make a method
	var used_cells = ground_layer.get_used_cells_by_id(
		1,
		Vector2i(7, 6)
	)
	
	#print("used_cells %s" % [
		#used_cells.size(),
	#])
	
	clear()
	
	var noise: FastNoiseLite = FastNoiseLite.new()
	noise.frequency = noise_frequency
	noise.seed = noise_seed
	
	for cell: Vector2i in used_cells:
		if noise.get_noise_2dv(cell) > random_number_threshold:
			spawn_tree_editor(cell)
	
	

func create_trees():
	clear()
	
	var noise: FastNoiseLite = FastNoiseLite.new()
	noise.frequency = noise_frequency
	noise.seed = noise_seed
	
	for i in range(tileMap.minimap.size()):
		if tileMap.minimap[i] == MyMap.Minimap_Cell_Type.Ground:
			var pos = tileMap.minimap_get_pos(i)
			
			if noise.get_noise_2dv(pos) > random_number_threshold:
				spawn_tree_not_editor(
					pos,
					i,
				)

func spawn_tree_editor(
	pos: Vector2i,
):
	# TODO: open issue: reorder tile sources more easily
	# open issue: better tile coords?
	var sourced_id: int = randi_range(
		1,
		9,
		# TODO: can't use the last 2
		#11,
	)
	var coord = coords.pick_random()
	set_cell(
		pos,
		sourced_id,
		coord
	)

func spawn_tree_not_editor(
	pos: Vector2i,
	tilemap_index: int = -1,
):
	var sourced_id: int = randi_range(
		1,
		9,
	)
	var coord = coords.pick_random()
	set_cell(
		pos,
		sourced_id,
		coord
	)
	
	if tilemap_index != -1:
		tileMap.minimap[tilemap_index] = MyMap.Minimap_Cell_Type.Tree
	else:
		tileMap.minimap_set_cell_vec(
			pos,
			MyMap.Minimap_Cell_Type.Tree
		)
