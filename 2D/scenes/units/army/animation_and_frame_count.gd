extends Resource
class_name AnimationAndFrameCount

@export
var animation_name: String = ""

@export
var animation_count: int = 0

@export
var animation_speed: float = 5.0

@export
var animation_loop_mode: SpriteFrames.LoopMode = SpriteFrames.LoopMode.LOOP_LINEAR

func _init(
	animation_name_: String = "",
	animation_count_: int = 0,
	animation_speed_: float = 5.0,
	animation_loop_mode_: SpriteFrames.LoopMode = SpriteFrames.LoopMode.LOOP_LINEAR,
) -> void:
	animation_name = animation_name_
	animation_count = animation_count_
	animation_speed = animation_speed_
	animation_loop_mode = animation_loop_mode_
