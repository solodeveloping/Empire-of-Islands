@tool
extends PanelContainer
class_name DiplomacyOverviewUI

# Info: if you have troubles with the events of the close button
# the TabContainer handles the event first if the button
# is not at the bottom of the hierarchy
# so just put the button at the bottom of the hierarchy

@onready var tab_container: TabContainer = $TabContainer

@onready var overview: DiplomacyOverviewDetailsUI = $TabContainer/Overview

func show_tab(tab_index: int):
	tab_container.current_tab = tab_index
	
	match tab_index:
		0:
			overview.refresh()
		_:
			push_error("unknown tab_index %s" % [
				tab_index,
			])
	

func _on_CloseTextureButton_button_up() -> void:
	self.hide()
