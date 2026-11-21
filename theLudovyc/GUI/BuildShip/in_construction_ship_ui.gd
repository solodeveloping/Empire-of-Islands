extends PanelContainer
class_name InConstructionShipUI

signal clicked_on_cancel(
	c_ship_production: C_ShipProduction,
	ship_to_build_index: int,
	ship_to_build_def: ShipToBuildDef,
)

@onready var texture_rect: TextureRect = $TextureRect
@onready var progress_bar: ProgressBar = $TextureRect/ProgressBar
@onready var cancel_texture_button: TextureButton = $TextureRect/CancelTextureButton

var c_ship_production: C_ShipProduction
var ship_to_build_index: int
var ship_to_build_def: ShipToBuildDef

func set_ship_production(
	c_ship_production_: C_ShipProduction
):
	#print("set_ship_production %s %s" % [
		#c_ship_production_.time,
		#c_ship_production_.production_time,
	#])
	c_ship_production = c_ship_production_
	var progress = remap(
		c_ship_production.time,
		0,
		c_ship_production.production_time,
		0,
		100
	)
	#print("progress %s" % [
		#progress,
	#])
	progress_bar.value = progress
	
	if is_equal_approx(0, c_ship_production.time):
		cancel_texture_button.tooltip_text = "Cancel construction (resources will be refunded)"
	else:
		cancel_texture_button.tooltip_text = "Cancel construction (no refunds)"
	

func set_ship_to_build_def(
	index: int,
	ship_to_build_def_: ShipToBuildDef,
):
	ship_to_build_index = index
	ship_to_build_def = ship_to_build_def_
	progress_bar.value = 0
	
	cancel_texture_button.tooltip_text = "Cancel construction (resources will be refunded)"
	
# TODO: a popup to warn about it
func _on_CancelTextureButton_button_up() -> void:
	clicked_on_cancel.emit(
		c_ship_production,
		ship_to_build_index,
		ship_to_build_def,
	)
