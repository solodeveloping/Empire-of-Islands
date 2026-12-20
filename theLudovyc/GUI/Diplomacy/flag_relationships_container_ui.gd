extends MarginContainer
class_name FlagRelationshipsContainerUI

class RelationshipDefForUI:
	var texture: Texture2D
	var tooltip: String
	var faction_id: int
	var is_alliance: bool
	var is_war: bool
	
	func _init(
		texture_: Texture2D,
		tooltip_: String,
		faction_id_: int,
		is_alliance_: bool,
		is_war_: bool,
	) -> void:
		texture = texture_
		tooltip = tooltip_
		faction_id = faction_id_
		is_alliance = is_alliance_
		is_war = is_war_

const FLAG_RELATIONSHIP_UI = preload("uid://cvhow7aj5abv0")

@onready var grid_container: GridContainer = $GridContainer

func display_relationships(
	relationships: Array[RelationshipDefForUI],
):
	NodeUtils.remove_all_children(grid_container)
	
	if relationships.is_empty():
		return
	
	for relationship in relationships:
		var instance: FlagRelationshipUI = FLAG_RELATIONSHIP_UI.instantiate()
		grid_container.add_child(instance)
		
		instance.display_relationship(
			relationship.texture,
			relationship.faction_id == Global.local_player_c_faction.faction_id,
			relationship.is_alliance,
			relationship.is_war,
		)
		
	
