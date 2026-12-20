@tool
extends Entity
class_name Soldier2D_ECS_1

const COMBAT_FLOATING_TEXT_2D_1 = preload("uid://cojwuh204ktdc")

const SWING_2 = preload("uid://u1k6vl5by7cm")
const SWING_3 = preload("uid://duycrmjnkeivj")
const SWING = preload("uid://m87wih0288aw")

const sword_sounds: Array = [
	SWING,
	SWING_2,
	SWING_3
]

@export
var selected_color: Color = Color.YELLOW

@export
var mouse_hover_color: Color = Color.WHITE

@onready var area_2d: Area2D = $Area2D

@onready var navigation_agent_2d: NavigationAgent2D = $NavigationAgent2D

@onready var selection_sprite_2d: Sprite2D = $SelectionSprite2D



@onready var clothes_animated_sprite_2d: SoldierAnimatedSprite2D = $ClothesAnimatedSprite2D
@onready var leather_armor_animated_sprite_2d: SoldierAnimatedSprite2D = $LeatherArmorAnimatedSprite2D
@onready var steel_armor_animated_sprite_2d: SoldierAnimatedSprite2D = $SteelArmorAnimatedSprite2D



@onready var head_1_animated_sprite_2d: SoldierAnimatedSprite2D = $Head1AnimatedSprite2D

@onready var long_sword_animated_sprite_2d: SoldierAnimatedSprite2D = $LongSwordAnimatedSprite2D



@onready var progress_bar: ProgressBar = $ProgressBar

@onready var floating_text_marker_2d: Marker2D = $FloatingTextMarker2D

@onready var audio_stream_player_2d: AudioStreamPlayer2D = $AudioStreamPlayer2D



var active_animated_sprites: Array[SoldierAnimatedSprite2D] = []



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

var direction: Direction = Direction.SOUTH

const ANGLE_SECTION = 45.0

var last_position: Vector2 = Vector2.ZERO

var is_attacking: bool = false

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
		#
		#C_CanAggro.new(),
		#C_CircularAggro.new(300),
		# Info: can't put that in the editor
		# because will be overrided if overriding it
		# by putting it in the map
		#C_CanDeAggro.new(
			#true,
			#1000,
			#true,
			#1000,
			#true,
			#15,
		#),
		C_Attack.new(
			60,
			25,
			0.2,
			0,
			1,
		),
		C_KillCount.new(),
	]

func on_ready():
	ECSBuilding2DUtils.setup_trans_and_vision(
		self
	)
	#ECSBuilding2DUtils.setup_aggro(
		#self
	#)
	ECSBuilding2DUtils.setup_attack_range(
		self
	)
	update_health(
		get_component(C_Health)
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
	
	selection_sprite_2d.hide()
	
	active_animated_sprites = [
		clothes_animated_sprite_2d,
		head_1_animated_sprite_2d,
		long_sword_animated_sprite_2d
	]
	

func _physics_process(_delta):
	if Engine.is_editor_hint():
		return
	
	var has_moved = !last_position.is_equal_approx(
		self.position,
	)
	if has_moved and is_attacking:
		print("Soldier2D_ECS_1:cancel attack")
		is_attacking = false
	
	var direction_ = last_position.direction_to(
		self.position
	)
	last_position = self.position
	
	update_facing(direction_)
	update_animation(has_moved)

func update_facing(direction_vector: Vector2) -> void:
	if direction_vector == Vector2.ZERO:
		#print("direction_vector is ZERO")
		return
	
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
		anim_ = "run"
	else:
		# don't change the anim if we are attacking
		if is_attacking:
			print("Soldier2D_ECS_1:is_attacking return")
			return
		anim_ = "stance"
	
	dir_ = get_dir_as_string(direction)
	
	_play_animation2(
		anim_,
		dir_,
	)
	

func _play_animation2(animation_name: String, dir: String):
	_play_animation("%s_%s" % [
		animation_name,
		dir,
	])

func _play_animation(animation_name: StringName):
	#print("Soldier2D_ECS_1:_play_animation %s" % [
		#animation_name,
	#])
	for animated_sprite in active_animated_sprites:
		if animated_sprite.animation != animation_name:
			animated_sprite.play(animation_name)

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

# FIXME: all of this is duplicated

# FIXME: there is a recursion at the moment
func _on_event_bus_send_selection_changed(node):
	if node == self:
		return
	if is_selected == false:
		return
	deselect()

func select():
	print("Soldier2D_ECS_1:select")
	is_selected = true
	# modulate = Color.YELLOW
	selection_sprite_2d.modulate = selected_color
	if !selection_sprite_2d.visible:
		selection_sprite_2d.show()

func deselect():
	print("Soldier2D_ECS_1:deselect")
	is_selected = false
	# modulate = Color.WHITE
	if is_mouse_hover:
		selection_sprite_2d.modulate = mouse_hover_color
	else:
		selection_sprite_2d.hide()
	
	# WARN: do not emit an event here
	# Or there will be infinite recursion

func _unhandled_input(event: InputEvent) -> void:
	#print("Soldier:_unhandled_input")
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
	#print("Soldier:_on_SelectionArea2d_input_event")
	if not is_selected and event.is_action_pressed("left_click"):
		select()
		event_bus.send_unit_2D_selected.emit(self)

func _on_SelectionArea2d_mouse_entered() -> void:
	#print("Soldier:_on_SelectionArea2d_mouse_entered")
	is_mouse_hover = true
	if is_selected:
		return
	selection_sprite_2d.modulate = mouse_hover_color
	selection_sprite_2d.show()

func _on_SelectionArea2d_mouse_exited() -> void:
	#print("Soldier:_on_SelectionArea2d_mouse_exited")
	is_mouse_hover = false
	if is_selected:
		return
	selection_sprite_2d.hide()

# Info: this is for other entities
# not the entity as itself
# the entity seeing should notify the other one

func _on_vision_area_area_entered(
	area: Area2D
):
	#print("_on_vision_area_body_entered %s %s" % [
		#self.get_path(),
		#area.get_path(),
	#])
	if area == self or area.get_parent() == self:
		return
	
	if !area.get_parent().has_method("handle_area_entered"):
		return
	
	if area.get_parent().get_meta(StaticFactions.BELONGS_TO_LOCAL_PLAYER_META, false):
		return
	
	area.get_parent().handle_area_entered(self)
	

func _on_vision_area_area_exited(
	area: Area2D
):
	#print("_on_vision_area_body_exited %s %s" % [
		#self.get_path(),
		#area.get_path(),
	#])
	if area == self or area.get_parent() == self:
		return
	
	if !area.get_parent().has_method("handle_area_exited"):
		return
	
	# Info: this caches Rels.belongs_to_faction
	# So we don't have to query it
	if area.get_parent().get_meta(StaticFactions.BELONGS_TO_LOCAL_PLAYER_META, false):
		return
	
	area.get_parent().handle_area_exited(self)

var inside_visions: Dictionary[int, int] = {}

func handle_area_entered(
	entity: Entity
):
	#print("handle_area_entered %s" % [
		#inside_visions.size(),
	#])
	inside_visions.set(
		entity.ecs_id,
		entity.ecs_id,
	)
	set_meta("is_visible", true)

func handle_area_exited(
	entity: Entity
):
	#print("handle_area_exited %s" % [
		#inside_visions.size(),
	#])
	inside_visions.erase(
		entity.ecs_id,
	)
	if inside_visions.size() <= 0:
		set_meta("is_visible", false)

func disable_physics():
	push_warning("not implemented")

func play_death():
	push_warning("not implemented")

func get_floating_text_combat_pos() -> Vector2:
	return floating_text_marker_2d.global_position

func play_receive_attack(damage: float):
	# TODO: implement this
	# audio and vfx
	push_error("not implemented")
	
	#var instance: CombatFloatingText2D_1 = COMBAT_FLOATING_TEXT_2D_1.instantiate()
	#instance.set_text(damage)
	
	pass

func update_health(c_health: C_Health):
	var in_percent = c_health.get_percent()
	progress_bar.value = in_percent
	
	if in_percent < 100:
		progress_bar.show()
	else:
		progress_bar.hide()


var entities_in_aggro_range: Dictionary[int, Entity]

var entities_in_attack_range: Dictionary[int, Entity]

func _on_aggro_area_body_entered(
	body: Node2D,
):
	print("Soldier2D_ECS_1:_on_aggro_area_body_entered %s %s" % [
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
	print("Soldier2D_ECS_1:_on_aggro_area_body_exited %s %s" % [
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
	print("Soldier2D_ECS_1:_on_attack_area_body_entered %s %s" % [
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
	print("Soldier2D_ECS_1:_on_attack_area_body_exited %s %s" % [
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
	print("Soldier2D_ECS_1:play_attack %s %s %s" % [
		self.get_path(),
		self.position,
		self.get_meta("aggro_target").position,
	])
	
	is_attacking = true
	
	var direction_ = self.position.direction_to(
		self.get_meta("aggro_target").position
	)
	var dir = get_direction(direction_)
	var dir_ = get_dir_as_string(dir)
	
	print("Soldier2D_ECS_1:dir %s" % [
		dir_,
	])
	
	_play_animation2("melee_swing", dir_)

func play_apply_attack(_damage: float):
	# TODO: make sure everything is implemented
	# anim, audio and vfx
	var sound = sword_sounds.pick_random()
	audio_stream_player_2d.stream = sound
	audio_stream_player_2d.play()

func hide_has_aggro():
	push_warning("not implemented")
