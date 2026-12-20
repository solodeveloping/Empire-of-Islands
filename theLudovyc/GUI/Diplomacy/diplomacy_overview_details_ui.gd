extends MarginContainer
class_name DiplomacyOverviewDetailsUI

# What to show:
# gold (economy)
# relations
# population
# cities (main city? capital?)
# docks
# flag
# army
# naval capacity
# population satisfaction (could be per tier)
# reputation
# wars
# score (and progress of other victory conditions)

# For the header of factions
const TEXTURE_AND_TEXT_V_BOX_CONTAINER_UI = preload("uid://bde6kd2wpyg0h")

# For the score, gold, population of factions
const DIPLOMACY_NUMBER_UI = preload("uid://cl20qek5qa5px")

# For wars and alliances
const FLAG_RELATIONSHIPS_CONTAINER_UI = preload("uid://3g6ylemcqy2j")

# For the labels on the left of the table
const DIPLOMACY_TABLE_LEFT_LABEL = preload("uid://brg4sm506rajc")

class NumberAndBest:
	var number: int = 0
	var is_best: bool = false
	var is_best_overall: bool = false
	
	func _init(
		number_: int = 0,
		is_best_: bool = false,
		is_best_overall_: bool = false,
	) -> void:
		number = number_
		is_best = is_best_
		is_best_overall = is_best_overall_

@onready var local_player_faction_name_label: Label = $VBoxContainer/GridContainer/LocalPlayerFactionNameLabel

@onready var local_player_score_value_label: Label = $VBoxContainer/GridContainer/HBoxContainer/LocalPlayerScoreValueLabel
@onready var local_player_score_best_indicator_texture_rect: TextureRect = $VBoxContainer/GridContainer/HBoxContainer/CenterContainer2/LocalPlayerScoreBestIndicatorTextureRect

@onready var local_player_treasury_value_label: Label = $VBoxContainer/GridContainer/HBoxContainer2/LocalPlayerTreasuryValueLabel
@onready var local_player_treasury_best_indicator_texture_rect: TextureRect = $VBoxContainer/GridContainer/HBoxContainer2/CenterContainer2/LocalPlayerTreasuryBestIndicatorTextureRect

@onready var local_player_pop_value_label: Label = $VBoxContainer/GridContainer/HBoxContainer3/LocalPlayerPopValueLabel
@onready var local_player_pop_best_indicator_texture_rect: TextureRect = $VBoxContainer/GridContainer/HBoxContainer3/CenterContainer2/LocalPlayerPopBestIndicatorTextureRect

@onready var other_factions_table_grid_container: GridContainer = $VBoxContainer/OtherFactionsTableGridContainer

@onready var metropole_factions_v_box_container: VBoxContainer = $VBoxContainer/MetropoleFactionsVBoxContainer
@onready var metropole_factions_table_grid_container: GridContainer = $VBoxContainer/MetropoleFactionsVBoxContainer/MetropoleFactionsTableGridContainer

@onready var neutral_factions_v_box_container: VBoxContainer = $VBoxContainer/NeutralFactionsVBoxContainer
@onready var neutral_factions_table_grid_container: GridContainer = $VBoxContainer/NeutralFactionsVBoxContainer/NeutralFactionsTableGridContainer

# Star color
# e7d400 was nice, but does not work well with the background

func refresh():
	var name_: String = Global.local_player_c_faction.def.faction_name
	local_player_faction_name_label.text = "%s" % [
		name_,
	]
	local_player_treasury_value_label.text = "%s" % [
		Global.local_player_c_faction.gold_count,
	]
	local_player_score_value_label.text = "%s" % [
		Global.local_player_c_faction.score,
	]
	
	var neutral_entities: Array[Entity] = []
	var metropole_entities: Array[Entity] = []
	var player_entities: Array[Entity] = []
	
	for i in Global.faction_entities.size():
		var entity: Entity = Global.faction_entities[i]
		
		if entity == Global.local_player_faction:
			continue
		
		var c_faction: C_Faction = entity.get_component(
			C_Faction
		)
		if c_faction.def.is_neutral_faction:
			neutral_entities.push_back(entity)
			continue
		if c_faction.def.is_metropole_faction:
			metropole_entities.push_back(entity)
			continue
		if c_faction.def.is_player_faction:
			player_entities.push_back(entity)
	
	if !player_entities.is_empty():
		_display_factions(
			player_entities,
			other_factions_table_grid_container,
			true,
		)
	else:
		push_error("player_entities.is_empty()")
	
	if !metropole_entities.is_empty():
		metropole_factions_v_box_container.show()
		_display_factions(
			metropole_entities,
			metropole_factions_table_grid_container,
			false,
		)
	else:
		# FIXME: maybe a message instead
		metropole_factions_v_box_container.hide()
	
	if !neutral_entities.is_empty():
		neutral_factions_v_box_container.show()
		_display_factions(
			neutral_entities,
			neutral_factions_table_grid_container,
			false,
		)
	else:
		# FIXME: maybe a message instead
		neutral_factions_v_box_container.hide()
	
func _display_factions(
	faction_entities: Array[Entity],
	grid_container: GridContainer,
	is_player_factions: bool,
):
	var column_count: int = faction_entities.size() + 1
	
	NodeUtils.remove_all_children(
		grid_container
	)
	
	grid_container.columns = column_count
	
	var best_score: int = 0
	var best_score_index: int = 0
	var scores: Array[NumberAndBest] = []
	
	var best_gold: int = 0
	var best_gold_index: int = 0
	var gold_counts: Array[NumberAndBest] = []
	
	var best_pop: int = 0
	var best_pop_index: int = 0
	var pop_counts: Array[NumberAndBest] = []
	
	grid_container.add_child(
		Label.new()
	)
	
	# TODO: open issue: iterating with i and value
	for i in faction_entities.size():
		var entity: Entity = faction_entities[i]
		
		if entity == Global.local_player_faction:
			continue
		
		var c_faction: C_Faction = entity.get_component(
			C_Faction
		)
		
		var flag_and_text: TextureAndTextVBoxContainerUi = TEXTURE_AND_TEXT_V_BOX_CONTAINER_UI.instantiate()
		var texture: Texture2D
		if c_faction.def.custom_flag:
			texture = c_faction.def.custom_flag
		elif c_faction.def.nationalities.size() > 0 and c_faction.def.nationalities[0].flag_texture:
			texture = c_faction.def.nationalities[0].flag_texture
		
		grid_container.add_child(
			flag_and_text
		)
		
		flag_and_text.set_texture_and_text(
			texture,
			c_faction.def.faction_name,
		)
		
		scores.push_back(
			NumberAndBest.new(
				c_faction.score,
				false,
			)
		)
		if c_faction.score > best_score:
			best_score_index = i
			best_score = c_faction.score
		
		gold_counts.push_back(
			NumberAndBest.new(
				c_faction.gold_count,
				false,
			)
		)
		if c_faction.gold_count > best_gold:
			best_gold_index = i
			best_gold = c_faction.gold_count
		
		var pop_units = Queries.find_pop_units_of_faction(entity)
		
		pop_counts.push_back(
			NumberAndBest.new(
				pop_units.size(),
				false,
			)
		)
		if pop_units.size() > best_pop:
			best_pop_index = i
			best_pop = pop_units.size()
		
	scores[best_score_index].is_best = true
	gold_counts[best_gold_index].is_best = true
	pop_counts[best_pop_index].is_best = true
	
	if scores[best_score_index].number > Global.local_player_c_faction.score:
		scores[best_score_index].is_best_overall = true
		if is_player_factions:
			local_player_score_best_indicator_texture_rect.hide()
	else:
		if is_player_factions:
			local_player_score_best_indicator_texture_rect.show()
	
	if gold_counts[best_gold_index].number > Global.local_player_c_faction.gold_count:
		gold_counts[best_gold_index].is_best_overall = true
		if is_player_factions:
			local_player_treasury_best_indicator_texture_rect.hide()
	else:
		if is_player_factions:
			local_player_treasury_best_indicator_texture_rect.show()
	
	var local_player_pop_units = Queries.find_pop_units_of_faction(
		Global.local_player_faction
	)
	
	local_player_pop_value_label.text = "%s" % [
		local_player_pop_units.size(),
	]
	
	if pop_counts[best_pop_index].number > local_player_pop_units.size():
		pop_counts[best_pop_index].is_best_overall = true
		if is_player_factions:
			local_player_pop_best_indicator_texture_rect.hide()
	else:
		if is_player_factions:
			local_player_pop_best_indicator_texture_rect.show()
	
	var score_label: Label = DIPLOMACY_TABLE_LEFT_LABEL.instantiate()
	score_label.text = "Score"
	grid_container.add_child(
		score_label
	)
	for score in scores:
		var number_ui: DiplomacyNumberUI = DIPLOMACY_NUMBER_UI.instantiate()
		grid_container.add_child(
			number_ui
		)
		number_ui.set_number(
			score.number,
			score.is_best,
			score.is_best_overall
		)
	
	var treasury_label: Label = DIPLOMACY_TABLE_LEFT_LABEL.instantiate()
	treasury_label.text = "Treasury"
	grid_container.add_child(
		treasury_label
	)
	for score in gold_counts:
		var number_ui: DiplomacyNumberUI = DIPLOMACY_NUMBER_UI.instantiate()
		grid_container.add_child(
			number_ui
		)
		number_ui.set_number(
			score.number,
			score.is_best,
			score.is_best_overall
		)
	
	var population_label: Label = DIPLOMACY_TABLE_LEFT_LABEL.instantiate()
	population_label.text = "Population"
	grid_container.add_child(
		population_label
	)
	for score in pop_counts:
		var number_ui: DiplomacyNumberUI = DIPLOMACY_NUMBER_UI.instantiate()
		grid_container.add_child(
			number_ui
		)
		number_ui.set_number(
			score.number,
			score.is_best,
			score.is_best_overall
		)
	
	var alliances_label: Label = DIPLOMACY_TABLE_LEFT_LABEL.instantiate()
	alliances_label.text = "Alliances"
	# TODO: open issue: unclear what to do for the string
	#alliances_label.add_theme_font_size_override("Font", 20)
	grid_container.add_child(
		alliances_label
	)
	var wars: Array[Array] = []
	var alliances: Array[Array] = []
	for i in faction_entities.size():
		var entity: Entity = faction_entities[i]
		
		if entity == Global.local_player_faction:
			continue
		
		var c_faction: C_Faction = entity.get_component(
			C_Faction
		)
		
		var wars_: Array[FlagRelationshipsContainerUI.RelationshipDefForUI] = []
		var alliances_: Array[FlagRelationshipsContainerUI.RelationshipDefForUI] = []
		
		wars.push_back(wars_)
		alliances.push_back(alliances_)
		
		for rel: FactionRelationDef in c_faction.relationships:
			if rel.official_war:
				var texture: Texture2D
				var faction2: Entity = Global.faction_entities[rel.faction_target_id]
				var c_faction2: C_Faction = faction2.get_component(
					C_Faction
				)
				texture = c_faction2.def.custom_flag
				wars_.push_back(
					FlagRelationshipsContainerUI.RelationshipDefForUI.new(
						texture,
						c_faction2.def.faction_name,
						rel.faction_target_id,
						false,
						true
					)
				)
			else:
				pass
			
			if rel.official_alliance:
				var texture: Texture2D
				var faction2: Entity = Global.faction_entities[rel.faction_target_id]
				var c_faction2: C_Faction = faction2.get_component(
					C_Faction
				)
				texture = c_faction2.def.custom_flag
				alliances_.push_back(
					FlagRelationshipsContainerUI.RelationshipDefForUI.new(
						texture,
						c_faction2.def.faction_name,
						rel.faction_target_id,
						true,
						false
					)
				)
			else:
				pass
	
	for alliance in alliances:
		var instance: FlagRelationshipsContainerUI = FLAG_RELATIONSHIPS_CONTAINER_UI.instantiate()
		grid_container.add_child(
			instance
		)
		
		instance.display_relationships(
			alliance
		)
		
	
	var war_label: Label = DIPLOMACY_TABLE_LEFT_LABEL.instantiate()
	war_label.text = "Wars"
	grid_container.add_child(
		war_label
	)
	for war in wars:
		var instance: FlagRelationshipsContainerUI = FLAG_RELATIONSHIPS_CONTAINER_UI.instantiate()
		grid_container.add_child(
			instance
		)
		
		instance.display_relationships(
			war
		)
	
	
