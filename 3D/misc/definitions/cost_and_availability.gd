extends RefCounted
class_name CostAndAvailability

var resource_id: int = 0
var cost: int = 0
var has_enough: bool = false

func _init(
	resource_id_: int = 0,
	cost_: int = 0,
	has_enough_: bool = false,
) -> void:
	resource_id = resource_id_
	cost = cost_
	has_enough = has_enough_
