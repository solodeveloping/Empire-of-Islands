class_name C_WorkerRequirement
extends Component
## This indicates the workers needed for the production to work

@export 
var requirements: Dictionary[int, Worker_Requirement] = {}

func _init(
	requirements_: Array[Worker_Requirement] = [],
):
	# Info: transforming to Dictionary
	for requirement in requirements_:
		requirements.set(
			requirement.worker_type,
			requirement
		)

func get_total_requirement_count() -> int:
	var result = 0
	
	for req: Worker_Requirement in requirements.values():
		result += req.worker_count
	
	return result
