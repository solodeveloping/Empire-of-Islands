extends Component
class_name C_Fish

@export var current_quantity: int = 100
@export var maximum_quantity: int = 100

func _init(
	current_quantity_: int = 100,
	maximum_quantity_: int = 100,
):
	current_quantity = current_quantity_
	maximum_quantity = maximum_quantity_
