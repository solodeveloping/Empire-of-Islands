extends System
class_name VictorySystem

signal player_has_won(
	winner_entity: Entity,
	is_local_player: bool,
)

# All the possibilities:
# win conditions / victory conditions
# score
# gold / economic
# Domination / military / conquest
# science / scientific
# wonders / sacred
# cultural
# time limit
# king / regicide
# landmark
# special conditions (scenario)

func sub_systems():
	return [
		[
			ECS.world.query.with_all([
				C_Faction,
			])\
			#.enabled()\
			.iterate([
				C_Faction
			])\
			,
			assess_factions
		],
	]	

func setup():
	print("BuildingDebugSystem:setup")
	set_tick_rate(0.25)

func assess_factions(
	entities: Array[Entity],
	components: Array,
	_delta: float,
):
	var C_Faction_Index: int = 0
	
	# TODO: multiple winners
	var faction_winner: Entity
	var c_faction_winner: C_Faction
	
	for i in entities.size():
		var entity: Entity = entities[i]
		
		var c_faction: C_Faction = components[C_Faction_Index][i]
		
		if Global.score_victory_enabled:
			if c_faction.score >= Global.score_victory_threshold:
				faction_winner = entity
				c_faction_winner = c_faction
				break
	
	if faction_winner:
		player_has_won.emit(
			faction_winner,
			c_faction_winner.faction_id == Global.local_player_c_faction.faction_id,
		)
	
