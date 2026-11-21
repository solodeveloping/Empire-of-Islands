extends MarginContainer
class_name MainSquareResourceTradingItemUI

signal trade_changed(
	id: int,
	item: TradeResourceDefinition
)

@onready var resource_icon_texture_button: TextureButton = $HBoxContainer/ResourceIconTextureButton
@onready var warn_label: Label = $HBoxContainer/ResourceIconTextureButton/WarnLabel

@onready var sell_min_quantity_text_edit: LineEdit = $HBoxContainer/SellMinQuantityTextEdit
@onready var sell_min_price_text_edit: LineEdit = $HBoxContainer/SellMinPriceTextEdit

var id: int = 0
var item: TradeResourceDefinition

var quantity_change: int = 1

func update_item(
	id_: int,
	item_: TradeResourceDefinition
):
	id = id_
	item = item_

	sell_min_quantity_text_edit.text = "%s" % [
		item.sell_min_quantity,
	]
	sell_min_price_text_edit.text = "%s" % [
		item.sell_min_price,
	]
	
	#buy_max_quantity_text_edit.text = "%s" % [
		#item.buy_max_quantity,
	#]
	#buy_max_price_text_edit.text = "%s" % [
		#item.buy_max_price,
	#]
	
	update_resource_icon()
	
	resource_icon_texture_button.tooltip_text = item.item_name
	
	#assess_prices()

#func assess_prices():
	#if item.buy_max_price > 0 and item.sell_min_price > 0:
		#if item.buy_max_price > item.sell_min_price:
			#warn_label.show()
		#else:
			#warn_label.hide()
	#else:
		#warn_label.hide()
	# The buying price is above the selling price

func update_resource_icon():
	# Info: can't use resource_icon_texture_button.disabled
	if item.enabled:
		resource_icon_texture_button.texture_normal = item.res_icon_normal
		resource_icon_texture_button.tooltip_text = "selling"
		
		warn_label.show()
	else:
		resource_icon_texture_button.texture_normal = item.res_icon_disabled
		resource_icon_texture_button.tooltip_text = "hoarding"
		
		warn_label.hide()

func _on_ResourceIconTextureButton_button_up() -> void:
	item.enabled = !item.enabled
	update_resource_icon()
	trade_changed.emit(
		id,
		item,
	)

func _on_SellMinQuantityTextEdit_text_changed(new_text: String) -> void:
	if new_text.is_valid_int():
		item.sell_min_quantity = new_text.to_int()
	trade_changed.emit(
		id,
		item,
	)

func _on_UpTextureButton_button_up() -> void:
	item.sell_min_quantity += quantity_change
	sell_min_quantity_text_edit.text = "%s" % [
		item.sell_min_quantity,
	]
	trade_changed.emit(
		id,
		item,
	)

func _on_DownTextureButton_button_up() -> void:
	item.sell_min_quantity -= quantity_change
	sell_min_quantity_text_edit.text = "%s" % [
		item.sell_min_quantity,
	]
	trade_changed.emit(
		id,
		item,
	)

func _on_SellMinPriceTextEdit_text_changed(new_text: String) -> void:
	if new_text.is_valid_int():
		item.sell_min_price = new_text.to_int()
	trade_changed.emit(
		id,
		item,
	)

func _on_SellMinPriceUpTextureButton_button_up() -> void:
	item.sell_min_price += quantity_change
	sell_min_price_text_edit.text = "%s" % [
		item.sell_min_price,
	]
	trade_changed.emit(
		id,
		item,
	)

func _on_SellMinPriceDownTextureButton_button_up() -> void:
	item.sell_min_price -= quantity_change
	sell_min_price_text_edit.text = "%s" % [
		item.sell_min_price,
	]
	trade_changed.emit(
		id,
		item,
	)
