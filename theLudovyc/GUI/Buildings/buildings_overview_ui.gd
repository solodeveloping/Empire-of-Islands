@tool
extends PanelContainer
class_name BuildingsOverviewUI

@export_tool_button("Generate data table")
var generate_data_table_action = _generate_mock_data_table

func _generate_mock_data_table() -> void:
	print("_generate_data_table")
	var headers = [
		"ID|C",
		"Type",
		"Workers",
	]
	dynamic_table.set_headers(headers)
	var data: Array = [
		[2, "Robert", "Franklin",],
		[3, "Elizabeth", "Allen",],
		[4, "John", "Hamilton",],
		[5, "Barbara", "Jefferson",],
		[6, "Richard", "Thompson",],
		[7, "Susan", "Moore",],
		[8, "Thomas", "Martin",],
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
	var buildings = ECS.world.query.with_all([
			C_Building,
			C_LocalFaction,
		])\
		.execute()
	
	print("buildings: %s" % [
		buildings.size(),
	])
	
	var data: Array = []
	for building: Entity in buildings:
		# Info: might need this for review/replay
		#var r_faction: Relationship = pop_unit.get_relationship(
			#Rels.belongs_to_faction
		#)
		#var c_faction: C_Faction = r_faction.target.get_component(
			#C_Faction
		#)
		#if c_faction.faction_id != StaticFactions.local_player_faction_id:
			#continue
		
		var id: int = building.ecs_id
		var c_building: C_Building  = building.get_component(
			C_Building
		)
		
		# TODO: levels
		
		var c_worker_req: C_WorkerRequirement = building.get_component(
			C_WorkerRequirement
		)
		var c_workers: C_Workers = building.get_component(
			C_Workers
		)
		# TODO: use this
		#var c_missing_workers: C_MissingWorkers = building.get_component(
			#C_MissingWorkers
		#)
		var _building_type: String = Buildings.get_building_name(
			c_building.building_type,
		)
		var workers_: String = ""
		if c_worker_req:
			for worker_type in c_worker_req.requirements.keys():
				var worker_count: int = 0
				if c_workers:
					var workers: WorkerQuantity = c_workers.workers.get(
						worker_type
					)
					worker_count = workers.worker_count
				var reqs: Worker_Requirement = c_worker_req.requirements.get(
					worker_type
				)
				workers_ += "%s/%s|" % [
					worker_count,
					reqs.worker_count,
				]
		
		workers_ = StringUtils.pop_back(workers_)
		
		data.push_back(
			[
				id,
				_building_type,
				workers_,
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
