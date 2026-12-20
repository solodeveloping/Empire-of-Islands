extends HBoxContainer
class_name QuantityAndResourceHBoxContainerUI

@onready var label: Label = $Label
@onready var resource_in: ResourceTextureRect = $ResourceIn

func set_label_text(text: String):
	label.text = text

func set_resource_id(resource_id: int):
	resource_in.resource_type = resource_id
