@tool
extends Entity
class_name Spider2D_ECS_1

const BITE_SMALL = preload("uid://c25f1qayh2772")
const BITE_SMALL_2 = preload("uid://dgnryya8k3uji")
const BITE_SMALL_3 = preload("uid://ert2wgi81mtx")

const CURSOR = preload("uid://jowk2dvcknpq")
const CURSOR_ATTACK = preload("uid://d0ulkmd4g1wkb")

@onready var area_2d: Area2D = $Area2D

@onready var body_animated_sprite_2d: AnimatedSprite2D = $BodyAnimatedSprite2D

@onready var audio_stream_player_2d: AudioStreamPlayer2D = $AudioStreamPlayer2D

var active_animated_sprites: Array[AnimatedSprite2D] = []

var event_bus: EventBus

var is_selected: bool = false
var is_mouse_hover: bool = false

# anti-clock-wise but circle wise
enum Direction {
	EAST,
	NORTH_EAST,
	NORTH,
	NORTH_WEST,
	WEST,
	SOUTH_WEST,
	SOUTH,
	SOUTH_EAST,
}

# TODO: open issue: expose all the profiler data

var direction: Direction = Direction.SOUTH
var last_direction: Direction = Direction.SOUTH

const ANGLE_SECTION = 45.0

var last_position: Vector2 = Vector2.ZERO

const bite_sounds: Array = [
	BITE_SMALL,
	BITE_SMALL_2,
	BITE_SMALL_3
]

func define_components() -> Array:
	return [
		C_Fish.new(100),
		C_Health.new(250.0),
		C_Movement.new(
			#10.0 * 8,
			10.0 * 16 * 2,
			4,
			8,
		),
		# In 2D, the size is in pixels
		C_CircularVision.new(250),
		C_Transform2D.new(),
		C_NavigationAgent2D.new("NavigationAgent2D"),
		C_CharacterBody2D.new(),
		C_CanAggro.new(),
		C_CircularAggro.new(300),
		# Info: can't put that in the editor
		# because will be overrided if overriding it
		# by putting it in the map
		C_CanDeAggro.new(
			true,
			1000,
			true,
			1000,
			true,
			15,
		),
		C_Attack.new(
			60,
			15,
			0.2,
			0,
			1,
		),
		C_KillCount.new(),
	]

func on_ready():
	ECSBuilding2DUtils.setup_trans(
		self
	)
	ECSBuilding2DUtils.setup_aggro(
		self
	)
	ECSBuilding2DUtils.setup_attack_range(
		self
	)

func _ready():
	if Engine.is_editor_hint():
		return
	
	var current_scene = get_tree().current_scene
	if current_scene.has_node("EventBus"):
		event_bus = current_scene.get_node("EventBus")
		event_bus.send_selection_changed.connect(
			_on_event_bus_send_selection_changed
		)
	
	#selection_sprite_2d.hide()
	
	active_animated_sprites = [
		body_animated_sprite_2d,
	]
	

func _physics_process(_delta):
	if Engine.is_editor_hint():
		return
	
	var has_moved = !last_position.is_equal_approx(
		self.position,
	)
	
	var direction_ = last_position.direction_to(
		self.position
	)
	last_position = self.position
	
	update_facing(direction_)
	if last_direction != direction:
		update_animation(has_moved)

func update_facing(direction_vector: Vector2) -> void:
	if direction_vector == Vector2.ZERO:
		#print("direction_vector is ZERO")
		return
	
	last_direction = direction
	direction = get_direction(direction_vector)
	
func get_direction(direction_vector: Vector2) -> Direction:
	var angle: float = rad_to_deg(
		atan2(-direction_vector.y, direction_vector.x)
	)
	var index = get_index_from_deg_angle(angle)
	
	var result = index as Direction
	
	return result

func get_index_from_deg_angle(angle: float) -> int:
	angle = fposmod(angle, 360)
	
	var index: int = int(round(angle / ANGLE_SECTION))
	
	index = posmod(index, 8)
	
	return index

func update_animation(has_moved: bool) -> void:
	var dir_: String = ""
	var anim_: String = ""
	if has_moved:
		# TOOD: rename to "run"?
		anim_ = "walk"
	else:
		anim_ = "stance"
	
	if !has_moved:
		for animated_sprite in active_animated_sprites:
			# faster not to spell it completely
			if !animated_sprite.animation.begins_with("att"):
				# no idle anim
				animated_sprite.stop()
		return
	
	dir_ = get_dir_as_string(direction)
	
	_play_animation2(
		anim_,
		dir_,
	)

func get_dir_as_string(dir: Direction) -> String:
	var dir_: String = ""
	match dir:
		Direction.EAST:
			#print("show EAST")
			dir_ = "east"
			# _play_animation(&"run_east")
		Direction.SOUTH_EAST:
			#print("show SOUTH_EAST")
			dir_ = "south_east"
		Direction.SOUTH:
			#print("show SOUTH")
			dir_ =  "south"
		Direction.SOUTH_WEST:
			#print("show SOUTH_WEST")
			dir_ =  "south_west"
		Direction.WEST:
			#print("show WEST")
			dir_ =  "south_west"
		Direction.NORTH_WEST:
			#print("show NORTH_WEST")
			dir_ =  "north_west"
		Direction.NORTH:
			#print("show NORTH")
			dir_ = "north"
		Direction.NORTH_EAST:
			#print("show NORTH_EAST")
			dir_ =  "north_east"
		_:
			push_error("unrecognized direction %s" % [
				direction
			])
	
	return dir_

func _play_animation2(animation_name: String, dir: String):
	_play_animation("%s_%s" % [
		animation_name,
		dir,
	])

func _play_animation(animation_name: StringName):
	for animated_sprite in active_animated_sprites:
		if animated_sprite.animation != animation_name:
			#print("play %s" % [
				#animation_name,
			#])
			animated_sprite.play(animation_name)
		elif animated_sprite.animation.begins_with("att"):
			animated_sprite.play(animation_name)

# FIXME: all of this is duplicated

# FIXME: there is a recursion at the moment
func _on_event_bus_send_selection_changed(node):
	if node == self:
		return
	if is_selected == false:
		return
	deselect()

# TODO: implemente these

func select():
	print("Spider2D_ECS_1:select")
	is_selected = true
	# modulate = Color.YELLOW
	#selection_sprite_2d.modulate = selected_color
	#if !selection_sprite_2d.visible:
		#selection_sprite_2d.show()

func deselect():
	print("Spider2D_ECS_1:deselect")
	is_selected = false
	# modulate = Color.WHITE
	#if is_mouse_hover:
		#selection_sprite_2d.modulate = mouse_hover_color
	#else:
		#selection_sprite_2d.hide()
	
	# WARN: do not emit an event here
	# Or there will be infinite recursion

func _unhandled_input(event: InputEvent) -> void:
	#print("Spider2D_ECS_1:_unhandled_input")
	if event is InputEventMouseButton:
		if Input.is_action_just_pressed("left_click"):
			if is_selected:
				deselect()
				event_bus.send_unit_2D_deselected.emit(self)

func _on_SelectionArea2d_input_event(
	_viewport: Node,
	event: InputEvent,
	_shape_idx: int
) -> void:
	#print("Spider2D_ECS_1:_on_SelectionArea2d_input_event")
	if not is_selected and event.is_action_pressed("left_click"):
		select()
		event_bus.send_unit_2D_selected.emit(self)

func _on_SelectionArea2d_mouse_entered() -> void:
	#print("Spider2D_ECS_1:_on_SelectionArea2d_mouse_entered")
	is_mouse_hover = true
	if is_selected:
		return
	#selection_sprite_2d.modulate = mouse_hover_color
	#selection_sprite_2d.show()
	
	Input.set_custom_mouse_cursor(
		CURSOR_ATTACK,
		#Input.CURSOR_IBEAM
	)
	

func _on_SelectionArea2d_mouse_exited() -> void:
	#print("Spider2D_ECS_1:_on_SelectionArea2d_mouse_exited")
	is_mouse_hover = false
	if is_selected:
		return
	#selection_sprite_2d.hide()
	
	Input.set_custom_mouse_cursor(
		CURSOR,
		#Input.CURSOR_IBEAM
	)
	

var entities_in_aggro_range: Dictionary[int, Entity]

var entities_in_attack_range: Dictionary[int, Entity]

func _on_aggro_area_body_entered(
	body: Node2D,
):
	print("Spider2D_ECS_1:_on_aggro_area_body_entered %s %s" % [
		entities_in_aggro_range.size(),
		body.get_path(),
	])
	if body == self:
		return
	var entity: Entity = body as Variant as Entity
	if !entity:
		return
	entities_in_aggro_range.set(
		entity.ecs_id,
		entity,
	)

func _on_aggro_area_body_exited(
	body: Node2D
):
	print("Spider2D_ECS_1:_on_aggro_area_body_exited %s %s" % [
		entities_in_aggro_range.size(),
		body.get_path(),
	])
	if body == self:
		return
	var entity: Entity = body as Variant as Entity
	if !entity:
		return
	entities_in_aggro_range.erase(
		entity.ecs_id,
	)
	
func _on_attack_area_body_entered(
	body: Node2D,
):
	print("Spider2D_ECS_1:_on_attack_area_body_entered %s %s" % [
		entities_in_attack_range.size(),
		body.get_path(),
	])
	if body == self:
		return
	var entity: Entity = body as Variant as Entity
	if !entity:
		return
	entities_in_attack_range.set(
		entity.ecs_id,
		entity,
	)

func _on_attack_area_body_exited(
	body: Node2D
):
	print("Spider2D_ECS_1:_on_attack_area_body_exited %s %s" % [
		entities_in_attack_range.size(),
		body.get_path(),
	])
	if body == self:
		return
	var entity: Entity = body as Variant as Entity
	if !entity:
		return
	entities_in_attack_range.erase(
		entity.ecs_id,
	)

# FIXME: could pass target has optimization
func play_attack():
	print("play_attack %s %s" % [
		self.position,
		self.get_meta("aggro_target").position,
	])
	var direction_ = self.position.direction_to(
		self.get_meta("aggro_target").position
	)
	var dir = get_direction(direction_)
	var dir_ = get_dir_as_string(dir)
	
	print("dir %s" % [
		dir_,
	])
	
	_play_animation2("attack", dir_)

func play_apply_attack(_damage: float):
	# TODO: make sure everything is implemented
	# anim, audio and vfx
	var sound = bite_sounds.pick_random()
	audio_stream_player_2d.stream = sound
	audio_stream_player_2d.play()
	

func hide_has_aggro():
	push_warning("not implemented")
