extends Label

@onready var animation_player: AnimationPlayer = $AnimationPlayer

var type: Global.logType = Global.logType.DAMAGE
var value: String = ""

func _ready() -> void:
	text = value
	match type:
		Global.logType.DAMAGE:
			modulate = Color.RED
			animation_player.play("damage")
		Global.logType.HEAL:
			modulate = Color.GREEN
			animation_player.play("heal")
		Global.logType.LEVEL_UP:
			animation_player.play("levelUp")
		Global.logType.MANA:
			animation_player.play("mana")
		Global.logType.XP:
			animation_player.play("xp")

func setValues(t: Global.logType, v: String) -> void:
	type = t
	value = v

func _on_animation_player_animation_finished(_anim_name: StringName) -> void:
	queue_free()
