extends CanvasLayer
class_name GUI

## This is the label under the mouse when building
@onready var rtl_info: RichTextLabel = $RichTextLabelInfo

@onready var city_name_label: Label = $CityInfo/PanelContainer/HBoxContainer/CityNameLabel

enum { ResourceButton }

const scenes = {ResourceButton: preload("res://theLudovyc/GUI/ResourceButton.tscn")}

const TREE_AREA_BUILD_A = preload("uid://choiv33wphyoy")
const _011 = preload("uid://l7d17eiba0b3")

func _ready():
	var current_node = get_tree().current_scene

	if current_node.has_node("EventBus"):
		var event_bus: EventBus = current_node.get_node("EventBus")

		event_bus.connect("send_city_name_changed", _on_EventBus_send_city_name_changed)
	else:
		push_error("could not find EventBus")
	
	rtl_info.hide()
	

func set_rtl_info_text(text: String):
	rtl_info.text = text

func set_rtl_info_text_money_cost(amount: int):
	rtl_info.clear()

	rtl_info.append_text("[center]" + str(amount) + " ")
	rtl_info.add_image(TheBank.money_icon, 20)

func set_rtl_info_buiding_info(building_total_cost: BuildingBuildCost):
	rtl_info.clear()
	
	rtl_info.append_text("[center][b]")
	
	Resources.add_cost_to_rich_text_label2(
		rtl_info,
		building_total_cost.costs,
		true,
	)
	
	if building_total_cost.costs.size() > 0:
		rtl_info.append_text(" | ")
	
	if building_total_cost.is_exploiting_trees:
		var count: int = building_total_cost.area_tree_count
		rtl_info.append_text("[color=Forestgreen]%s " % [
			count
		])
		rtl_info.add_image(TREE_AREA_BUILD_A, 20)
	
	if building_total_cost.is_exploiting_fishes:
		if building_total_cost.is_exploiting_trees:
			rtl_info.append_text(" | ")
		
		var count: int = building_total_cost.area_fish_count
		rtl_info.append_text("[color=Skyblue]%s " % [
			count
		])
		rtl_info.add_image(_011, 20)
	

func set_rtl_visibility(b: bool):
	rtl_info.visible = b

func _on_EventBus_send_city_name_changed(new_city_name: String):
	city_name_label.text = new_city_name
