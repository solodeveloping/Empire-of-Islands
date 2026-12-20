@tool
extends PanelContainer
class_name PopulationOverviewUI

@export_tool_button("Generate data table")
var generate_data_table_action = _generate_mock_data_table

func _generate_mock_data_table() -> void:
	print("_generate_data_table")
	var headers = [
		"ID|C",
		"First name",
		"Last name",
		"Pop type",# sailors, settlers, etc
		"Job",
		"Gold",
		"Details",
		# Icons: "Icon|image"
		# Check marks: "Something|check"
		# progress bar: "Something|p"
	]
	dynamic_table.set_headers(headers)
	var data: Array = [
		[2, "James", "Brown", "Sailor", "Fishery", 10,],
		[3, "Mary", "Miller", "Pioneer", "Lumberjack", 10,],
		[4, "Robert", "Brown", "Merchant", "Lumberjack", 10,],
		[5, "Angela", "Williams", "Sailor", "Lumberjack", 10,],
		[6, "Miles", "", "Sailor", "Lumberjack", 10,],
		[7, "Robert", "Smith", "Sailor", "Lumberjack", 10,],
		[8, "Michael", "Davis", "Sailor", "Lumberjack", 10,],
	]
	
	dynamic_table.set_data(data)
	dynamic_table.ordering_data(0, true)

@onready var dynamic_table: DynamicTable = $MarginContainer/VBoxContainer/DynamicTable

@onready var all_check_button: CheckButton = $MarginContainer/VBoxContainer/VBoxContainer/HBoxContainer/AllCheckButton
@onready var sailors_check_button: CheckButton = $MarginContainer/VBoxContainer/VBoxContainer/HBoxContainer/SailorsCheckButton
@onready var pioneers_check_button: CheckButton = $MarginContainer/VBoxContainer/VBoxContainer/HBoxContainer/PioneersCheckButton
@onready var settlers_check_button: CheckButton = $MarginContainer/VBoxContainer/VBoxContainer/HBoxContainer/SettlersCheckButton
@onready var citizens_check_button: CheckButton = $MarginContainer/VBoxContainer/VBoxContainer/HBoxContainer/CitizensCheckButton
@onready var merchants_check_button: CheckButton = $MarginContainer/VBoxContainer/VBoxContainer/HBoxContainer/MerchantsCheckButton

var show_sailors: bool = true
var show_pioneers: bool = true
var show_settlers: bool = true
var show_citizens: bool = true
var show_merchants: bool = true

func _ready() -> void:
	_generate_mock_data_table()

func generate_table():
	print("generate_table")
	var pop_units = ECS.world.query.with_all([
			C_PopUnit,
			C_LocalFaction,
		])\
		.execute()
	
	print("pop_units: %s" % [
		pop_units.size(),
	])
	
	var data: Array = []
	for pop_unit: Entity in pop_units:
		# Info: might need this for review/replay
		#var r_faction: Relationship = pop_unit.get_relationship(
			#Rels.belongs_to_faction
		#)
		#var c_faction: C_Faction = r_faction.target.get_component(
			#C_Faction
		#)
		#if c_faction.faction_id != StaticFactions.local_player_faction_id:
			#continue
			
		var c_pop_unit: C_PopUnit = pop_unit.get_component(
			C_PopUnit
		)
		
		match c_pop_unit.pop_type:
			Populations.Types.Sailor:
				if !show_sailors:
					print("continues")
					continue
			Populations.Types.Pioneer:
				if !show_pioneers:
					continue
			Populations.Types.Settler:
				if !show_settlers:
					continue
			Populations.Types.Citizen:
				if !show_citizens:
					continue
			Populations.Types.Merchant:
				if !show_merchants:
					continue
			_:
				push_error("pop_type unknown %s" % [
					c_pop_unit.pop_type,
				])
		
		var id: int = pop_unit.ecs_id
		var c_name: C_PersonName  = pop_unit.get_component(
			C_PersonName
		)
		var _pop_type: String = Populations.get_population_name(
			c_pop_unit.pop_type
		)
		
		var job: String = "Unemployed"
		if c_pop_unit.is_working:
			var r_work = pop_unit.get_relationship(
				Rels.works_at
			)
			var c_building: C_Building = r_work.target.get_component(
				C_Building
			)
			job = Buildings.get_building_name(
				c_building.building_type
			)
		else:
			var r_work = pop_unit.get_relationship(
				Rels.works_at
			)
			assert(r_work == null)
			#assert(r_work.target == null)
		
		var gold_count = ""
		var c_storage: C_Storage = pop_unit.get_component(
			C_Storage
		)
		if c_storage:
			gold_count = "%s" % [
				c_storage.gold_count,
			]
		
		var details: String = ""
		if pop_unit.has_component(C_IsStarving):
			details = "Starving"
		if pop_unit.has_component(C_IsDead):
			details = "Dead"
		
		if pop_unit.has_component(C_LookingForHousing):
			if !details.is_empty():
				details += " | "
			details += "Unhoused"
		
		data.push_back(
			[
				id,
				c_name.first_name,
				c_name.last_name,
				_pop_type,
				job,
				gold_count,
				details,
			]
		)
		
		# TODO: housing, starving, moving, move to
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
