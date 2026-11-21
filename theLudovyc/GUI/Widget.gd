extends Control
class_name Widget

# FIXME: could be a setting
const FORWARD = preload("uid://c3ckem71wf11w")
const PAUSE = preload("uid://bobnmxfesqmso")

@export
var gameplay_paused_modulate_color: Color

@export
var mouse_hover_modulate_color: Color

@onready var buttons = [$BuildMenuButton, $MarketMenuButton]

@onready var bottom_container: BottomContainer = %BottomContainer

@onready var pause_play_menu_button: TextureButton = $PausePlayMenuButton

var event_bus: EventBus

func _ready() -> void:
	var current_scene: Node = get_tree().current_scene
	event_bus = current_scene.get_node_or_null("%EventBus")
	
	event_bus.send_restart_gameplay.connect(
		_on_event_bus_send_restart_gameplay
	)
	event_bus.send_pause_gameplay.connect(
		_on_event_bus_send_pause_gameplay
	)
	
	bottom_container.set_menu_visibility(false)
	
	_update_pause_button_display()
	

func disable_buttons(b: bool):
	for button in buttons:
		button.disabled = b

func _on_PausePlayMenuButton_pressed() -> void:
	if Global.is_gameplay_paused:
		event_bus.ask_restart_gameplay.emit()
	else:
		event_bus.ask_pause_gameplay.emit()

	_update_pause_button_display()

func _on_event_bus_send_restart_gameplay():
	_update_pause_button_display()

func _on_event_bus_send_pause_gameplay():
	_update_pause_button_display()

func _update_pause_button_display():
	if Global.is_gameplay_paused:
		pause_play_menu_button.texture_normal = PAUSE
		pause_play_menu_button.modulate = gameplay_paused_modulate_color
	else:
		pause_play_menu_button.texture_normal = FORWARD
		pause_play_menu_button.modulate = Color.WHITE


func _on_PausePlayMenuButton_mouse_entered() -> void:
	pass # Replace with function body.

func _on_PausePlayMenuButton_mouse_exited() -> void:
	_update_pause_button_display()
