extends MarginContainer
class_name ShipTradingUI

# TODO: will need the opposite too

# case 1
# own dock, another faction ship

# case 2
# another faction dock, own ship

const SHIP_RESOURCE_TRADING_ITEM_UI = preload("uid://70phmyyr8y6j")

@onready var trade_list_container: VBoxContainer = $VBoxContainer/ScrollContainer/TradeListContainer

@onready var ship_gold_label: Label = $VBoxContainer/VBoxContainer/VBoxContainer/VBoxContainer2/HBoxContainer/ShipGoldLabel
@onready var current_storage_space_label: Label = $VBoxContainer/VBoxContainer/VBoxContainer/VBoxContainer2/HBoxContainer/CurrentStorageSpaceLabel
@onready var current_storage_weight_label: Label = $VBoxContainer/VBoxContainer/VBoxContainer/VBoxContainer2/HBoxContainer/CurrentStorageWeightLabel

var event_bus: EventBus

var space_weight_red_def_dict: Dictionary[int, BuiltinResourceSpaceWeightRefDef] = {}

func _ready() -> void:
	var current_scene = get_tree().current_scene
	if current_scene.has_node("%EventBus"):
		event_bus = current_scene.get_node("%EventBus")

func setup_ship_ui(
	ship: Entity,
	dock: Entity,
):
	var ship_c_custom_trade: C_CustomTrade = ship.get_component(
		C_CustomTrade
	)
	
	NodeUtils.remove_all_children(trade_list_container)
	
	for ref_price: BuiltinDefaultResourceTradePrice in ship_c_custom_trade.global_trades:
		var ui: ShipResourceTradingItemUI = SHIP_RESOURCE_TRADING_ITEM_UI.instantiate()
		trade_list_container.add_child(ui)
		
		var ref: BuiltinResourceSpaceWeightRefDef = space_weight_red_def_dict.get(
			ref_price.builtin_resource_id,
		)
		
		ui.setup(
			ref_price,
			ref,
			ship,
			dock,
			10,
		)
		
		ui.clicked_on_buy.connect(
			_on_item_ui_clicked_on_buy.bind(
				ref_price,
				ship,
				dock,
				10
			)
		)
		ui.clicked_on_sell.connect(
			_on_item_ui_clicked_on_sell.bind(
				ref_price,
				ship,
				dock,
				10
			)
		)
	
	var ship_storage: C_CargoStorage = ship.get_component(
		C_CargoStorage
	)
	_setup_own_ui(
		ship_storage,
	)
	

# Info: the dock buys
func _on_item_ui_clicked_on_buy(
	_ui: ShipResourceTradingItemUI,
	ship_ref_price: BuiltinDefaultResourceTradePrice,
	ship: Entity,
	dock: Entity,
	base_quantity: int,
):
	print("_on_item_ui_clicked_on_buy")
	var r_faction = dock.get_relationship(
		Rels.belongs_to_faction
	)
	var target_ = r_faction.target
	var storage: GMSimpleStorage
	if target_ is Faction_ECS:
		storage = target_.storage_node
	
	var c_faction: C_Faction = target_.get_component(
		C_Faction
	)
	
	var ship_storage: C_CargoStorage = ship.get_component(
		C_CargoStorage
	)
	#var result: GMTakeResult = ship_storage.take_as_much_as_possible(
		#ship_ref_price.builtin_resource_id,
		#base_quantity
	#)
	#if !result.successful:
		## TODO: emit a sound
		#return
	#
	#var money = result.quantity_taken * ship_ref_price.initial_sell_price
	
	var ref: BuiltinResourceSpaceWeightRefDef = space_weight_red_def_dict.get(
		ship_ref_price.builtin_resource_id,
	)
	
	var ship_storage_ref: CargoResourceStorageDef = ship_storage.get_storage_ref(
		ship_ref_price.builtin_resource_id,
	)
	if ship_storage_ref == null:
		ship_storage_ref = CargoResourceStorageDef.new()
		ship_storage.storage.set(
			ship_ref_price.builtin_resource_id,
			ship_storage_ref,
		)
		ship_storage_ref.item_id = ship_ref_price.builtin_resource_id
		
		ship_storage_ref.space_per_quantity = ref.space_per_quantity
		ship_storage_ref.weight_per_quantity = ref.weight_per_quantity
	
	if ship_storage_ref.quantity <= 0:
		return
	
	if c_faction.gold_count < ship_ref_price.initial_sell_price:
		return
	
	# FIXME: should it be done here?
	var quantity: int = 0
	for i in base_quantity:
		quantity += 1
		
		ship_storage_ref.quantity -= 1
		
		ship_storage.space -= ship_storage_ref.space_per_quantity
		ship_storage_ref.space -= ship_storage_ref.space_per_quantity
		
		ship_storage.weight -= ship_storage_ref.weight_per_quantity
		ship_storage_ref.weight -= ship_storage_ref.weight_per_quantity
		
		c_faction.gold_count -= ship_ref_price.initial_sell_price
		
		if ship_storage_ref.quantity <= 0:
			break
		
		if c_faction.gold_count < ship_ref_price.initial_sell_price:
			break
		
	# TODO: make a sound
	
	var _result: GMPutResult = storage.put_as_much_as_possible(
		ship_ref_price.builtin_resource_id,
		quantity,
	)
	var dock_storage_ref: GMStorageRef = storage.get_storage(
		ship_ref_price.builtin_resource_id,
	)
	
	print("bought %s %s" % [
		ship_ref_price.builtin_resource_id,
		quantity,
	])
	
	_setup_own_ui(
		ship_storage,
	)
	
	# we need to update all UIs
	#ui.setup(
		#ship_ref_price,
		#ref,
		#ship,
		#dock,
		#base_quantity,
	#)
	_refresh_items()
	
	event_bus.notify_bought_resource.emit(
		ship_ref_price.builtin_resource_id,
		quantity,
	)
	event_bus.money_updated.emit(
		c_faction.gold_count,
	)
	event_bus.send_resource_updated.emit(
		ship_ref_price.builtin_resource_id,
		dock_storage_ref.quantity
	)
	
	setup_ship_ui(
		ship,
		dock,
	)
	

# dock sells
func _on_item_ui_clicked_on_sell(
	_ui: ShipResourceTradingItemUI,
	ship_ref_price: BuiltinDefaultResourceTradePrice,
	ship: Entity,
	dock: Entity,
	base_quantity: int,
):
	var r_faction = dock.get_relationship(
		Rels.belongs_to_faction
	)
	var target_ = r_faction.target
	var storage: GMSimpleStorage
	if target_ is Faction_ECS:
		storage = target_.storage_node
	
	var c_faction: C_Faction = target_.get_component(
		C_Faction
	)
	
	var ship_storage: C_CargoStorage = ship.get_component(
		C_CargoStorage
	)
	
	var ref: BuiltinResourceSpaceWeightRefDef = space_weight_red_def_dict.get(
		ship_ref_price.builtin_resource_id,
	)
	var ship_storage_ref: CargoResourceStorageDef = ship_storage.get_storage_ref(
		ship_ref_price.builtin_resource_id,
	)
	if ship_storage_ref == null:
		ship_storage_ref = CargoResourceStorageDef.new()
		ship_storage.storage.set(
			ship_ref_price.builtin_resource_id,
			ship_storage_ref,
		)
		ship_storage_ref.item_id = ship_ref_price.builtin_resource_id
		ship_storage_ref.space_per_quantity = ref.space_per_quantity
		ship_storage_ref.weight_per_quantity = ref.weight_per_quantity
		
	
	var dock_storage_ref: GMStorageRef = storage.get_storage(
		ship_ref_price.builtin_resource_id,
	)
	if dock_storage_ref == null:
		dock_storage_ref = GMStorageRef.new(
			ship_ref_price.builtin_resource_id,
		)
		storage.set_storage_ref(
			dock_storage_ref
		)
	
	if dock_storage_ref.quantity <= 0 and !storage.has_infinite_resources:
		#print("no storage in dock")
		return
	
	if ship_storage.gold_count < ship_ref_price.initial_buy_price:
		#print("ship_storage.gold_count < ship_ref_price.initial_buy_price")
		return
	
	# Info: we only need to be able to sell 1
	if ship_storage.space + ship_storage_ref.space_per_quantity >= ship_storage.max_space:
		#print("ship does not have space %s %s %s %s" % [
			#ship_storage.space,
			#ship_storage_ref.space_per_quantity,
			#ship_storage.space + ship_storage_ref.space_per_quantity,
			#ship_storage.max_space,
		#])
		return
	
	# Info: we only need to be able to sell 1
	if ship_storage.weight + ship_storage_ref.weight_per_quantity >= ship_storage.max_weight:
		#print("ship does not have weight %s %s %s %s" % [
			#ship_storage.weight,
			#ship_storage_ref.weight_per_quantity,
			#ship_storage.weight + ship_storage_ref.weight_per_quantity,
			#ship_storage.max_weight,
		#])
		return
	
	# FIXME: should it be done here?
	var quantity: int = 0
	for i in base_quantity:
		quantity += 1
		
		dock_storage_ref.quantity -= 1
		
		ship_storage_ref.quantity += 1
		
		ship_storage.space += ship_storage_ref.space_per_quantity
		ship_storage_ref.space += ship_storage_ref.space_per_quantity
		
		ship_storage.weight += ship_storage_ref.weight_per_quantity
		ship_storage_ref.weight += ship_storage_ref.weight_per_quantity
		
		c_faction.gold_count += ship_ref_price.initial_buy_price
		
		if dock_storage_ref.quantity <= 0 and !storage.has_infinite_resources:
			break
		
		if ship_storage.gold_count < ship_ref_price.initial_buy_price:
			break
	
		if ship_storage.space + ship_storage_ref.space_per_quantity >= ship_storage.max_space:
			break
		
		if ship_storage.weight + ship_storage_ref.weight_per_quantity >= ship_storage.max_weight:
			break
		
	# TODO: make a sound
	
	#print("sold %s %s" % [
		#ship_ref_price.builtin_resource_id,
		#quantity,
	#])
	
	_setup_own_ui(
		ship_storage,
	)
	
	#ui.setup(
		#ship_ref_price,
		#ref,
		#ship,
		#dock,
		#base_quantity,
	#)
	_refresh_items()
	
	event_bus.notify_sold_resource.emit(
		ship_ref_price.builtin_resource_id,
		quantity,
	)
	
	event_bus.money_updated.emit(
		c_faction.gold_count,
	)
	event_bus.send_resource_updated.emit(
		ship_ref_price.builtin_resource_id,
		dock_storage_ref.quantity
	)

func _setup_own_ui(
	ship_storage: C_CargoStorage,
):
	ship_gold_label.text = "%s" % [
		ship_storage.gold_count,
	]
	current_storage_space_label.text = "%s/%s" % [
		ship_storage.space,
		ship_storage.max_space,
	]
	current_storage_weight_label.text = "%s/%s" % [
		ship_storage.weight,
		ship_storage.max_weight,
	]

func _refresh_items():
	# FIXME: are we introducing a problematic memory leak?
	# maybe use weakref
	#weakref()
	for ui: ShipResourceTradingItemUI in trade_list_container.get_children():
		ui.refresh()
