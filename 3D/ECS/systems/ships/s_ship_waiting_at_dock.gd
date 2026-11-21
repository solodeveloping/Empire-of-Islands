extends System
class_name ShipWaitingAtDockSystem

var event_bus: EventBus

func sub_systems():
	return [
		[
			ECS.world.query.with_all([
				C_ShipWaitingAtDock
			]).with_none([
				C_IsDead
			]),
			process_ships
		],
	]

func _ready() -> void:
	var current_scene = get_tree().current_scene
	if current_scene.has_node("EventBus"):
		event_bus = current_scene.get_node("EventBus")

# TODO : should we spawn population here?

func process_ships(
	entities: Array[Entity],
	_components: Array,
	delta: float
):
	for ship in entities:
		var c_ship_waiting_at_dock: C_ShipWaitingAtDock = ship.get_component(
			C_ShipWaitingAtDock
		)
		c_ship_waiting_at_dock.time -= delta
		if c_ship_waiting_at_dock.time > 0:
			continue
		
		# TODO: a sound or something
		# TODO: can optimize?
		
		var r_dock = ship.get_relationship(
			Rels.waiting_at_dock
		)
		
		cmd.remove_component(
			ship,
			C_ShipWaitingAtDock
		)
		cmd.remove_relationship(
			ship,
			Rels.waiting_at_dock
		)
		# Info: looking for the next dock to travel to
		cmd.add_component(
			ship,
			C_ShipLookingForDock.new()
		)
		
		event_bus.send_ship_left_dock.emit(
			ship,
			r_dock.target
		)
		
