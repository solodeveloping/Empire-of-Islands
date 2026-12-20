extends CenterContainer
class_name FlagRelationshipUI

@onready var yellow_panel_container: PanelContainer = $MarginContainer/YellowPanelContainer
@onready var transparent_panel_container: PanelContainer = $MarginContainer/TransparentPanelContainer
@onready var blue_panel_container: PanelContainer = $MarginContainer/BluePanelContainer
@onready var green_panel_container: PanelContainer = $MarginContainer/GreenPanelContainer
@onready var red_panel_container: PanelContainer = $MarginContainer/RedPanelContainer

@onready var yellow_texture_rect: TextureRect = $MarginContainer/YellowPanelContainer/YellowTextureRect
@onready var transparent_texture_rect: TextureRect = $MarginContainer/TransparentPanelContainer/TransparentTextureRect
@onready var blue_texture_rect: TextureRect = $MarginContainer/BluePanelContainer/BlueTextureRect
@onready var green_texture_rect: TextureRect = $MarginContainer/GreenPanelContainer/GreenTextureRect
@onready var red_texture_rect: TextureRect = $MarginContainer/RedPanelContainer/RedTextureRect

func _ready() -> void:
	yellow_panel_container.hide()
	transparent_panel_container.hide()
	blue_panel_container.hide()
	green_panel_container.hide()
	red_panel_container.hide()

func display_relationship(
	texture: Texture2D,
	is_own_player: bool,
	is_alliance: bool,
	is_war: bool,
):
	if !is_own_player:
		transparent_panel_container.show()
		transparent_texture_rect.texture = texture
		return
	
	if is_war:
		red_texture_rect.show()
		red_texture_rect.texture = texture
	elif is_alliance:
		green_panel_container.show()
		green_texture_rect.texture = texture
