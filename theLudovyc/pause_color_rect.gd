extends ColorRect
class_name PauseColorRect

var event_bus: EventBus

func _ready():
	var current_scene = get_tree().current_scene
	if current_scene.has_node("%EventBus"):
		event_bus = current_scene.get_node("%EventBus")
		event_bus.send_restart_gameplay.connect(
			_on_event_bus_send_restart_gameplay
		)
		event_bus.send_pause_gameplay.connect(
			_on_event_bus_send_pause_gameplay
		)
	
	self.hide()
	

func _on_event_bus_send_restart_gameplay():
	self.hide()

func _on_event_bus_send_pause_gameplay():
	self.show()
