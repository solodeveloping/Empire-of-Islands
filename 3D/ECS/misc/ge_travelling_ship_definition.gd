extends Resource
class_name GE_TravellingShipDefinition

@export
var scene: PackedScene

@export
var forced_population_count: int = -1

@export
var population_min_capacity: int = 10

@export
var population_max_capacity: int = 10

@export
var costs: Array[CostDefinition] = []

# TODO: use this for spawn

@export
var initial_health: float = 250

@export
var speed: float = 100

@export
var cannons: int = 20

@export
var max_weight: int = 0

@export
var max_space: int = 0
