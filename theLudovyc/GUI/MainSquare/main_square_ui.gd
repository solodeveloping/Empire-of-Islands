extends PanelContainer
class_name MainSquareUI

@onready var tab_container: TabContainer = $TabContainer
@onready var market: MainSquareMarketUI = $TabContainer/Market

# TODO: pause as an option
# when opening

func update_trades(
	trade_list_: Array[TradeResourceDefinition]
):
	print("update_trades")
	market.update_trades(
		trade_list_
	)

func _on_CloseTextureButton_button_up() -> void:
	self.hide()
