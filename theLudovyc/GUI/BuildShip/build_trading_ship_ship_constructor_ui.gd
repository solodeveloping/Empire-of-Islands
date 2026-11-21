extends MarginContainer
class_name BuildTradingShipShipConstructorUI

signal clicked_on_build_ship()

@onready var texture_button: TextureButton = $VBoxContainer/PanelContainer/TextureRect/TextureButton

@onready var costs_rich_text_label: RichTextLabel = $VBoxContainer/PanelContainer/CostsRichTextLabel
@onready var properties_rich_text_label: RichTextLabel = $VBoxContainer/PanelContainer/PropertiesRichTextLabel

const CANNON_TEXTURE = preload("uid://bjvjocnxnlysr")
const KNOT = preload("uid://c8h3klxjdh1ma")
const INHABITANTS = preload("uid://dry1ceb3p6yk1")
const SPACE_PICTURE = preload("uid://3mmetdaeiip0")
const WEIGHT_1 = preload("uid://gneqqefwknih")

# Health, not sure what to pick
const NONE = preload("uid://1ng6fh2l8ekm")
const HEART_ATLAS_TEXTURE = preload("uid://00oh0flkkvi5")

# TODO: add time to build

func _on_TextureButton_pressed() -> void:
	# TODO: check cost, emit sound
	clicked_on_build_ship.emit()

func update_view():
	#print("BuildTradingShipShipConstructorUI:update_view")
	costs_rich_text_label.text = ""
	var costs: Array = []
	var has_resources: bool = true
	for cost in Global.ship_definitions[0].costs:
		var cost_: Array = [
			cost.resource,
			cost.cost,
		]
		costs.push_back(cost_)
		
		var has_resource: bool = false
		if cost.resource == Resources.Types.Gold:
			if Global.local_player_c_faction.gold_count >= cost.cost:
				has_resource = true
		else:
			has_resource = Global.local_player_storage.has_at_least(
				cost.resource,
				cost.cost
			)
		
		cost_.push_back(has_resource)
		if !has_resource:
			has_resources = false
			#print("not enough %s %s" % [
				#cost.resource,
				#cost.cost,
			#])
			
	
	Resources.add_cost_to_rich_text_label(
		costs_rich_text_label,
		costs
	)
	
	# TODO: open issue for Godot for +=
	
	properties_rich_text_label.text = ""
	properties_rich_text_label.append_text("%s " % [
		Global.ship_definitions[0].initial_health,
	])
	properties_rich_text_label.add_image(
		HEART_ATLAS_TEXTURE,
		20
	)
	properties_rich_text_label.append_text("\n")
	
	properties_rich_text_label.append_text("%s " % [
		Global.ship_definitions[0].speed,
	])
	properties_rich_text_label.add_image(
		KNOT,
		20
	)
	properties_rich_text_label.append_text("\n")
	
	properties_rich_text_label.append_text("%s " % [
		Global.ship_definitions[0].cannons,
	])
	properties_rich_text_label.add_image(
		CANNON_TEXTURE,
		20
	)
	properties_rich_text_label.append_text("\n")
	
	properties_rich_text_label.append_text("%s " % [
		Global.ship_definitions[0].max_space,
	])
	properties_rich_text_label.add_image(
		SPACE_PICTURE,
		20
	)
	properties_rich_text_label.append_text("\n")
	
	properties_rich_text_label.append_text("%s " % [
		Global.ship_definitions[0].max_weight,
	])
	properties_rich_text_label.add_image(
		WEIGHT_1,
		20
	)
	
	if !has_resources:
		texture_button.disabled = true
	else:
		texture_button.disabled = false
