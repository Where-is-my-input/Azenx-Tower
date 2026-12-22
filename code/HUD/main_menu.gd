extends Control
@onready var btn_arcade: Button = $BoxContainer/VBoxContainer/btnArcade
@onready var txt_seed: LineEdit = $BoxContainer/VBoxContainer/txtSeed
const CREDITS = preload("res://code/HUD/credits.tscn")

func _ready() -> void:
	Global.soundTrack.playMainMenu()
	btn_arcade.grab_focus()
	txt_seed.text = Global.seed
	Global.rememberClimb()

func start(mode: Global.gameMode) -> void:
	Global.soundTrack.playRandom()
	Global.startRun(mode)
	get_tree().change_scene_to_file("res://code/debug/debug.tscn")

func _on_btn_arcade_pressed() -> void:
	start(Global.gameMode.ARCADE)

func _on_btn_endless_pressed() -> void:
	start(Global.gameMode.ENDLESS)

func _on_txt_seed_text_changed(text: String) -> void:
	Global.seed = text


func _on_btn_credits_pressed() -> void:
	add_child(CREDITS.instantiate())


func _on_btn_options_pressed() -> void:
	get_tree().change_scene_to_file("res://code/HUD/options.tscn")


## Up and down leave the seed, also in the middle of typing it.
func _on_txt_seed_gui_input(event: InputEvent) -> void:
	for side: Array in [["ui_up", SIDE_TOP], ["ui_down", SIDE_BOTTOM]]:
		if !event.is_action_pressed(side[0]): continue
		txt_seed.accept_event()
		var next: Control = txt_seed.find_valid_focus_neighbor(side[1])
		if next != null: next.grab_focus()
