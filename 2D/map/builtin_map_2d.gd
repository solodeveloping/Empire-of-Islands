extends Node2D
class_name BuiltinMap2D

@onready var tile_map: MyTileMap = %TileMap

@onready var ground_layer: TileMapLayer = $TileMap/GroundLayer

@onready var trees_layer: TreesLayer = $TileMap/TreesLayer

@onready var ocean: TileMapLayer = $TileMap/Ocean

# FIXME: not ideal?
# but need ZSorting
@onready var natural_resources: Node2D = %NaturalResources
@onready var buildings: Node2D = %Buildings
@onready var buildings_preview: Node2D = %BuildingsPreview


@onready var test_container: Node2D = $TestContainer

# TODO: another system
@onready var ship_2d: Ship2D_ECS = $Ship2d
@onready var soldier_2d_1: Soldier2D_ECS_1 = $Soldier2d_1
@onready var spider_2d_1: Spider2D_ECS_1 = $Spider2d_1

var entries_container: Array[Node2D] = []

var exits: Array[Node2D] = []

func _ready() -> void:
	print("BuiltinMap2D:_ready")
	NodeUtils.remove_all_children(
		test_container
	)

func initialize():
	print("BuiltinMap2D:initialize")
	# tm.create_island("res://theLudovyc/singularity_40.json")
	tile_map.create_minimap_from_gaea_layers()
	tile_map.clear_overlay()
	
	if has_node("Exits"):
		var exits_ = get_node("Exits")
		for exit in exits_.get_children():
			if exit is Entity:
				ECS.world.add_entity(exit)
				exits.push_back(exit)
			else:
				push_error("exit is not an Entity")
	
	if has_node("Entries"):
		entries_container.push_back(
			get_node("Entries")
		)

func initialize_ecs_entities():
	ship_2d.add_relationship(
		Rels.create_belongs_to_faction(
			Global.local_player_faction
		)
	)
	ship_2d.add_component(
		C_LocalFaction.new(),
	)
	ECS.world.add_entity(
		ship_2d
	)
	ship_2d.set_meta(
		StaticFactions.BELONGS_TO_LOCAL_PLAYER_META,
		true
	)
	
	soldier_2d_1.add_relationship(
		Rels.create_belongs_to_faction(
			Global.local_player_faction
		)
	)
	soldier_2d_1.add_component(
		C_LocalFaction.new(),
	)
	ECS.world.add_entity(
		soldier_2d_1
	)
	soldier_2d_1.set_meta(
		StaticFactions.BELONGS_TO_LOCAL_PLAYER_META,
		true
	)
	
	spider_2d_1.add_relationship(
		Rels.create_belongs_to_faction(
			# gaeia is 1
			# sharks is 2
			Global.faction_entities[1]
		)
	)
	#spider_2d_1.add_component(
		#C_LocalFaction.new(),
	#)
	ECS.world.add_entity(
		spider_2d_1
	)
	#soldier_2d_1.set_meta(
		#StaticFactions.BELONGS_TO_LOCAL_PLAYER_META,
		#true
	#)

func get_center_global_position() -> Vector2:
	var rect = ground_layer.get_used_rect()
	var center = ground_layer.to_global(
		ground_layer.map_to_local(rect.get_center())
	)
	return center

func get_cell_position(
	global_position_: Vector2
) -> Vector2i:
	var center = ground_layer.local_to_map(
		ground_layer.to_local(global_position_)
	)
	return center

func spawn_tree_not_editor(
	tile_coord: Vector2i
):
	trees_layer.spawn_tree_not_editor(
		tile_coord
	)
