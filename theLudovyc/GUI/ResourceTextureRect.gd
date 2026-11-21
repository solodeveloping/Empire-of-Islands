extends TextureRect
class_name ResourceTextureRect

@export var resource_type: Resources.Types:
	set(value):
		resource_type = value

		texture = Resources.get_resource_icon(resource_type)
		
		tooltip_text = Resources.get_resource_name(resource_type)
		
