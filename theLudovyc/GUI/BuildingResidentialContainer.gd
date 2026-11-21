extends HBoxContainer
class_name BuildingResidentialContainer

@onready var resident_label = $ValueLabel

# Info : this is the script to display residential buildings information
# the ones on the map, when clicked on
# it does not display production buildings information

func update_infos(building_id: Buildings.Ids):
	print("BuildingResidentialContainer:update_infos")
	resident_label.text = Helper.get_string_from_signed_int(
		Buildings.get_max_workers(building_id)
	)

func update_infos_ecs(building: Entity):
	print("BuildingResidentialContainer:update_infos")
	var c_housing: C_HousingCapacity = building.get_component(
		C_HousingCapacity
	)
	resident_label.text = "%s/%s" % [
		c_housing.current,
		c_housing.maximum,
	]
	
