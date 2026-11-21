@tool
extends PanelContainer
class_name ShipsOverviewUI

@export_tool_button("Generate data table")
var generate_data_table_action = _generate_mock_data_table

func _generate_mock_data_table() -> void:
	print("_generate_data_table")
	var headers = [
		"ID|C",
		"Name",
		"Health",
		"Gold",
		"Storage",
		"Space",
		"Weight",
		"Population",
	]
	dynamic_table.set_headers(headers)
	var data: Array = [
		[2, "James", 100,100,"","10/10","10/10","10/10",],
		[3, "Michael", 100,100,"","10/10","10/10",],
		[4, "John", 100,100,"","10/10","10/10",],
		[5, "Robert", 100,100,"","10/10","10/10",],
		[6, "William", 100,100,"","10/10","10/10",],
		[7, "Linda", 100,100,"","10/10","10/10",],
		[8, "Elizabeth", 100,100,"","10/10","10/10",],
	]
	
	dynamic_table.set_data(data)
	dynamic_table.ordering_data(0, true)

@onready var dynamic_table: DynamicTable = $MarginContainer/VBoxContainer/DynamicTable

@onready var all_check_button: CheckButton = $MarginContainer/VBoxContainer/VBoxContainer2/HBoxContainer/AllCheckButton

@onready var sailors_check_button: CheckButton = $MarginContainer/VBoxContainer/VBoxContainer2/HBoxContainer/SailorsCheckButton
@onready var pioneers_check_button: CheckButton = $MarginContainer/VBoxContainer/VBoxContainer2/HBoxContainer/PioneersCheckButton
@onready var settlers_check_button: CheckButton = $MarginContainer/VBoxContainer/VBoxContainer2/HBoxContainer/SettlersCheckButton
@onready var citizens_check_button: CheckButton = $MarginContainer/VBoxContainer/VBoxContainer2/HBoxContainer/CitizensCheckButton
@onready var merchants_check_button: CheckButton = $MarginContainer/VBoxContainer/VBoxContainer2/HBoxContainer/MerchantsCheckButton

var show_sailors: bool = true
var show_pioneers: bool = true
var show_settlers: bool = true
var show_citizens: bool = true
var show_merchants: bool = true

func _ready() -> void:
	_generate_mock_data_table()

func generate_table():
	print("generate_table")
	var ships = ECS.world.query.with_all([
			C_Ship,
			C_LocalFaction,
		])\
		.execute()
	
	print("ships: %s" % [
		ships.size(),
	])
	
	var data: Array = []
	for ship: Entity in ships:
		# Info: might need this for review/replay
		#var r_faction: Relationship = pop_unit.get_relationship(
			#Rels.belongs_to_faction
		#)
		#var c_faction: C_Faction = r_faction.target.get_component(
			#C_Faction
		#)
		#if c_faction.faction_id != StaticFactions.local_player_faction_id:
			#continue
		
		var id: int = ship.ecs_id
		var c_name: C_Name = ship.get_component(
			C_Name
		)
		var c_health: C_Health = ship.get_component(
			C_Health
		)
		var health: String = "%s/%s" % [
			c_health.current,
			c_health.maximum,
		]
		
		# TODO: progress bars
		# icons for resources
		
		var c_storage: C_CargoStorage = ship.get_component(
			C_CargoStorage
		)
		var space: String = "%s/%s" % [
			c_storage.space,
			c_storage.max_space,
		]
		var weight: String = "%s/%s" % [
			c_storage.weight,
			c_storage.max_weight,
		]
		
		var c_pop: C_ShipPopulation = ship.get_component(
			C_ShipPopulation
		)
		var population: String = ""
		if c_pop:
			population = "%s/%s" % [
				c_pop.current,
				c_pop.maximum,
			]
		
		data.push_back(
			[
				id,
				c_name.name_,
				health,
				c_storage.gold_count,
				# Info: we have to do this because
				# the addon is not that good
				# remove 1 space and it becomes really small 🤷‍♂️
				"             ",
				space,
				weight,
				population
			]
		)
		
		# TODO: cannons, moving, move to
		# could be icons/buttons
		
		
	dynamic_table.set_data(data)
	dynamic_table.ordering_data(0, true)

func _on_CloseTextureButton_button_up() -> void:
	self.hide()

func _on_AllCheckButton_button_up() -> void:
	all_check_button.button_pressed = !all_check_button.button_pressed
	if all_check_button.button_pressed:
		show_sailors = true
		show_pioneers = true
		show_settlers = true
		show_citizens = true
		show_merchants = true
		generate_table()

func _on_SailorsCheckButton_button_up() -> void:
	show_sailors = !show_sailors
	check_shows()
	generate_table()

func _on_PioneersCheckButton_button_up() -> void:
	show_pioneers = !show_pioneers
	check_shows()
	generate_table()

func _on_SettlersCheckButton_button_up() -> void:
	show_settlers = !show_settlers
	check_shows()
	generate_table()

func _on_CitizensCheckButton_button_up() -> void:
	show_citizens =!show_citizens
	check_shows()
	generate_table()

func _on_MerchantsCheckButton_button_up() -> void:
	show_merchants =!show_merchants
	check_shows()
	generate_table()

func check_shows():
	if !show_sailors:
		all_check_button.button_pressed = false
	if !show_pioneers:
		all_check_button.button_pressed = false
	if !show_settlers:
		all_check_button.button_pressed = false
	if !show_citizens:
		all_check_button.button_pressed = false
	if !show_merchants:
		all_check_button.button_pressed = false
