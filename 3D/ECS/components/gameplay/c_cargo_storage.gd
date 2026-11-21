extends Component
class_name C_CargoStorage

# TODO: make this an option
# could be a resource
@export
var gold_count: int = 0

@export
var storage: Dictionary[int, CargoResourceStorageDef] = {}

@export
var max_weight: int = 0

@export
var max_space: int = 0

@export
var weight: int = 0

@export
var space: int = 0

func _init(
	gold_count_: int = 0,
	max_weight_: int = 0,
	max_space_: int = 0,
) -> void:
	gold_count = gold_count_
	max_weight = max_weight_
	max_space = max_space_

func get_storage_ref(
	item_id: int,
) -> CargoResourceStorageDef:
	return storage.get(item_id)

func take_as_much_as_possible(
	item_id: int,
	quantity: int
) -> GMTakeResult:
	var result := GMTakeResult.new()
	
	if !storage.has(item_id):
		result.successful = false
		return result
		
	var storage_ref: CargoResourceStorageDef = storage.get(item_id)
	if !storage_ref:
		push_error("could not find storage when should have %s" % item_id)
		result.successful = false
		return result
	
	if storage_ref.quantity <= 0:
		result.successful = false
		return result
	
	result.quantity_taken = storage_ref.quantity - quantity
	if result.quantity_taken < 0:
		result.quantity_taken = quantity + result.quantity_taken
	
	storage_ref.quantity -= result.quantity_taken
	
	result.successful = true
	
	weight -= result.quantity_taken * storage_ref.weight_per_quantity
	space -= result.quantity_taken * storage_ref.space_per_quantity
	
	return result
