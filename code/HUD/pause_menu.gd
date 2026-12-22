extends CanvasLayer
## Stops the game and offers the way out of a run.

const OPTIONS: PackedScene = preload("res://code/HUD/options.tscn")

@onready var screen: Control = $screen
@onready var buttons: PanelContainer = $screen/buttons
@onready var btn_resume: Button = $screen/buttons/rows/btnResume
@onready var btn_options: Button = $screen/buttons/rows/btnOptions

var options: Control = null

func _ready() -> void:
	screen.hide()

func _exit_tree() -> void:
	if screen.visible: get_tree().paused = false

func _unhandled_input(event: InputEvent) -> void:
	if options != null: return
	if screen.visible:
		if event.is_action_pressed("pause") || event.is_action_pressed("ui_cancel"):
			get_viewport().set_input_as_handled()
			resume()
	elif event.is_action_pressed("pause") && Global.player.is_inside_tree():
		get_viewport().set_input_as_handled()
		pause()

func pause() -> void:
	get_tree().paused = true
	screen.show()
	btn_resume.grab_focus()

func resume() -> void:
	screen.hide()
	get_tree().paused = false

func _on_btn_options_pressed() -> void:
	options = OPTIONS.instantiate()
	options.closed.connect(_on_options_closed)
	buttons.hide()
	add_child(options)

func _on_options_closed() -> void:
	options = null
	buttons.show()
	btn_options.grab_focus()

func _on_btn_main_menu_pressed() -> void:
	resume()
	Global.leaveRun()
