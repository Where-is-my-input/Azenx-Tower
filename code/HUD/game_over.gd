extends Control
@onready var igt: Label = $VBoxContainer/HBoxContainer3/igt
@onready var lbl_floor_number: Label = $VBoxContainer/HBoxContainer/lblFloorNumber
@onready var mode: Label = $VBoxContainer/HBoxContainer2/mode
@onready var button: Button = $Button

func _ready() -> void:
	button.grab_focus()
	lbl_floor_number.text = str(Global.floor)
	igt.text = Global.timeText()
	match Global.currentGameMode:
		Global.gameMode.ENDLESS:
			mode.text = "Endless Mode"

func _on_button_pressed() -> void:
	get_tree().change_scene_to_file("res://code/HUD/main_menu.tscn")
