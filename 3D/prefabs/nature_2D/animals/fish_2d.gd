@tool
extends Entity
class_name Fish2D_ECS

@onready var area_2d: Area2D = $Area2D

func define_components() -> Array:
	return [
		C_Fish.new(100),
		C_Transform2D.new(),
		C_Health.new(100),
	]

func on_ready():
	ECSBuilding2DUtils.setup_trans(
		self
	)
