extends Component
class_name C_ShipProductionQueue

@export
var queue: Array[ShipToBuildDef] = []

func _init(
	queue_: Array[ShipToBuildDef] = [],
):
	queue = queue_
