extends MarginContainer
class_name Tier1BuildingButtonsContainer

# FIXME: can probably find a way to mutualize all tiers

signal mouse_entered_building(building_id: Buildings.Ids)
signal mouse_exited_building()
signal clicked_on_building(building_id: Buildings.Ids)

var event_bus: EventBus

@onready var infrastructure_grid_container: GridContainer = $VBoxContainer/InfrastructureGridContainer
@onready var services_grid_container: GridContainer = $VBoxContainer/ServicesGridContainer
@onready var companies_grid_container: GridContainer = $VBoxContainer/CompaniesGridContainer
@onready var military_grid_container: GridContainer = $VBoxContainer/MilitaryGridContainer

# Maps Buildings.Ids
var building_buttons: Dictionary[int, Node] = {}

# FIXME: put it elsewhere
var limits: Dictionary[int, bool] = {}

var the_buildings_cost: TheBuildingsCost

# Called when the node enters the scene tree for the first time.
func _ready():
	var current_scene = get_tree().current_scene

	if current_scene.has_node("EventBus"):
		event_bus = current_scene.get_node("EventBus")

		event_bus.send_building_limit_updated.connect(
			_on_send_building_limit_updated
		)
		
		bind_buttons(infrastructure_grid_container)
		bind_buttons(services_grid_container)
		bind_buttons(companies_grid_container)
		bind_buttons(military_grid_container)
	
	the_buildings_cost = current_scene.get_node_or_null("%TheBuildingsCost")
	

func bind_buttons(container: GridContainer):
	for child in container.get_children():
		if child is ButtonBuild:
			child.pressed.connect(
				_on_building_button_pressed.bind(child.building_id)
			)
			child.mouse_entered.connect(
				_on_building_button_mouse_entered.bind(child.building_id)
			)
			child.mouse_exited.connect(
				_on_building_button_mouse_exited
			)
			building_buttons.set(
				child.building_id,
				child
			)

func _on_building_button_pressed(building_id: Buildings.Ids):
	print("_on_building_button_pressed %s" % [
		building_id,
	])
	clicked_on_building.emit(building_id)

func _on_building_button_mouse_entered(building_id: Buildings.Ids):
	print("_on_building_button_mouse_entered %s" % [
		building_id,
	])
	mouse_entered_building.emit(building_id)

func _on_building_button_mouse_exited():
	print("Tier1:_on_building_button_mouse_exited")
	mouse_exited_building.emit()
	
func _on_send_building_limit_updated(
	building_id: Buildings.Ids,
	limit_reached: bool
):
	# FIXME : it's not perfect but we don't have a texture for disabled buildings
	if !building_buttons.has(building_id):
		return
	
	limits.set(
		building_id,
		limit_reached,
	)
	
	var button: TextureButton = building_buttons[building_id]
	if limit_reached:
		button.disabled = true
	else:
		button.disabled = false

func update_buttons():
	for child in building_buttons.values():
		if child is ButtonBuild:
			if limits.has(child.building_id):
				if limits.get(child.building_id):
					continue
			
			var costs = the_buildings_cost.get_building_costs(
				child.building_id,
			)
			var has_all_resources: bool = true
			for cost: Array in costs:
				var has_resource: bool = false
				if cost[0] == Resources.Types.Gold:
					has_resource = cost[1] <= Global.local_player_c_faction.gold_count
				else:
					has_resource = Global.local_player_storage.has_at_least(
						cost[0],
						cost[1]
					)
				
				if !has_resource:
					has_all_resources = false
					break
				
			if has_all_resources:
				child.disabled = false
			else:
				child.disabled = true
