extends MarginContainer
class_name BuildingViewShipConstructorUI
## Should explain what to do
## Or show the ships in the queue

const IN_CONSTRUCTION_SHIP_UI = preload("uid://cu6qut851e2re")

@onready var refresh_timer: Timer = $RefreshTimer

@onready var explanation_label: Label = $VBoxContainer/ExplanationLabel

@onready var ship_in_construction_v_box_container: VBoxContainer = $VBoxContainer/ShipInConstructionVBoxContainer

@onready var workers_label: Label = $VBoxContainer/WorkersLabel

var ship_builder: Entity

func _ready() -> void:
	NodeUtils.remove_all_children(
		ship_in_construction_v_box_container
	)

func set_ship_builder(
	ship_builder_: Entity
):
	ship_builder = ship_builder_
	
	refresh()
	
func refresh():
	NodeUtils.remove_all_children(
		ship_in_construction_v_box_container
	)
	
	var c_workers: C_Workers = ship_builder.get_component(
		C_Workers
	)
	var c_worker_req: C_WorkerRequirement = ship_builder.get_component(
		C_WorkerRequirement
	)
	
	# TODO: mutualize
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
	
	workers_label.text = "Workers: %s" % [
		workers_,
	]
	
	var c_ship_production: C_ShipProduction = ship_builder.get_component(
		C_ShipProduction,
	)
	if c_ship_production:
		var instance: InConstructionShipUI = IN_CONSTRUCTION_SHIP_UI.instantiate()
		
		ship_in_construction_v_box_container.add_child(instance)
		
		instance.set_ship_production(
			c_ship_production
		)
		
		explanation_label.hide()
		
		instance.clicked_on_cancel.connect(
			_on_ship_in_construction_clicked_on_cancel
		)
		
	else:
		explanation_label.show()
	
	var c_ship_production_queue: C_ShipProductionQueue = ship_builder.get_component(
		C_ShipProductionQueue,
	)
	if c_ship_production_queue:
		for index in c_ship_production_queue.queue.size():
			var instance: InConstructionShipUI = IN_CONSTRUCTION_SHIP_UI.instantiate()
		
			ship_in_construction_v_box_container.add_child(instance)
			
			var ship_to_build_def: ShipToBuildDef = c_ship_production_queue.queue[index]
			
			instance.set_ship_to_build_def(
				index,
				ship_to_build_def,
			)
			
			instance.clicked_on_cancel.connect(
				_on_ship_in_construction_clicked_on_cancel
			)
			

func _on_RefreshTimer_timeout() -> void:
	refresh()

func start_refresh():
	refresh_timer.start()

func stop_refresh():
	refresh_timer.stop()

func _on_ship_in_construction_clicked_on_cancel(
	c_ship_production: C_ShipProduction,
	ship_to_build_index: int,
	ship_to_build_def: ShipToBuildDef,
):
	#print("_on_ship_in_construction_clicked_on_cancel")
	ECSEvents.emit_event(
		ECSEvents.CANCEL_BUILD_SHIP_REQUESTED,
		{
			"ship_builder": ship_builder,
			"c_ship_production": c_ship_production,
			"ship_to_build_index": ship_to_build_index,
			"ship_to_build_def": ship_to_build_def,
		}
	)
	refresh()
