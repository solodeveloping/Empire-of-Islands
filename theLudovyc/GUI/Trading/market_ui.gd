extends PanelContainer
class_name MarketUI

# TODO: find a way to actually hide consistently
# when clicking elsewhere

const SHIP_TRADING_UI = preload("uid://3py855birmjk")

@onready var automated_market: AutoSellBuyMarketUI = $"TabContainer/Automated market"
@onready var tab_container: TabContainer = $TabContainer

var ship_dict: Dictionary[int, ShipTradingUI] = {}

var default_builtin_resources_space_weight_ref_def: BuiltinResourcesSpaceWeightRefList

var space_weight_red_def_dict: Dictionary[int, BuiltinResourceSpaceWeightRefDef] = {}

var event_bus: EventBus

func _ready() -> void:
	# TODO: make a const "%EventBus"
	var current_scene = get_tree().current_scene
	if current_scene.has_node("%EventBus"):
		event_bus = current_scene.get_node("%EventBus")
		event_bus.send_ship_arrived_at_dock.connect(
			_on_event_bus_send_ship_arrived_at_dock
		)
		event_bus.send_ship_left_dock.connect(
			_on_event_bus_send_ship_left_dock
		)
		event_bus.send_resource_ref.connect(
			_on_event_bus_send_resource_ref
		)
	
	NodeUtils.remove_all_children_but_node(
		tab_container,
		automated_market
	)
	

func update_trades(
	trade_list_: Array[TradeResourceDefinition]
):
	automated_market.update_trades(
		trade_list_
	)

func add_ship_uis(
	ships: Array,
	dock: Entity,
):
	NodeUtils.remove_all_children_but_node(
		tab_container,
		automated_market
	)
	for ship: Entity in ships:
		_add_ship_ui(
			ship,
			dock
		)

func _on_event_bus_send_ship_arrived_at_dock(
	ship: Entity,
	dock: Entity
):
	# TODO: what to do about dock
	if ship_dict.has(ship.ecs_id):
		return
	
	_add_ship_ui(
		ship,
		dock
	)

func _on_event_bus_send_ship_left_dock(
	ship: Entity,
	_dock: Entity
):
	# TODO: what to do about dock
	if ship_dict.has(ship.ecs_id):
		var ui = ship_dict.get(ship.ecs_id)
		tab_container.remove_child(ui)
		ship_dict.erase(ship.ecs_id)

func _add_ship_ui(
	ship: Entity,
	dock: Entity
):
	var c_name: C_Name = ship.get_component(
		C_Name
	)
	var ui: ShipTradingUI = SHIP_TRADING_UI.instantiate()
	ui.name = c_name.name_
	ui.space_weight_red_def_dict = space_weight_red_def_dict
	tab_container.add_child(ui)
	ui.setup_ship_ui(
		ship,
		dock,
	)
	ship_dict.set(
		ship.ecs_id,
		ui,
	)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton \
		#and event.button_index == MOUSE_BUTTON_LEFT \
		and event.pressed:
			var local_pos := make_canvas_position_local(event.position)
			if not Rect2(Vector2.ZERO, size).has_point(local_pos):
				#print("clicked outside")
				self.hide()

func _on_CloseTextureButton_button_up() -> void:
	self.hide()
	event_bus.ask_restart_gameplay.emit()

func _on_event_bus_send_resource_ref(
	ref_def_: BuiltinResourcesSpaceWeightRefList
):
	set_default_builtin_resources_space_weight_ref_def(ref_def_)

func set_default_builtin_resources_space_weight_ref_def(
	default_builtin_resources_space_weight_ref_def_: BuiltinResourcesSpaceWeightRefList
):
	default_builtin_resources_space_weight_ref_def = default_builtin_resources_space_weight_ref_def_
	space_weight_red_def_dict.clear()
	for space_weight_ref in default_builtin_resources_space_weight_ref_def.list:
		space_weight_red_def_dict.set(
			space_weight_ref.res_id,
			space_weight_ref
		)
