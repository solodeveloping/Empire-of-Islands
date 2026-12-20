extends MarginContainer
class_name SkillBarUI_1

# Also see:
# These are possible UIs we could use
# https://opengameart.org/content/golden-ui-bigger-than-ever-edition
# https://opengameart.org/content/fantasy-class-icons
# https://opengameart.org/content/ui-set-1
# https://opengameart.org/content/rpg-user-interface
# https://opengameart.org/content/rpg-ui-1
# https://opengameart.org/content/rpg-icons-asset-pack
# https://opengameart.org/content/medieval-armor-pixel-art
# https://opengameart.org/content/alot-of-particles-explodeimplode-special-effect-alotofparticles12
# https://opengameart.org/content/rpg-inventory
# https://opengameart.org/content/inventory-ui
# https://opengameart.org/content/fantasy-rpg-icons-0

# Shaders
# https://godotshaders.com/shader/radial-cooldown-shader/
# https://godotshaders.com/shader/sprite-2d-outline/
# https://godotshaders.com/shader/highlight-canvasitem/
# https://godotshaders.com/shader/clockwise-pixel-outline-progress-display/
# https://godotshaders.com/shader/universal-transition-shader/
# https://godotshaders.com/shader/flexible-progress-bar/
# https://godotshaders.com/shader/simple-radial-progress-bar-2/

@onready var skill_with_progress_texture_rect_ui_1: SkillWithProgressTextureRectUI_1 = $PanelContainer/MarginContainer/GridContainer/SkillWithProgressTextureRectUi1

var event_bus: EventBus

func _ready() -> void:
	event_bus = EventBus.get_event_bus_from_current_scene(self)
	event_bus.send_selected_entity_data_changed.connect(
		_event_bus_send_selected_entity_data_changed
	)
	event_bus.send_selected_entity_auto_attack_in_cooldown.connect(
		_event_bus_send_selected_entity_auto_attack_in_cooldown
	)
	
func _event_bus_send_selected_entity_data_changed(
	_entity: Entity
):
	pass

func _event_bus_send_selected_entity_auto_attack_in_cooldown(
	_entity: Entity,
	c_attack: C_Attack
):
	skill_with_progress_texture_rect_ui_1.animate(
		c_attack.attack_cooldown,
	)
