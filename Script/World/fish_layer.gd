@tool
extends TileMapLayer
class_name FishLayer

@export_tool_button("generate_fishes")
var generate_fishes_action = _generate_fishes

@export
var noise_seed: int = 0

@export
var noise_frequency: float = 0.3

## increase the number to diminish the number of fish
@export_range(0, 1)
var random_number_threshold: float = 0.2

@onready var tileMap := get_parent()

@onready var ground_layer: TileMapLayer = $"../GroundLayer"
@onready var ocean: TileMapLayer = $"../Ocean"

var coords: Array[Vector2i] = [
	Vector2i(0, 1),
]

func _generate_fishes():
	create_fishes_editor()
	
func create_fishes_editor():
	print("create_fishes_editor")
	
	# Info: we have to generate it from the tiles
	
	# TOOD: mutualize / make a method
	var used_cells = ocean.get_used_cells_by_id(
		1,
		Vector2i(1, 2)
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
			var source_id: int = ground_layer.get_cell_source_id(
				cell
			)
			if source_id != -1:
				continue
			spawn_fish_editor(cell)
	

func create_fishes():
	clear()
	
	var noise: FastNoiseLite = FastNoiseLite.new()
	noise.frequency = noise_frequency
	noise.seed = noise_seed
	
	for i in range(tileMap.minimap.size()):
		if tileMap.minimap[i] == MyMap.Minimap_Cell_Type.Deep:
			var pos = tileMap.minimap_get_pos(i)
			
			if noise.get_noise_2dv(pos) > random_number_threshold:
				spawn_fish_not_editor(
					pos,
					i,
				)

func spawn_fish_editor(
	pos: Vector2i,
):
	var sourced_id: int = 1
	var coord = coords.pick_random()
	set_cell(
		pos,
		sourced_id,
		coord
	)

func spawn_fish_not_editor(
	pos: Vector2i,
	tilemap_index: int = -1,
):
	var sourced_id: int = 1
	var coord = coords.pick_random()
	set_cell(
		pos,
		sourced_id,
		coord
	)
	
	if tilemap_index != -1:
		tileMap.minimap[tilemap_index] = MyMap.Minimap_Cell_Type.Fish
	else:
		tileMap.minimap_set_cell_vec(
			pos,
			MyMap.Minimap_Cell_Type.Fish
		)
