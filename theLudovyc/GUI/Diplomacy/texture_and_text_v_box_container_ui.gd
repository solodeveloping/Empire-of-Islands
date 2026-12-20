extends VBoxContainer
class_name TextureAndTextVBoxContainerUi

@onready var texture_rect: TextureRect = $TextureRect
@onready var label: Label = $Label

func set_texture_and_text(
	texture: Texture2D,
	text: String,
):
	texture_rect.texture = texture
	label.text = text
