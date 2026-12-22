extends Control
## The options, opened from the main menu as a screen or from the pause menu on
## top of the floor.

signal closed

@onready var menu: WimiSettingsMenu = $WimiSettingsMenu
@onready var aspsfx: AudioStreamPlayer = $sfx
@onready var aspva: AudioStreamPlayer = $va

func _enter_tree() -> void:
	($WimiSettingsMenu as WimiSettingsMenu).show_display = !OS.has_feature("web")

func _ready() -> void:
	Settings.setting_changed.connect(sample)
	menu.closed.connect(leave)
	menu.open()

## Lets the player hear the volume they are setting.
func sample(section: String, key: String, _value: Variant) -> void:
	if section != "audio": return
	if key == "sfx" && !aspsfx.playing: aspsfx.play()
	if key == "va" && !aspva.playing: aspva.play()

func leave() -> void:
	if closed.get_connections().is_empty():
		get_tree().change_scene_to_file("res://code/HUD/main_menu.tscn")
	else:
		closed.emit()
		queue_free()
