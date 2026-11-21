## This is the resources needed for the current production
## Do not use it to define the buildings
extends Component
class_name C_NeededResources

@export
var needs: Array[Resource_Requirement] = []

# TODO: implement this
# IDK how to deal with stacks growing independently
# discard them? keep them?
#@export
#var needs: Array[Resource_Requirement] = []

func _init(
	needs_: Array[Resource_Requirement] = [],
):
	needs = needs_
