@tool
extends Node2D

# TODO: open issue to have a way to not save some data

# TODO: open issue: can't right click on image of tileset

# TODO: open issue: underflow error

class Cell:
	var pos: Vector2i
	var cell_type: MyMap.Minimap_Cell_Type
	
	func _init(
		pos_: Vector2i,
		cell_type_: MyMap.Minimap_Cell_Type,
	) -> void:
		pos = pos_
		cell_type = cell_type_

class CellCount:
	var pos: Vector2i
	var count: int
	
	func _init(
		pos_: Vector2i,
		count_: int,
	) -> void:
		pos = pos_
		count = count_
	
	func _to_string() -> String:
		return "%s: %s" % [
			pos,
			count
		]

class Island:
	var id: int
	var cells: Array[Vector2i] = []
	
	func _init(
		id_: int
	) -> void:
		id = id_

class Edge:
	var key: String
	var low_index: int
	var high_index: int
	var count: int = 1
	
	func _init(
		key_: String,
		low_index_: int,
		high_index_: int,
	) -> void:
		key = key_
		low_index = low_index_
		high_index = high_index_
		
	func _to_string() -> String:
		return "(%s) - %s to %s - c:%s" % [
			key,
			low_index,
			high_index,
			count,
		]
	

@export_tool_button("Generate")
var generate_action = _generate

@export_tool_button("Clear")
var clear_action = _clear

@export_tool_button("Analyse_islands")
var analyse_islands_action = _analyse_islands

@export
var noise_texture: Texture2D

@export
var mask_texture: Texture2D

@export
var size_x: int = 1024

@export
var size_y: int = 1024

@export_range(0, 1)
var ground_level: float = 0.6

## you need it for the terrain connect to work
@export
var generate_deep_ocean: bool = true

@export
var apply_terrain_connect: bool = true

@export
var blur_image: bool = true

@export_range(0, 1)
var mask_limit: float = 0.1

@export
var i_limit: int = 10_000

@onready var tile_map: MyTileMap = %TileMap

@onready var ground_layer: TileMapLayer = $ZSorter/TileMap/GroundLayer
@onready var ocean: TileMapLayer = $ZSorter/TileMap/Ocean
@onready var trees_layer: TileMapLayer = $ZSorter/TileMap/TreesLayer

@onready var debug_overlay_layer: TileMapLayer = $ZSorter/TileMap/DebugOverlayLayer
@onready var island_debug_overlay_layer: TileMapLayer = $ZSorter/TileMap/IslandDebugOverlayLayer

func _generate() -> void:
	print()
	print("_generate")
	
	third_attempt()

func _clear():
	ground_layer.clear()
	ocean.clear()
	trees_layer.clear()

func third_attempt():
	# Info: we are downscaling to half
	# this way we only get connected cells
	# and we avoid the isolated cells problem
	# and having to reprocess everything
	# we are also spreading around the ground cells
	# so we avoid long beach sections
	
	# The 2nd attempt was this, not finished
	# Because making bigger cells solved the problem
	# Mostly
	# 1: generate ground cells
	# 2: clean up cells
	# 3: surround with sand
	# 4: surround with shallow
	# 5: fill with deep
	
	# FIXME: maybe texture should've been properly sized
	# maybe it would work?
	# maybe it's bad idea
	
	var start: float = Time.get_ticks_usec()
	
	# TODO: open issue, no undo redo
	ground_layer.clear()
	ocean.clear()
	trees_layer.clear()
	
	var image: Image = noise_texture.get_image()
	
	print("size %s %s" % [
		noise_texture.get_size().x,
		noise_texture.get_size().y,
	])
	
	# TODO : does not quite work
	
	var ground_tiles: PackedVector2Array = []
	var sand_tiles: PackedVector2Array = []
	var shallow_tiles: PackedVector2Array = []
	var deep_tiles: PackedVector2Array = []
	
	var copy: Texture2D = ImageTexture.create_from_image(
		image
	)
	var copy_image: Image = copy.get_image()
	
	# 0: mask
	if mask_texture:
		print("applying mask %s" % [
			copy_image.get_size(),
		])
		var thing: int = 0
		var mask_image: Image = mask_texture.get_image()
		for x in copy_image.get_size().x - 1:
			#if thing > 10:
				#thing = 0
				#break
			for y in copy_image.get_size().y - 1:
				#thing += 1
				#if thing > 10:
					#thing = 0
					#break
					# FIXME: does not work in tool?
					#await get_tree().create_timer(0.05).timeout
				
				var texture_x: int = remap(
					x,
					0,
					copy_image.get_size().x - 1,
					0,
					mask_image.get_size().x - 1,
				)
				var texture_y: int = remap(
					y,
					0,
					copy_image.get_size().y - 1,
					0,
					mask_image.get_size().y - 1,
				)
				
				var color: Color = mask_image.get_pixel(
					texture_x,
					texture_y
				)
				
				#print("color %s %s %s %s" % [
					#texture_x,
					#texture_y,
					#color,
					#color.r,
				#])
				
				if color.r < mask_limit:
					#print("set 0")
					copy_image.set_pixel(
						x,
						y,
						Color(0, 0, 0, 1)
					)
				
				
	# 0: blur
	start = Time.get_ticks_usec()
	
	if blur_image:
		_circular_blur(copy_image)
	
	print_measurement(
		"blur",
		start,
	)
	start = Time.get_ticks_usec()
	
	# 1: ground
	
	var cells: Dictionary[Vector2i, Cell] = {}
	
	var down_size_x: int = floor(size_x / 2)
	var down_size_y: int = floor(size_y / 2)
	
	var i = 0
	for x in down_size_x - 2:
		for y in down_size_y - 2:
			if i > i_limit:
				print("break")
				break
			i += 1
			
			var texture_x: int = remap(
				x,
				0,
				down_size_x,
				0,
				copy_image.get_size().x - 1,
			)
			var texture_y: int = remap(
				y,
				0,
				down_size_y,
				0,
				copy_image.get_size().y - 1,
			)
			
			# TODO: bilinear
			var color: Color = copy_image.get_pixel(
				texture_x,
				texture_y
			)
			
			var tile_vec: Vector2i = Vector2i(
				x,
				y,
			)
			
			if color.r > ground_level:
				cells.set(
					tile_vec,
					Cell.new(
						tile_vec,
						MyMap.Minimap_Cell_Type.Ground,
					)
				)
	
	print_measurement(
		"process_1",
		start,
	)
	start = Time.get_ticks_usec()
	
	var cells2: Dictionary[Vector2i, Cell] = {}
	
	for cell: Cell in cells.values():
		var pos1: Vector2i = Vector2i(
			cell.pos.x * 2,
			cell.pos.y * 2,
		)
		cells2.set(
			pos1,
			Cell.new(pos1, MyMap.Minimap_Cell_Type.Ground)
		)
		
		var pos2: Vector2i = Vector2i(
			pos1.x + 1,
			pos1.y,
		)
		cells2.set(
			pos2,
			Cell.new(pos2, MyMap.Minimap_Cell_Type.Ground)
		)
		
		var pos3: Vector2i = Vector2i(
			pos1.x + 1,
			pos1.y + 1,
		)
		cells2.set(
			pos3,
			Cell.new(pos3, MyMap.Minimap_Cell_Type.Ground)
		)
		
		var pos4: Vector2i = Vector2i(
			pos1.x,
			pos1.y + 1,
		)
		cells2.set(
			pos4,
			Cell.new(pos4, MyMap.Minimap_Cell_Type.Ground)
		)
		
		ground_tiles.append(
			Vector2(
				pos1.x,
				pos1.y,
			)
		)
		ground_tiles.append(
			Vector2(
				pos2.x,
				pos2.y,
			)
		)
		
		ground_tiles.append(
			Vector2(
				pos3.x,
				pos3.y,
			)
		)
		ground_tiles.append(
			Vector2(
				pos4.x,
				pos4.y,
			)
		)
		_set_ground_layer_cell(
			pos1,
		)
		_set_ground_layer_cell(
			pos2,
		)
		_set_ground_layer_cell(
			pos3,
		)
		_set_ground_layer_cell(
			pos4,
		)
		
		
	print_measurement(
		"process_2",
		start,
	)
	start = Time.get_ticks_usec()
	
	var sand_cells: Dictionary[Vector2i, Cell] = {}
	
	for cell: Cell in cells2.values():
		for y in range(cell.pos.y - 1, cell.pos.y + 2):
			for x in range(cell.pos.x - 1, cell.pos.x + 2):
				if x == cell.pos.x and y == cell.pos.y:
					continue
				
				if x < 0 or y < 0 or x >= copy_image.get_size().x \
					or x >= copy_image.get_size().y:
						continue
				
				var pos: Vector2i = Vector2i(
					x,
					y,
				)
				
				if !cells2.has(pos):
					cells2.set(
						pos,
						Cell.new(
							pos,
							MyMap.Minimap_Cell_Type.Sand
						)
					)
					sand_cells.set(
						pos,
						Cell.new(
							pos,
							MyMap.Minimap_Cell_Type.Sand
						)
					)
					sand_tiles.append(
						Vector2(
							pos.x,
							pos.y,
						)
					)
					_set_sand_layer_cell(
						pos,
					)
	
	print_measurement(
		"sand",
		start,
	)
	start = Time.get_ticks_usec()
	
	var shallow_cells: Dictionary[Vector2i, Cell] = {}
	
	for cell: Cell in sand_cells.values():
		for y in range(cell.pos.y - 1, cell.pos.y + 2):
			for x in range(cell.pos.x - 1, cell.pos.x + 2):
				if x == cell.pos.x and y == cell.pos.y:
					continue
				
				if x < 0 or y < 0 or x >= copy_image.get_size().x \
					or x >= copy_image.get_size().y:
						continue
				
				var pos: Vector2i = Vector2i(
					x,
					y,
				)
				
				if !cells2.has(pos):
					cells2.set(
						pos,
						Cell.new(
							pos,
							MyMap.Minimap_Cell_Type.Shallow
						)
					)
					shallow_cells.set(
						pos,
						Cell.new(
							pos,
							MyMap.Minimap_Cell_Type.Shallow
						)
					)
					shallow_tiles.append(
						Vector2(
							pos.x,
							pos.y,
						)
					)
					_set_shallow_layer_cell(
						pos,
					)
	
	print_measurement(
		"shallow",
		start,
	)
	start = Time.get_ticks_usec()
	
	# Info: anything else should be deep
	
	if generate_deep_ocean:
		i = 0
		for x in size_x - 1:
			for y in size_y - 1:
				if i > i_limit:
					print("break %s %s" % [
						i,
						i_limit,
					])
					break
				i += 1
				
				var pos: Vector2i = Vector2i(
					x,
					y,
				)
				
				if !cells2.has(pos):
					cells2.set(
						pos,
						Cell.new(
							pos,
							MyMap.Minimap_Cell_Type.Deep
						)
					)
					#deep_cells.set(
						#pos,
						#Cell.new(
							#pos,
							#MyMap.Minimap_Cell_Type.Deep
						#)
					#)
					deep_tiles.append(
						Vector2(
							pos.x,
							pos.y,
						)
					)
					_set_deep_layer_cell(
						pos,
					)
	
	print_measurement(
		"deep",
		start,
	)
	start = Time.get_ticks_usec()
	
	print("sizes %s %s %s" % [
		ground_tiles.size(),
		sand_tiles.size(),
		shallow_tiles.size(),
	])
	# TODO: open issue: there is an issue with this
	# TODO: open issue: no FPS in 2D
	if apply_terrain_connect:
		ground_layer.set_cells_terrain_connect(
			ground_tiles,
			0,
			3
		)
		ground_layer.set_cells_terrain_connect(
			sand_tiles,
			0,
			2
		)
		# Info: does not do anything to do it twice
		#ground_layer.set_cells_terrain_connect(
			#sand_tiles,
			#0,
			#2
		#)
		ground_layer.set_cells_terrain_connect(
			shallow_tiles,
			0,
			1
		)
	
	print_measurement(
		"terrain_connect",
		start,
	)
	start = Time.get_ticks_usec()
	

func first_attempt():
	var start: float = Time.get_ticks_usec()
	
	# TODO: open issue, no undo redo
	ground_layer.clear()
	ocean.clear()
	trees_layer.clear()
	
	var image: Image = noise_texture.get_image()
	
	print("size %s %s" % [
		noise_texture.get_size().x,
		noise_texture.get_size().y,
	])
	
	# TODO : does not quite work
	
	var ground_tiles: PackedVector2Array = []
	var sand_tiles: PackedVector2Array = []
	var shallow_tiles: PackedVector2Array = []
	var deep_tiles: PackedVector2Array = []
	
	var copy: Texture2D = ImageTexture.create_from_image(
		image
	)
	var copy_image: Image = copy.get_image()
	
	# FIXME: too slow
	# Could try a compute shader
	# RenderingDevice.SAMPLER_FILTER_LINEAR
	
	start = Time.get_ticks_usec()
	
	if blur_image:
		_circular_blur(copy_image)
	
	print_measurement(
		"blur",
		start,
	)
	start = Time.get_ticks_usec()
	
	# TODO: deep should not connect to sand or grass
	
	var cells: Dictionary[Vector2i, Cell] = {}
	
	var i = 0
	for x in size_x - 1:
		for y in size_y - 1:
			if i > i_limit:
				print("break")
				break
			i += 1
			
			var texture_x: int = remap(
				x,
				0,
				size_x,
				0,
				copy_image.get_size().x - 1,
			)
			var texture_y: int = remap(
				y,
				0,
				size_y,
				0,
				copy_image.get_size().y - 1,
			)
			
			# TODO: bilinear
			var color: Color = copy_image.get_pixel(
				texture_x,
				texture_y
			)
			
			#print("color %s" % [
				#color.r,
			#])
			
			var tile_vec: Vector2i = Vector2i(
				x,
				y,
			)
			
			if color.r > ground_level:
				#tile_map.minimap_set_cell_vec(
					#tile_vec,
					#MyMap.Minimap_Cell_Type.Ground
				#)
				
				cells.set(
					tile_vec,
					Cell.new(
						tile_vec,
						MyMap.Minimap_Cell_Type.Ground,
					)
				)
				
				#ground_layer.set_cell(
					#tile_vec,
					#1,
					#Vector2i(7, 6)
				#)
				#
				#ground_tiles.append(tile_vec)
			elif color.r > (ground_level - 0.05):
				cells.set(
					tile_vec,
					Cell.new(
						tile_vec,
						MyMap.Minimap_Cell_Type.Sand,
					)
				)
				
				#ground_layer.set_cell(
					#tile_vec,
					#1,
					#Vector2i(7, 2)
				#)
				#
				#sand_tiles.append(tile_vec)
			elif color.r > (ground_level - 0.1):
				cells.set(
					tile_vec,
					Cell.new(
						tile_vec,
						MyMap.Minimap_Cell_Type.Shallow,
					)
				)
				
				#ground_layer.set_cell(
					#tile_vec,
					#1,
					#Vector2i(4, 2),
				#)
				#
				#shallow_tiles.append(tile_vec)
			else:
				cells.set(
					tile_vec,
					Cell.new(
						tile_vec,
						MyMap.Minimap_Cell_Type.Deep,
					)
				)
				
				#ground_layer.set_cell(
					#tile_vec,
					#1,
					#Vector2i(1, 2),
				#)
				
				#deep_tiles.append(tile_vec)
	
	print_measurement(
		"process",
		start,
	)
	start = Time.get_ticks_usec()
	
	for j in 2:
		for cell: Cell in cells.values():
			match cell.cell_type:
				MyMap.Minimap_Cell_Type.Ground:
					for y in range(cell.pos.y - 1, cell.pos.y + 2):
						for x in range(cell.pos.x - 1, cell.pos.x + 2):
							if x == cell.pos.x and y == cell.pos.y:
								continue
							
							var new_pos: Vector2i = Vector2i(
								x,
								y
							)
							
							if cells.has(new_pos):
								var new_cell: Cell = cells.get(new_pos)
								if new_cell.cell_type == MyMap.Minimap_Cell_Type.Deep:
									new_cell.cell_type = MyMap.Minimap_Cell_Type.Sand
								if new_cell.cell_type == MyMap.Minimap_Cell_Type.Shallow:
									new_cell.cell_type = MyMap.Minimap_Cell_Type.Sand
								
				MyMap.Minimap_Cell_Type.Sand:
					for y in range(cell.pos.y - 1, cell.pos.y + 2):
						for x in range(cell.pos.x - 1, cell.pos.x + 2):
							if x == cell.pos.x and y == cell.pos.y:
								continue
							
							var new_pos: Vector2i = Vector2i(
								x,
								y
							)
							
							if cells.has(new_pos):
								var new_cell: Cell = cells.get(new_pos)
								if new_cell.cell_type == MyMap.Minimap_Cell_Type.Deep:
									new_cell.cell_type = MyMap.Minimap_Cell_Type.Shallow
							
				MyMap.Minimap_Cell_Type.Shallow:
					pass
				MyMap.Minimap_Cell_Type.Deep:
					# FIXME: necessary?
					for y in range(cell.pos.y - 1, cell.pos.y + 2):
						for x in range(cell.pos.x - 1, cell.pos.x + 2):
							if x == cell.pos.x and y == cell.pos.y:
								continue
							
							var new_pos: Vector2i = Vector2i(
								x,
								y
							)
							
							if cells.has(new_pos):
								var new_cell: Cell = cells.get(new_pos)
								if new_cell.cell_type == MyMap.Minimap_Cell_Type.Ground:
									cell.cell_type = MyMap.Minimap_Cell_Type.Shallow
	
	print_measurement(
		"post_process",
		start,
	)
	start = Time.get_ticks_usec()
	
	for cell: Cell in cells.values():
		match cell.cell_type:
			MyMap.Minimap_Cell_Type.Ground:
				_set_ground_layer_cell(
					cell.pos,
				)
				
				ground_tiles.append(cell.pos)
				
				
			MyMap.Minimap_Cell_Type.Sand:
				_set_sand_layer_cell(
					cell.pos,
				)
				
				sand_tiles.append(cell.pos)
				
			MyMap.Minimap_Cell_Type.Shallow:
				_set_shallow_layer_cell(
					cell.pos,
				)
				
				shallow_tiles.append(cell.pos)
				
			MyMap.Minimap_Cell_Type.Deep:
				_set_deep_layer_cell(
					cell.pos,
				)
				
				#deep_tiles.append(cell.pos)
				
	
	print_measurement(
		"set_array",
		start,
	)
	start = Time.get_ticks_usec()
	
	print("size %s" % [
		ground_tiles.size(),
	])
	if apply_terrain_connect:
		ground_layer.set_cells_terrain_connect(
			ground_tiles,
			0,
			3
		)
		ground_layer.set_cells_terrain_connect(
			sand_tiles,
			0,
			2
		)
		ground_layer.set_cells_terrain_connect(
			shallow_tiles,
			0,
			1
		)
	
	print_measurement(
		"terrain_connect",
		start,
	)
	start = Time.get_ticks_usec()
	

func _set_ground_layer_cell(
	pos: Vector2i,
):
	ground_layer.set_cell(
		pos,
		1,
		Vector2i(7, 6)
	)
	
	debug_overlay_layer.set_cell(
		pos,
		0,
		Vector2i.ZERO,
		0,
	)

func _set_sand_layer_cell(
	pos: Vector2i,
):
	ground_layer.set_cell(
		pos,
		1,
		Vector2i(7, 2)
	)
	
	debug_overlay_layer.set_cell(
		pos,
		0,
		Vector2i.ZERO,
		1,
	)

func _set_shallow_layer_cell(
	pos: Vector2i,
):
	ground_layer.set_cell(
		pos,
		1,
		Vector2i(1, 2),
	)
	
	debug_overlay_layer.set_cell(
		pos,
		0,
		Vector2i.ZERO,
		2,
	)

func _set_deep_layer_cell(
	pos: Vector2i,
):
	ground_layer.set_cell(
		pos,
		1,
		Vector2i(1, 2),
	)
	
	debug_overlay_layer.set_cell(
		pos,
		0,
		Vector2i.ZERO,
		3,
	)

func print_measurement(
	id: String,
	start: float,
):
	var time_ms: float = (Time.get_ticks_usec() - start) / 1000.0
	print("%s time %.3f ms" % [
		id,
		time_ms,
	])

func _circular_blur(
	image: Image,
):
	for x in image.get_size().x - 1:
		for y in image.get_size().y - 1:
			var color: Color = image.get_pixel(
				x,
				y
			)
			var count = 1
			var sum = color.r;
			for y_ in range(y - 1, y + 2):
				for x_ in range(x - 1, x + 2):
					if x_ == x and y_ == y:
						continue
					
					if x_ < 0 or y_ < 0 or x_ >= image.get_size().x \
						or x_ >= image.get_size().y:
							continue
					
					var color_: Color = image.get_pixel(
						x_,
						y_
					)
					
					sum += color_.r
					count += 1
			
			var result = sum / (count)
			
			image.set_pixel(
				x,
				y,
				Color(result, result, result, 1.0)
			)

const GROUND_COORD: Vector2i = Vector2i(7, 6)

func _analyse_islands():
	print("_analyse_islands")
	var current_island: Island = Island.new(-1)
	var islands: Array[Island] = []
	
	var seen_cells: Dictionary[Vector2i, int] = {}
	
	for x in size_x:
		for y in size_y:
			var pos: Vector2i = Vector2i(
				x,
				y,
			)
			if seen_cells.has(pos):
				continue
			var coord: Vector2i = ground_layer.get_cell_atlas_coords(
				pos
			)
			# this should be a new island
			if coord == GROUND_COORD:
				current_island = Island.new(
					current_island.id + 1
				)
				islands.push_back(current_island)
				
				fill_contiguous_cells(
					pos,
					current_island,
					seen_cells,
				)
			
	
	print("islands %s" % [
		islands.size(),
	])
	
	island_debug_overlay_layer.clear()
	NodeUtils.remove_all_children(
		ground_layer
	)
	NodeUtils.remove_all_children(
		island_debug_overlay_layer
	)
	
	for island: Island in islands:
		for pos in island.cells:
			island_debug_overlay_layer.set_cell(
				pos,
				0,
				Vector2i(
					clampi(island.id, 0, 9),
					0,
				),
			)
	
	print("done adding ids")
	return
	
	for island: Island in islands:
		var vertices: PackedVector2Array = PackedVector2Array(
			
		)
		for cell in island.cells:
			vertices.append(
				Vector2(
					cell.x,
					cell.y,
				)
			)
		
		print("vertices %s" % [
			vertices.size(),
			#vertices,
		])
		
		# 3 vertice index
		# triangulate_polygon is something else
		var triangles: PackedInt32Array = Geometry2D.triangulate_delaunay(
			vertices
		)
		
		print("triangles %s" % [
			triangles.size(),
		])
		
		if triangles.size() % 3 != 0:
			push_error("triangles.size() % 3 != 0 %s" % [
				triangles.size(),
			])
			return
			
		var edges: Dictionary[String, Edge] = {}
		
		for i in range(0, triangles.size(), 3):
			if i % (12*10) == 0:
				print("i %s" % [
					i,
				])
			var a: int = triangles[i]
			var b: int = triangles[i + 1]
			var c: int = triangles[i + 2]
			
			_edge_count(edges, a, b)
			_edge_count(edges, b, c)
			_edge_count(edges, c, a)
		
		print("edges %s" % [
			edges.size(),
		])
		
		var outline: Array[Edge] = []
		
		for edge: Edge in edges.values():
			if edge.count == 1:
				outline.push_back(edge)
		
		print("outline %s" % [
			outline.size(),
		])
		
		assert(outline.size() > 0)
		
		if outline.size() < 50:
			print("outline %s" % [
				outline,
			])
		
		var points: PackedVector2Array = PackedVector2Array()
		
		var added_edges: Dictionary[String, Edge] = {}
		
		add_points_to_polygon(
			points,
			outline,
			added_edges,
			vertices,
		)
		
		print("points %s" % [
			points.size(),
		])
		
		var processed_points: PackedVector2Array = PackedVector2Array()
		for point in points:
			#processed_points.push_back(
				#ground_layer.to_global(
					#point
				#)
			#)
			#processed_points.push_back(
				#Vector2(
					#point.x * ground_layer.tile_set.tile_size.x,
					#point.y * ground_layer.tile_set.tile_size.y,
				#)
			#)
			processed_points.push_back(
				ground_layer.to_global(
					ground_layer.map_to_local(point)
				)
			)
		
		print("point %s %s" % [
			points[0],
			ground_layer.to_local(
				points[0]
			)
		])
		
		var polygon: Polygon2D = Polygon2D.new()
		polygon.polygon = processed_points
		polygon.z_index = 1
		
		SceneUtils.add_child(
			#island_debug_overlay_layer,
			ground_layer,
			polygon,
		)
	
	
func _analyze_islands_1():
	# TODO: open issue: get_by_terrain()
	# This way we can query ground, sand, shallow
	# and a way to create link to the open source repository
	#var tiles: Array[Vector2i] = ground_layer.get_used_cells_by_id(
		#1,
		# green ground
		#Vector2i(7, 6)
	#)
	var queue_tiles: Array[Vector2i] = ground_layer.get_used_cells_by_id(
		1,
		# deep ocean
		#Vector2i(1, 2)
		# ground
		Vector2i(7, 6)
		# part of sand
		#Vector2i(4, 2)
		# part of sand
		#Vector2i(8, 6)
		# part of shallow
		#Vector2i(3, 6)
		# part of sand
		#Vector2i(6, 6)
	)
	print()
	print("tiles %s" % [
		queue_tiles.size()
	])
	
	_count_tiles()
	
	island_debug_overlay_layer.clear()
	
	#for tile: Vector2i in tiles:
		#island_debug_overlay_layer.set_cell(
			#tile,
			#0,
			#Vector2i.ZERO,
		#)
	var tiles: Dictionary[Vector2i, int] = {}
	for tile: Vector2i in tiles:
		tiles.set(
			tile,
			0
		)
	
	#var used_tiles2: Dictionary[Vector2i, int] = used_tiles.duplicate()
	
	var current_island_id: int = 0
	var i: int = 0
	while queue_tiles.is_empty() == false:
		if i > 20_000:
			break
	
		var tile: Vector2i = queue_tiles.pop_back()
		
		for y in range(tile.y - 1, tile.y + 2):
			for x in range(tile.x - 1, tile.x + 2):
				if x == tile.x and y == tile.y:
					continue
				
				var pos: Vector2i = Vector2i(
					x,
					y,
				)
				
				
				
		
	
	for tile: Vector2i in tiles:
		for y in range(tile.y - 1, tile.y + 2):
			for x in range(tile.x - 1, tile.x + 2):
				if x == tile.x and y == tile.y:
					continue
				
				#if x_ < 0 or y_ < 0 or x_ >= image.get_size().x \
					#or x_ >= image.get_size().y:
						#continue
				
				
				
	
func _count_tiles():
	var count: Dictionary[Vector2i, int] = {}
	var tiles = ground_layer.get_used_cells()
	for tile in tiles:
		var coord = ground_layer.get_cell_atlas_coords(
			tile
		)
		if count.has(coord):
			var c = count.get(coord)
			c += 1
			count.set(
				coord,
				c
			)
		else:
			count.set(
				coord,
				1
			)
	
	var arr: Array[CellCount] = []
	for tile in count:
		var cell: CellCount = CellCount.new(
			tile,
			count.get(tile)
		)
		arr.push_back(cell)
	
	arr.sort_custom(
		func(a: CellCount, b: CellCount):
			return a.count > b.count
	)
	
	print("count %s" % [
		arr,
	])
	

# FIXME: this is producing
# "ERROR: modules/gdscript/gdscript.h:529 - Stack underflow! (Engine Bug)"
func fill_contiguous_cells(
	current_pos: Vector2i,
	current_island: Island,
	seen_cells: Dictionary[Vector2i, int],
	recursion: int = 0
):
	recursion += 1
	if seen_cells.has(current_pos):
		return
	if recursion > 5_000:
		print("recursion %s" % [
			recursion,
		])
	seen_cells.set(
		current_pos,
		current_island.id
	)
	current_island.cells.push_back(
		current_pos
	)
	for y in range(current_pos.y - 1, current_pos.y + 2):
		for x in range(current_pos.x - 1, current_pos.x + 2):
			if x == current_pos.x and y == current_pos.y:
				continue
			
			if x < 0 or y < 0 or x >= size_x \
				or y >= size_y:
					continue
			
			var pos: Vector2i = Vector2i(
				x,
				y,
			)
			
			var coord: Vector2i = ground_layer.get_cell_atlas_coords(
				pos
			)
			
			# this should be a new island
			if coord == GROUND_COORD:
				fill_contiguous_cells(
					pos,
					current_island,
					seen_cells,
					recursion,
				)
			
			

func _edge_count(
	edges: Dictionary[String, Edge],
	a: int,
	b: int,
) -> void:
	var low: int = mini(a, b)
	var high: int = maxi(a, b)
	var key: String = str(low) + "_" + str(high)
	if edges.has(key):
		var edge: Edge = edges.get(key)
		edge.count += 1
		edges.set(
			key,
			edge
		)
	else:
		edges.set(
			key,
			Edge.new(
				key,
				low,
				high
			)
		)
	
func get_polygon(
	vertices_: PackedVector2Array,
	triangles: PackedInt32Array,
) -> MeshInstance2D:
	var vertices: PackedVector2Array = PackedVector2Array()
	for index in triangles:
		vertices.append(vertices_[index])
	
	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	
	var mesh: ArrayMesh = ArrayMesh.new()
	# Info: this requires to have the positions of each triangles
	# by 3 consecutive vertices
	# This is why we iterate the triangles before
	# TODO: I think there is an indexed way
	mesh.add_surface_from_arrays(
		Mesh.PRIMITIVE_TRIANGLES,
		arrays
	)
	
	var mesh_instance: MeshInstance2D = MeshInstance2D.new()
	mesh_instance.mesh = mesh
	#mesh_instance.position = whatever
	#mesh_instance.rotation = whatever
	#mesh_instance.scale = whatever
	
	return mesh_instance
	

func add_points_to_polygon(
	points: PackedVector2Array,
	outline: Array[Edge],
	added_edges: Dictionary[String, Edge],
	vertices: PackedVector2Array,
):
	var edge: Edge = outline.front()
	
	points.append(
		vertices[edge.low_index],
	)
	points.append(
		vertices[edge.high_index],
	)
	
	added_edges.set(
		edge.key,
		edge,
	)
	
	var current_index = edge.high_index
	
	var i = 0
	while added_edges.size() <= outline.size():
		if added_edges.size() >= outline.size():
			break
		
		i += 1
		if i > 5_000:
			push_error("i is too big %s %s" % [
				i,
				current_index,
				
			])
			break
		
		for edge2: Edge in outline:
			if added_edges.has(edge2.key):
				continue
			
			if edge2.low_index == current_index:
				points.append(
					vertices[edge2.high_index],
				)
				added_edges.set(
					edge2.key,
					edge2,
				)
				
				current_index = edge2.high_index
				break
				
			elif edge2.high_index == current_index:
				points.append(
					vertices[edge2.low_index],
				)
				added_edges.set(
					edge2.key,
					edge2,
				)
				
				current_index = edge2.low_index
				break
			else:
				continue
		
		#print("could not find a node %s %s" % [
			#current_index,
			#added_edges,
		#])
		#break
		
	
	print("sizes %s %s" % [
		added_edges.size(),
		outline.size(),
	])
	
