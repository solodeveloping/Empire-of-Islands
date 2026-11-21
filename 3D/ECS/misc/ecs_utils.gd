extends Node
class_name ECSUtils

static func remove_working_data(
	cmd: CommandBuffer,
	entity: Entity,
	c_pop_unit: C_PopUnit,
):
	c_pop_unit.is_working = false
	cmd.remove_component(
		entity,
		C_Working,
	)
	cmd.remove_relationship(
		entity,
		Rels.works_at
	)

static func add_working_data(
	cmd: CommandBuffer,
	pop_unit: Entity,
	building: Entity,
	c_pop_unit: C_PopUnit,
	c_working: C_Working,
):
	c_pop_unit.is_working = true
	cmd.add_relationship(
		pop_unit,
		Rels.create_works_at(building),
	)
	cmd.add_component(
		pop_unit,
		c_working,
	)
	cmd.remove_component(
		pop_unit,
		C_JobLess,
	)
