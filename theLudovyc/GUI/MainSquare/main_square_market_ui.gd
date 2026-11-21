extends MarginContainer
class_name MainSquareMarketUI

const MAIN_SQUARE_RESOURCE_TRADING_ITEM_UI = preload("uid://bnxfyc4umhh6n")

@onready var trade_list_container: VBoxContainer = $VBoxContainer/ScrollContainer/TradeListContainer

var trade_list: Array[TradeResourceDefinition] = []

func update_trades(
	trade_list_: Array[TradeResourceDefinition]
):
	#print("update_trades")
	trade_list = trade_list_
	NodeUtils.remove_all_children(trade_list_container)
	
	var id: int = 0
	for item in trade_list:
		var instance: MainSquareResourceTradingItemUI = MAIN_SQUARE_RESOURCE_TRADING_ITEM_UI.instantiate()
		trade_list_container.add_child(instance)
		
		instance.update_item(
			id,
			item,
		)
		instance.trade_changed.connect(
			_on_resource_trade_changed
		)
		
		id += 1

func _on_resource_trade_changed(
	_id: int,
	_item: TradeResourceDefinition
):
	print("_on_resource_trade_changed")
