extends TextureRect
class_name SkillWithProgressTextureRectUI_1

#func _ready() -> void:
	#animate(3.0)

func animate(
	time: float,
):
	#self.material.set_shader_parameter(
		#"instance_shader_parameters/progress",
		#0.0
	#)
	# FIXME: cant use a normal tween
	# I think, not sure, maybe verify that
	var tween = create_tween()
	tween.tween_method(
		func(value: float) -> void:
			#print("value %s" % [
				#value,
			#])
			self.set_instance_shader_parameter(
				"progress",
				value
			),
		0.0,
		1.0,
		time,
	)
