extends Control
@onready var igt: Label = $panel/rows/time/igt
@onready var lbl_floor: Label = $panel/rows/floor
@onready var mode: Label = $panel/rows/mode
@onready var button: Button = $panel/rows/button

func _ready() -> void:
	button.grab_focus()
	lbl_floor.text = tr("Floor %d") % Global.floor
	igt.text = Global.timeText()
	match Global.currentGameMode:
		Global.gameMode.ENDLESS:
			mode.text = "Endless Mode"

func _on_button_pressed() -> void:
	get_tree().change_scene_to_file("res://code/HUD/main_menu.tscn")
