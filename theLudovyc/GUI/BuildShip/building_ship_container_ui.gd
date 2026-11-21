extends TabContainer
class_name BuildingShipContainerUI

var event_bus: EventBus

var ship_builder: Entity

@onready var building_view_ship_constructor_ui: BuildingViewShipConstructorUI = $BuildingViewShipConstructorUI
@onready var build_trading_ship_ship_constructor_ui: BuildTradingShipShipConstructorUI = $BuildTradingShipShipConstructorUI

func _ready() -> void:
	var current_scene = get_tree().current_scene
	if current_scene.has_node("%EventBus"):
		event_bus = current_scene.get_node("%EventBus")

func set_ship_builder_entity(
	ship_builder_: Entity
):
	#print("set_ship_builder_entity")
	ship_builder = ship_builder_
	building_view_ship_constructor_ui.set_ship_builder(
		ship_builder
	)

func show_tab(tab_index: int):
	current_tab = tab_index
	match tab_index:
		0:
			building_view_ship_constructor_ui.refresh()
		1:
			build_trading_ship_ship_constructor_ui.update_view()
		2:
			push_error("not implemented")
		_:
			push_error("unknown tab_index %s" % [
				tab_index,
			])

func _on_BuildTradingShipShipConstructorUi_clicked_on_build_ship(
	
) -> void:
	print("_on_BuildTradingShipShipConstructorUi_clicked_on_build_ship")
	ECSEvents.emit_event(
		ECSEvents.BUILD_SHIP_REQUESTED,
		{
			"ship_builder": ship_builder,
			"ship_type": 0,
		}
	)
	build_trading_ship_ship_constructor_ui.update_view()
	

func start_refresh():
	building_view_ship_constructor_ui.start_refresh()

func stop_refresh():
	building_view_ship_constructor_ui.stop_refresh()
