extends TabContainer
class_name BuildingButtonsContainer

signal mouse_entered_building(building_id: Buildings.Ids)
signal mouse_exited_building()
signal clicked_on_building(building_id: Buildings.Ids)

@onready var tier_1_building_buttons_container: Tier1BuildingButtonsContainer = $Tier1BuildingButtonsContainer
@onready var tier_2_building_buttons_container: Tier2BuildingButtonsContainer = $Tier2BuildingButtonsContainer
@onready var tier_3_building_buttons_container: Tier3BuildingButtonsContainer = $Tier3BuildingButtonsContainer
@onready var tier_4_building_buttons_container: Tier4BuildingButtonsContainer = $Tier4BuildingButtonsContainer
@onready var tier_5_building_buttons_container: Tier5BuildingButtonsContainer = $Tier5BuildingButtonsContainer

var event_bus: EventBus

func _ready() -> void:
	# TODO: mutualize the code
	var current_scene = get_tree().current_scene

	if current_scene.has_node("EventBus"):
		event_bus = current_scene.get_node("EventBus")
		event_bus.send_resource_updated.connect(
			_on_event_bus_send_resource_updated
		)
	
	tier_1_building_buttons_container.mouse_entered_building.connect(
		_on_mouse_entered_building
	)
	tier_1_building_buttons_container.mouse_exited_building.connect(
		_on_mouse_exited_building
	)
	tier_1_building_buttons_container.clicked_on_building.connect(
		_on_clicked_on_building
	)
	
	tier_2_building_buttons_container.mouse_entered_building.connect(
		_on_mouse_entered_building
	)
	tier_2_building_buttons_container.mouse_exited_building.connect(
		_on_mouse_exited_building
	)
	tier_2_building_buttons_container.clicked_on_building.connect(
		_on_clicked_on_building
	)
	
	tier_3_building_buttons_container.mouse_entered_building.connect(
		_on_mouse_entered_building
	)
	tier_3_building_buttons_container.mouse_exited_building.connect(
		_on_mouse_exited_building
	)
	tier_3_building_buttons_container.clicked_on_building.connect(
		_on_clicked_on_building
	)

	tier_4_building_buttons_container.mouse_entered_building.connect(
		_on_mouse_entered_building
	)
	tier_4_building_buttons_container.mouse_exited_building.connect(
		_on_mouse_exited_building
	)
	tier_4_building_buttons_container.clicked_on_building.connect(
		_on_clicked_on_building
	)
	
	tier_5_building_buttons_container.mouse_entered_building.connect(
		_on_mouse_entered_building
	)
	tier_5_building_buttons_container.mouse_exited_building.connect(
		_on_mouse_exited_building
	)
	tier_5_building_buttons_container.clicked_on_building.connect(
		_on_clicked_on_building
	)

func show_tier(tier: int):
	current_tab = tier

func update_ui():
	pass

func _on_event_bus_send_resource_updated(
	_resource_type: int,
	_resource_amount: int,
):
	tier_1_building_buttons_container.update_buttons()
	tier_2_building_buttons_container.update_buttons()
	tier_3_building_buttons_container.update_buttons()
	tier_4_building_buttons_container.update_buttons()
	tier_5_building_buttons_container.update_buttons()

func _on_mouse_entered_building(building_id: Buildings.Ids):
	#print("BuildingButtonsContainer:_on_mouse_entered_building")
	mouse_entered_building.emit(building_id)
	
func _on_mouse_exited_building():
	#print("BuildingButtonsContainer:_on_mouse_exited_building")
	mouse_exited_building.emit()
	
func _on_clicked_on_building(building_id: Buildings.Ids):
	clicked_on_building.emit(building_id)
