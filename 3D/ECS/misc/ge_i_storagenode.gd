@abstract
extends Node
class_name I_StorageNode

func set_storage(
	_item_id: int,
	_quantity: int,
	_max_quantity: int
) -> GMSetStorageResult:
	return null

func set_storage_ref(
	_ref: GMStorageRef
) -> GMSetStorageResult:
	return null
	
func take_at_least(
	_item_id: int,
	_quantity: int
) -> GMTakeResult:
	return null

func take_as_much_as_possible(
	_item_id: int,
	_quantity: int
) -> GMTakeResult:
	return null

func take_all(
	_item_id: int
) -> GMTakeResult:
	return null

func put_as_much_as_possible(
	_item_id: int,
	_quantity: int
) -> GMPutResult:
	return null
