extends Component
class_name C_ShipProduction

#enum ShipProductionType {
	#TRADING_SHIP,
#}

@export
var ship_type: int = 0

@export
var production_time: float = 0

@export
var time: float = 0

func _init(
	ship_type_: int = 0,
	production_time_: float = 0,
):
	ship_type = ship_type_
	production_time = production_time_
	time = 0
