class_name Rels

static var belongs_to: Relationship = Relationship.new(
	R_BelongsTo.new(),
	null
)
static var is_extension_of: Relationship = Relationship.new(
	R_IsExtensionOf.new(),
	null
)
static var is_possible_extension_of: Relationship = Relationship.new(
	R_IsPossibleExtensionOf.new(),
	null
)
static var going_to: Relationship = Relationship.new(R_GoingTo.new(), null)
static var works_at: Relationship = Relationship.new(R_WorksAt.new(), null)
static var travels_in: Relationship = Relationship.new(R_TravelsIn.new(), null)
static var lives_in: Relationship = Relationship.new(R_LivesIn.new(), null)
static var built_on: Relationship = Relationship.new(R_BuiltOn.new(), null)
static var is_on_island: Relationship = Relationship.new(R_IsOnIsland.new(), null)
static var belongs_to_faction: Relationship = Relationship.new(R_BelongsToFaction.new(), null)
static var waiting_at_dock: Relationship = Relationship.new(
	R_WaitingAtDock.new(), null
)

static var information_is_being_debugged_by: Relationship = Relationship.new(
	R_InformationIsBeingDebuggedBy.new(), null
)

static func create_belongs_to(parent: Entity) -> Relationship:
	return Relationship.new(R_BelongsTo.new(), parent)

static func create_is_extension_of(parent: Entity) -> Relationship:
	return Relationship.new(R_IsExtensionOf.new(), parent)

static func create_is_possible_extension_of(parent: Entity) -> Relationship:
	return Relationship.new(R_IsPossibleExtensionOf.new(), parent)

static func create_going_to(parent: Entity) -> Relationship:
	return Relationship.new(R_GoingTo.new(), parent)
	
static func create_works_at(parent: Entity) -> Relationship:
	return Relationship.new(R_WorksAt.new(), parent)

static func create_travels_in(parent: Entity) -> Relationship:
	return Relationship.new(R_TravelsIn.new(), parent)

static func create_lives_in(parent: Entity) -> Relationship:
	return Relationship.new(R_LivesIn.new(), parent)

static func create_built_on(parent: Entity) -> Relationship:
	return Relationship.new(R_BuiltOn.new(), parent)

static func create_is_on_island(parent: Entity) -> Relationship:
	return Relationship.new(R_IsOnIsland.new(), parent)

static func create_information_is_being_debugged_by(parent: Entity) -> Relationship:
	return Relationship.new(
		R_InformationIsBeingDebuggedBy.new(), parent
	)

static func create_belongs_to_faction(parent: Entity) -> Relationship:
	return Relationship.new(R_BelongsToFaction.new(), parent)

static func create_waiting_at_dock(parent: Entity) -> Relationship:
	return Relationship.new(R_WaitingAtDock.new(), parent)
