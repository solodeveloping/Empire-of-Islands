extends Control
class_name CombatFloatingText2D_1

@onready var red_label: Label = $RedLabel
@onready var green_label: Label = $GreenLabel
@onready var red_label_2: Label = $RedLabel2

func _ready() -> void:
	red_label.hide()
	green_label.hide()
	red_label_2.hide()

func set_text(
	value: float,
	is_heal: bool,
	is_target_local_player: bool,
):
	if !is_heal:
		if is_target_local_player:
			red_label_2.text = "-%s" % [
				value
			]
			red_label_2.show()
		else:
			red_label.text = "%s" % [
				value
			]
			red_label.show()
	else:
		green_label.text = "%s" % [
			value
		]
		green_label.show()

func animate():
	var tween = create_tween()
	tween.tween_property(
		self,
		#"global_position",
		"position",
		position + Vector2(
			#randf_range(-1, 1),
			randf_range(-10, 10),
			-40 + randf_range(-10, 10),
			#randf_range(-1, 1)
		),
		#2,
		1.5,
	).from_current()
	#tween.parallel()
	#.as_relative().from_current()
	#.from_current().as_relative()
	tween.tween_callback(self.queue_free)
