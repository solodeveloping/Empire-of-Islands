extends Component
class_name C_SlotProduction

@export
var slot_count: int

@export
var slots: Array[SlotProduction] = []

func _init(
	## this is for generating the slots
	production_time_: float = 0,
	## this is for generating the slots
	slot_count_: int = 0,
	## this is for generating the slots
	original_slot_resource_id_: int = 0,
	## this is for generating the slots
	original_slot_production_per_cycle_: int = 0,
	## will be generated if not provided
	slots_: Array[SlotProduction] = [],
) -> void:
	slot_count = slot_count_
	slots = slots_
	
	if slots.is_empty():
		for i in slot_count_:
			slots.push_back(
				SlotProduction.new(
					production_time_,
					original_slot_resource_id_,
					original_slot_production_per_cycle_,
				)
			)
	else:
		slot_count = slots.size()
	
	if slots.size() != slot_count_:
		push_error("%s slots.size() %s != slot_count_ %s" % [
			parent.get_path(),
			slots.size(),
			slot_count_,
		])

func remove_one_slot():
	slots.pop_back()
	slot_count = slots.size()

func add_slot(
	slot: SlotProduction
):
	slots.push_back(slot)
	slot_count = slots.size()
