extends Component
class_name C_Workers
## This indicates the workers working in the building

# TODO: rename to worker by pop type

@export
var workers: Dictionary[int, WorkerQuantity] = {}

# This is instantiated by default if not passed
# If they are not present, the building will not produce
@export
var present_workers: Dictionary[int, WorkerQuantity] = {}

# Info: this is designed to add workers only for the worker you need
func _init(
	workers_: Dictionary[int, WorkerQuantity] = {},
	present_workers_: Dictionary[int, WorkerQuantity] = {},
):
	workers = workers_
	if present_workers_.is_empty():
		present_workers_ = {}
		for key in workers.keys():
			var val: WorkerQuantity =  workers.get(key)
			present_workers.set(
				key,
				WorkerQuantity.new(
					val.worker_type,
					val.worker_count,
				)
			)
	else:
		present_workers = present_workers_

func get_total_worker_count() -> int:
	var result = 0
	
	for worker_quantity: WorkerQuantity in workers.values():
		result += worker_quantity.worker_count
	
	return result
