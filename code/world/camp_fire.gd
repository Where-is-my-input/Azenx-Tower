extends Node2D

@onready var tile_set: Node2D = $tileSet

## The player by the fire.
var player: Node2D = null

func _ready() -> void:
	tile_set.signalSize(true)
	tile_set.layStone(tile_set.openCells())
	Global.player.get_child(0).global_position = Vector2(224, 160)
	Global.player.enterFloor()
	add_child(Global.player)
	Global.nextTurn.connect(nextTurn)

func _on_bonfire_body_entered(body: Node2D) -> void:
	if body.is_in_group("Player"): player = body

func _process(_delta: float) -> void:
	if player != null:
		player.heal(5 * Global.floor)
		player.regenMana(5 * Global.floor)

func _on_bonfire_body_exited(body: Node2D) -> void:
	if body == player: player = null

func nextTurn() -> void:
	Global.enemyTurn.emit()
