extends Node2D
## A normal floor: lays the map, puts everything on it and plays the enemies.

const FLOOR_EXIT: PackedScene = preload("res://code/world/floor_exit.tscn")
const FADE_OUT: PackedScene = preload("res://code/HUD/fade_out.tscn")

const ENEMY: PackedScene = preload("res://code/enemy/zombie.tscn")
const SPIRIT_WOLF: PackedScene = preload("res://code/enemy/spirit_wolf.tscn")
const GOBLIN: PackedScene = preload("res://code/enemy/goblin.tscn")

const SPIKES: PackedScene = preload("res://code/hazards/spikes.tscn")

const COLLECTIBLE: PackedScene = preload("res://code/item/collectible.tscn")
const ITEMS: Dictionary[int, PackedScene] = {
	Global.weaponType.SWORD: preload("res://code/item/sword.tscn"),
	Global.weaponType.AXE: preload("res://code/item/item.tscn"),
	Global.weaponType.FIREBALL: preload("res://code/item/fireball.tscn"),
	Global.weaponType.BOMB: preload("res://code/item/bomb.tscn"),
}

@onready var spawns: Node = $spawns

@export var tile: Node2D

var playerStart: Vector2


func _ready() -> void:
	Global.spawnPlayer.connect(playerSpawn)
	Global.spawnEnemy.connect(spawnEnemy)
	Global.spawnSpike.connect(spawnSpike)
	Global.spawnExit.connect(spawnExit)
	Global.spawnItem.connect(spawnItem)
	Global.dropItem.connect(dropItem)
	Global.nextTurn.connect(nextTurn)
	Global.floorGenerated.connect(floorGenerated)
	tile.generate()

## The middle of a cell of the map.
func centre(cell: Vector2) -> Vector2:
	return cell * 64 + Vector2(32, 32)

func spawnSpike(cell: Vector2) -> void:
	spawn(SPIKES, centre(cell))

func spawnItem(cell: Vector2) -> void:
	match randi_range(0, 5):
		0: spawn(ITEMS[Global.weaponType.SWORD], centre(cell))
		1: spawn(ITEMS[Global.weaponType.AXE], centre(cell))
		2: spawn(COLLECTIBLE, centre(cell))
		3: spawn(ITEMS[Global.weaponType.FIREBALL], centre(cell))
		4: spawn(ITEMS[Global.weaponType.BOMB], centre(cell))

func dropItem(pos: Vector2, kind: Global.weaponType) -> void:
	spawn(ITEMS[kind], pos)

func floorGenerated() -> void:
	Global.player.get_child(0).global_position = playerStart
	Global.player.get_child(0).dead.connect(gameOver)
	Global.player.enterFloor()
	Global.player.setCameraOffset(0)
	add_child(Global.player)

func gameOver() -> void:
	add_child(FADE_OUT.instantiate())

func playerSpawn(cell: Vector2) -> void:
	playerStart = centre(cell)

func spawnEnemy(cell: Vector2) -> void:
	if Global.floor < 25 && randi_range(1, 4) == 4: return
	match randi_range(0, 2):
		Global.enemyType.SPIRIT_WOLF:
			spawn(SPIRIT_WOLF, centre(cell))
		Global.enemyType.GOBLIN:
			spawn(GOBLIN, centre(cell))
		_:
			spawn(ENEMY, centre(cell))

func spawnExit(cell: Vector2) -> void:
	spawn(FLOOR_EXIT, centre(cell))

func spawn(what: PackedScene, pos: Vector2) -> void:
	var node: Node2D = what.instantiate()
	node.position = pos
	var body: Node = node.get_child(0)
	if body.is_in_group("Enemy"):
		body.level = int(Global.enemyLevel(Global.floor))
		body.levelScale()
	spawns.add_child(node)

func nextTurn() -> void:
	await get_tree().create_timer(0.01, false).timeout
	# An enemy may be gone by the time its turn comes.
	for enemy: Variant in spawns.get_children():
		if !is_instance_valid(enemy) || !enemy.is_in_group("Enemy") || !(enemy.get_child(0) is CharacterBody2D): continue
		enemy.get_child(0).playTurn()
		if enemy.get_child(0).is_in_group("PlayTurn"): await get_tree().create_timer(0.01, false).timeout
	Global.enemyTurn.emit()
