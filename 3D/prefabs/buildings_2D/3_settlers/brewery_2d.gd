@tool
extends Entity
class_name Brewery2D_ECS

func define_components() -> Array:
	return [
		C_Building.new(Buildings.Ids.Brewery),
		C_Name.new("Brewery"),
		C_Transform2D.new(),
		C_Health.new(100),
		C_Production.new(
			Resources.Types.Beer,
			1,
			3.0
		),
		C_ResourceRequirement.new([
			Resource_Requirement.new(
				Resources.Types.Hops,
				1
			),
			# Info: it's actually a lot more wheat than hops
			# like 70/100 more
			Resource_Requirement.new(
				Resources.Types.Wheat,
				10
			),
		]),
		C_WorkerRequirement.new(
			[
				Worker_Requirement.new(
					Populations.Types.Sailor,
					2,
					1
				)
			]
		),
		C_Workers.new({
			Populations.Types.Sailor: WorkerQuantity.new(
				Populations.Types.Sailor,
				0
			)
		}),
		C_CircularVision.new(250),
	]

func on_ready():
	ECSBuilding2DUtils.setup_trans_and_vision(
		self
	)

var visual_node: Node
func set_visual_node(node: Node):
	visual_node = node

func get_visual_node() -> Node:
	return visual_node

func show_production_stoppped_indicator():
	visual_node.show_production_stoppped_indicator()

func hide_production_stoppped_indicator():
	visual_node.hide_production_stoppped_indicator()

func _on_vision_area_area_entered(
	area: Area2D
):
	#print("_on_vision_area_area_entered %s %s" % [
		#self.get_path(),
		#area.get_path(),
	#])
	if area == self or area.get_parent() == self:
		return
	
	if !area.get_parent().has_method("handle_area_entered"):
		return
	
	if area.get_parent().get_meta(StaticFactions.BELONGS_TO_LOCAL_PLAYER_META, false):
		return
	
	area.get_parent().handle_area_entered(self)

func _on_vision_area_area_exited(
	area: Area2D
):
	#print("_on_vision_area_area_exited %s %s" % [
		#self.get_path(),
		#area.get_path(),
	#])
	if area == self or area.get_parent() == self:
		return
	
	if !area.get_parent().has_method("handle_area_exited"):
		return
	
	if area.get_parent().get_meta(StaticFactions.BELONGS_TO_LOCAL_PLAYER_META, false):
		return
	
	area.get_parent().handle_area_exited(self)
