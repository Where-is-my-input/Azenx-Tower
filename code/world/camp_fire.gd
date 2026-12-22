extends Node2D

var player = null
@onready var tile_set: Node2D = $tileSet

func _ready():
	tile_set.signalSize(true)
	Global.player.get_child(0).global_position = Vector2(224,160)
	Global.player.enterFloor()
	add_child(Global.player)
	Global.connect("nextTurn", nextTurn)

func _on_bonfire_body_entered(body: Node2D) -> void:
	player = body

func _process(delta: float) -> void:
	if player != null && player.is_in_group("Player"):
		player.heal(5 * Global.floor)
		player.regenMana(5 * Global.floor)

func _on_bonfire_body_exited(body: Node2D) -> void:
	player = null

func nextTurn():
	Global.enemyTurn.emit()
