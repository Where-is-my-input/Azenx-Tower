extends Label

@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var timer: Timer = $Timer

@export var turns: int = 2

func _ready() -> void:
	Global.nextTurn.connect(nextTurn)

func nextTurn() -> void:
	turns -= 1
	if turns <= 0:
		animation_player.play("fadeOut")

func startTimer(seconds: float) -> void:
	timer.start(seconds)

func _on_timer_timeout() -> void:
	animation_player.play("fadeOut")

func _on_animation_player_animation_finished(_anim_name: StringName) -> void:
	queue_free()
