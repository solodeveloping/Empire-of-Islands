extends PanelContainer
class_name ResourceControl

@export var resource_type: Resources.Types

@onready var label_amount := $HBoxContainer/PanelContainer/HBoxContainer/LabelAmount
@onready var label_production_rate := $HBoxContainer/PanelContainer/HBoxContainer/LabelProductionRate


# Called when the node enters the scene tree for the first time.
func _ready():
	$TextureButton.set_resource_icon(resource_type)
	var tooltil_text = Resources.Types.keys()[resource_type]
	$TextureButton.tooltip_text = tooltil_text
	$HBoxContainer/PanelContainer.tooltip_text = tooltil_text

	var current_node = get_tree().current_scene

	if current_node.has_node("EventBus"):
		var event_bus: EventBus = current_node.get_node("EventBus")

		event_bus.send_resource_updated.connect(
			_on_EventBus_send_resource_updated
		)
		event_bus.send_resource_prodution_rate_updated.connect(
			_on_EventBus_resource_production_rate_updated
		)


func _on_EventBus_send_resource_updated(type, amount):
	if type == resource_type:
		print("updating resource UI")
		label_amount.text = str(amount)

func _on_EventBus_resource_production_rate_updated(type, rate):
	#print("_on_EventBus_resource_production_rate_updated %s %s" % [
		#type,
		#rate
	#])
	if type == resource_type:
		label_production_rate.text = "(" + Helper.get_string_from_signed_int(rate) + ")"
		if rate < 0:
			label_production_rate.add_theme_color_override(
				"font_color", 
				Color.RED
			)
		elif rate == 0:
			label_production_rate.add_theme_color_override(
				"font_color",
				Color.BLACK
			)
		else:
			label_production_rate.add_theme_color_override(
				"font_color",
				Color.DARK_GREEN
			)
