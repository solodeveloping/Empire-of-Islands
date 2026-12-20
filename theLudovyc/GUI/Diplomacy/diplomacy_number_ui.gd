extends MarginContainer
class_name DiplomacyNumberUI

@onready var texture_rect: TextureRect = $HBoxContainer/TextureRect
@onready var bold_label: Label = $HBoxContainer/BoldLabel
@onready var normal_label: Label = $HBoxContainer/NormalLabel


func set_number(
	number: int,
	is_best: bool,
	is_best_overall: bool,
):
	if is_best or is_best_overall:
		bold_label.text = "%s" % [
			number,
		]
		normal_label.hide()
		bold_label.show()
	else:
		normal_label.text = "%s" % [
			number,
		]
		normal_label.show()
		bold_label.hide()
	
	if is_best_overall:
		texture_rect.show()
	else:
		texture_rect.hide()
	
