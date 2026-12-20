extends VBoxContainer
class_name BuildingProducingContainer

const REQUIRED_RESOURCE_CONTAINER = preload("uid://iwtyyewy2i1l")

# TODO: animate the producing icon

@onready var resource_in_v_box_container: VBoxContainer = $GridContainer/ResourceInVBoxContainer
@onready var resource_out_v_box_container: VBoxContainer = $GridContainer/ResourceOutVBoxContainer

@onready var ticks_label = $HBoxContainer/TicksContainer/ValueLabel

@onready var workers_label = $HBoxContainer/WorkerContainer/ValueLabel

@onready var plant_trees_button: TextureButton = $HBoxContainer2/PlantTreesButton


# Info : this is the script to display the infos of a production building
# the ones on the map, when clicked on
# it does not display residential buildings information

var resource_out_container: QuantityAndResourceHBoxContainerUI

var event_bus: EventBus

func _ready() -> void:
	event_bus = EventBus.get_event_bus_from_current_scene(
		self
	)
	
	add_single_resource_out_container()
	
func add_single_resource_out_container():
	NodeUtils.remove_all_children(
		resource_out_v_box_container,
	)
	resource_out_container = REQUIRED_RESOURCE_CONTAINER.instantiate()
	resource_out_v_box_container.add_child(resource_out_container)

func update_infos(
	building_id: Buildings.Ids,
):
	NodeUtils.remove_all_children(
		resource_in_v_box_container,
	)
	var resource_type = Buildings.get_produce_resource(building_id)

	var instance: QuantityAndResourceHBoxContainerUI = REQUIRED_RESOURCE_CONTAINER.instantiate()
	resource_in_v_box_container.add_child(instance)
	instance.set_label_text(
		"1"
	)
	instance.set_resource_id(
		Recipes.get_recipe_input_type(resource_type)
	)
	
	if resource_out_v_box_container.get_child_count() > 1:
		add_single_resource_out_container()
	
	resource_out_container.set_label_text(
		"1"
	)
	resource_out_container.set_resource_id(
		resource_type
	)
	
	ticks_label.text = str(Recipes.get_recipe_needed_ticks(resource_type))

	workers_label.text = str(Buildings.get_max_workers(building_id))

func update_infos_ecs(
	building: Entity,
):
	print("BuildingProducingContainer:update_infos_ecs")
	
	NodeUtils.remove_all_children(
		resource_in_v_box_container,
	)
	
	var c_production: C_Production = building.get_component(
		C_Production
	)
	if c_production:
		resource_out_container.set_label_text(
			"%s" % [
				c_production.production_per_cycle,
			]
		)
		resource_out_container.set_resource_id(
			c_production.production_type,
		)
		ticks_label.text = "%s" % [
			c_production.production_time,
		]
	else:
		resource_out_container.set_resource_id(
			-1,
		)
	
	var c_slot_production: C_SlotProduction = building.get_component(
		C_SlotProduction
	)
	if !c_production and c_slot_production:
		# TODO: a line production visual
		#NodeUtils.remove_all_children(
			#resource_out_v_box_container,
		#)
		resource_out_container.set_label_text(
			"%s" % [
				c_slot_production.slot_count,
			]
		)
		resource_out_container.set_resource_id(
			c_slot_production.slots[0].resource_id,
		)
		ticks_label.text = "%s" % [
			c_slot_production.slots[0].production_time,
		]
		
	
	var c_resource_req: C_ResourceRequirement = building.get_component(
		C_ResourceRequirement
	)
	if c_resource_req:
		for req: Resource_Requirement in c_resource_req.requirements:
			var instance: QuantityAndResourceHBoxContainerUI = REQUIRED_RESOURCE_CONTAINER.instantiate()
			resource_in_v_box_container.add_child(instance)
			instance.set_label_text(
				"%s" % [
					req.resource_count,
				]
			)
			instance.set_resource_id(
				req.resource_type,
			)
		
		if c_resource_req.either_of_requirements.is_empty():
			var separator: HSeparator = HSeparator.new()
			resource_in_v_box_container.add_child(separator)
			for req: Resource_Requirement in c_resource_req.either_of_requirements:
				var instance: QuantityAndResourceHBoxContainerUI = REQUIRED_RESOURCE_CONTAINER.instantiate()
				resource_in_v_box_container.add_child(instance)
				instance.set_label_text(
					"%s" % [
						req.resource_count,
					]
				)
				instance.set_resource_id(
					req.resource_type,
				)
	else:
		pass
	
	var c_worker_req: C_WorkerRequirement = building.get_component(
		C_WorkerRequirement
	)
	var c_workers: C_Workers = building.get_component(
		C_Workers
	)
	# TODO: mutualize this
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
		
		workers_label.text = workers_
	
	var c_building: C_Building = building.get_component(
		C_Building
	)
	if c_building.building_type == Buildings.Ids.Lumberjack:
		plant_trees_button.show()
	else:
		plant_trees_button.hide()

func _on_PlantTreesButton_button_up() -> void:
	print("_on_PlantTreesButton_button_up")
	event_bus.ask_plant_trees_around_selected_building.emit()
