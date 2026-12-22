extends Node2D

@onready var tile_set: Node2D = $tileSet

func _ready() -> void:
	tile_set.signalSize()
	tile_set.layStone(tile_set.openCells())
	Global.player.get_child(0).global_position = Vector2(608, 544)
	Global.player.get_child(0).dead.connect(gameOver)
	Global.player.enterFloor()
	Global.player.setCameraOffset(-2)
	add_child(Global.player)
	Global.soundTrack.playBoss()

func gameOver() -> void:
	get_tree().change_scene_to_file("res://code/HUD/game_over.tscn")

## The boss is beaten. A blow that also ends the climber counts first.
func floorOver() -> void:
	win.call_deferred()

func win() -> void:
	var body: Node2D = Global.player.get_child(0)
	if body.hp <= 0 || !body.is_inside_tree(): return
	Global.soundTrack.playRandom()
	if Global.currentGameMode == Global.gameMode.ARCADE: Global.timing = false
	body.leaveFloor()
	await get_tree().create_timer(1).timeout
	if Global.currentGameMode == Global.gameMode.ARCADE:
		get_tree().change_scene_to_file("res://code/HUD/you_win.tscn")
	else:
		Global.floor += 1
		Global.changeFloor()
