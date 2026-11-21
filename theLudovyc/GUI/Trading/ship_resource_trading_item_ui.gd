extends MarginContainer
class_name ShipResourceTradingItemUI

signal clicked_on_buy(ui: ShipResourceTradingItemUI)
signal clicked_on_sell(ui: ShipResourceTradingItemUI)

@onready var warehouse_quantity_line_edit: LineEdit = $HBoxContainer/HBoxContainer/WarehouseQuantityLineEdit
@onready var buy_button: Button = $HBoxContainer/HBoxContainer/BuyButton
@onready var resource_icon_texture_button: TextureButton = $ResourceIconTextureButton
@onready var sell_button: Button = $HBoxContainer2/HBoxContainer/SellButton
@onready var ship_quantity_line_edit: LineEdit = $HBoxContainer2/HBoxContainer/ShipQuantityLineEdit

# FIXME: use weakref?
var ship_ref: BuiltinDefaultResourceTradePrice
var ref: BuiltinResourceSpaceWeightRefDef
var ship: Entity
var dock: Entity
var quantity_base: int

func setup(
	ship_ref_: BuiltinDefaultResourceTradePrice,
	ref_: BuiltinResourceSpaceWeightRefDef,
	ship_: Entity,
	dock_: Entity,
	quantity_base_: int,
):
	print("ShipResourceTradingItemUI:setup")
	
	ship_ref = ship_ref_
	ref = ref_
	ship = ship_
	dock = dock_
	quantity_base = quantity_base_
	
	refresh()
	
func refresh():
	# TODO: should not be hard coded
	var texture = Resources.get_resource_icon(
		ship_ref.builtin_resource_id
	)
	var name_ = Resources.get_resource_name(
		ship_ref.builtin_resource_id
	)
	resource_icon_texture_button.texture_normal = texture
	resource_icon_texture_button.tooltip_text = name_
	
	var r_faction = dock.get_relationship(
		Rels.belongs_to_faction
	)
	var target_ = r_faction.target
	var storage: GMSimpleStorage
	if target_ is Faction_ECS:
		storage = target_.storage_node
		
	var dock_quantity = storage.get_storage(
		ship_ref.builtin_resource_id
	)
	var dock_quantity_int = 0
	if dock_quantity:
		dock_quantity_int = dock_quantity.quantity
	
	warehouse_quantity_line_edit.text = "%s" % [
		dock_quantity_int,
	]
	
	var ship_storage: C_CargoStorage = ship.get_component(
		C_CargoStorage
	)
	var ship_quantity: CargoResourceStorageDef = ship_storage.storage.get(
		ship_ref.builtin_resource_id
	)
	var ship_quantity_int = 0
	if ship_quantity:
		ship_quantity_int = ship_quantity.quantity
	
	ship_quantity_line_edit.text = "%s" % [
		ship_quantity_int,
	]
	
	var buy_quantity: float = ship_ref.initial_sell_price * quantity_base 
	buy_button.text = "%s" % [
		buy_quantity,
	]
	
	#var dock_trade_def: TradeResourceDefinition = dock_c_faction.global_trades_as_dict.get(
		#res_id
	#)
	
	# Info: we only need to be able to sell 1
	
	# FIXME: make something like this an option?
	#var extra_space_needed: int = ship_storage_ref.space_per_quantity * base_quantity
	#print("space %s %s %s %s %s" % [
		#ship_storage.space,
		#ship_storage_ref.space_per_quantity,
		#base_quantity,
		#extra_space_needed,
		#ship_storage.max_space,
	#])
	#var extra_weight_needed: int = ship_storage_ref.weight_per_quantity * base_quantity
	#print("space %s %s %s %s %s" % [
		#ship_storage.weight,
		#ship_storage_ref.weight_per_quantity,
		#base_quantity,
		#extra_weight_needed,
		#ship_storage.max_weight,
	#])
	
	var sell_quantity: float = ship_ref.initial_buy_price * quantity_base
	sell_button.text = "%s" % [
		sell_quantity,
	]
	
	# If the ship has nothing to sell, we can't buy
	if ship_quantity_int <= 0:
		buy_button.disabled = true
	else:
		buy_button.disabled = false
	
	# If we don't have anythying to sell, disable the sell button
	if dock_quantity_int <= 0:
		sell_button.disabled = true
	else:
		sell_button.disabled = false
	
	if sell_button.disabled:
		return
	
	print("space %s %s %s %s %s" % [
		name_,
		ship_storage.space,
		ref.space_per_quantity,
		ship_storage.space + ref.space_per_quantity,
		ship_storage.max_space,
	])
	# We only need to be able to sell 1
	if ship_storage.space + ref.space_per_quantity < ship_storage.max_space:
		sell_button.disabled = false
	else:
		sell_button.disabled = true
		return
	
	print("weight %s %s %s %s %s" % [
		name_,
		ship_storage.weight,
		ref.weight_per_quantity,
		ship_storage.weight + ref.weight_per_quantity,
		ship_storage.max_weight,
	])
	# We only need to be able to sell 1
	if ship_storage.weight + ref.weight_per_quantity < ship_storage.max_weight:
		sell_button.disabled = false
	else:
		sell_button.disabled = true
		return
	
	# FIXME: not elegant
	if dock_quantity_int > 0:
		sell_button.disabled = false
		

func _on_BuyButton_button_up() -> void:
	clicked_on_buy.emit(self)

func _on_SellButton_button_up() -> void:
	clicked_on_sell.emit(self)
