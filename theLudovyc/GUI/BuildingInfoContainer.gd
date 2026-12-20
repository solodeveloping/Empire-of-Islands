extends TabContainer
class_name BuildingInfoContainer

# Info: this does not have an UI currently
# It's inside the UI of [BuildingContainer]

@onready var building_residential_container: BuildingResidentialContainer = $BuildingResidentialContainer

@onready var building_producing_container: BuildingProducingContainer = $BuildingProducingContainer

enum Tabs { Residential, Producing }


func show_building_info_tab(tab_id: Tabs, building_id: Buildings.Ids):
	visible = true

	current_tab = tab_id

	get_child(tab_id).update_infos(building_id)


func update_infos(building_id: Buildings.Ids):
	match Buildings.get_building_type(building_id):
		Buildings.Types.Residential:
			show_building_info_tab(Tabs.Residential, building_id)

		Buildings.Types.Producing:
			show_building_info_tab(Tabs.Producing, building_id)

		_:
			push_error("type not managed %s %s" % [
				building_id,
				Buildings.get_building_type(building_id)
			])
			visible = false

func update_infos_ecs(
	building_id: Buildings.Ids,
	building: Entity,
):
	visible = true
	match Buildings.get_building_type(building_id):
		Buildings.Types.Residential:
			current_tab = Tabs.Residential
			building_residential_container.update_infos_ecs(
				building
			)
		Buildings.Types.Producing:
			#show_building_info_tab(Tabs.Producing, building_id)
			current_tab = Tabs.Producing
			building_producing_container.update_infos_ecs(
				building
			)
		_:
			push_error("type not managed %s %s" % [
				building_id,
				Buildings.get_building_type(building_id)
			])
			visible = false
