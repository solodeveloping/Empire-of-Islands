extends GridContainer
class_name MoneyAndResourcesContainer

const RESOURCE_CONTROL = preload("uid://dm2nc5paqgg5i")

@onready var control_money: PanelContainer = $ControlMoney

func _ready() -> void:
	NodeUtils.remove_all_children_but_node(
		self,
		control_money
	)
	for resource_type in Resources.Types.values():
		if resource_type == Resources.Types.Wood:
			continue
		
		var instance: ResourceControl = RESOURCE_CONTROL.instantiate()
		
		instance.resource_type = resource_type
		
		self.add_child(instance)
