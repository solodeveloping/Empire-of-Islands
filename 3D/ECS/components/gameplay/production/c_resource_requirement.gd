## This is the resource that defines what resources are needed
extends Component
class_name C_ResourceRequirement

# TODO: maybe a C_Consumption

@export
var requirements: Array[Resource_Requirement] = []

@export
var either_of_requirements: Array[Resource_Requirement] = []

func _init(
	requirements_: Array[Resource_Requirement] = [],
	either_of_requirements_: Array[Resource_Requirement] = [],
):
	requirements = requirements_
	either_of_requirements = either_of_requirements_
