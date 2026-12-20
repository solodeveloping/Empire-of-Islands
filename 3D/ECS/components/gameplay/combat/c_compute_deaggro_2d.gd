extends Component
class_name C_ComputeDeAggro2D

@export
var original_position: Vector2 = Vector2.ZERO

@export
var distance_travelled: float = 0

@export
var time_travelled: float = 0

@export
var last_position: Vector2

func _init(
	original_position_: Vector2 = Vector2.ZERO
) -> void:
	original_position = original_position_
	last_position = original_position_
