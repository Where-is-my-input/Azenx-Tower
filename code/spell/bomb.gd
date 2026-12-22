extends Node2D

const SPELL: PackedScene = preload("res://code/spell/spell.tscn")
const ENEMY_SPELL: PackedScene = preload("res://code/enemy/enemy_spell.tscn")
const DIRECTIONS: Array[Vector2] = [Vector2(1, 0), Vector2(-1, 0), Vector2(0, 1), Vector2(0, -1),
		Vector2(1, 1), Vector2(-1, 1), Vector2(1, -1), Vector2(-1, -1)]

@export var direction: Vector2 = Vector2.RIGHT
@export var speed: Vector2 = Vector2(16, 16)
@export var damage: int = 5
@export var spellName: String = "Bomb"

@onready var as_bomb: AnimatedSprite2D = $asBomb

var manaDamage: int = 0
var turnsLeft: int = 3
## Explosions still on their way.
var flying: int = DIRECTIONS.size()
## Who dropped it: the player's body, or the boss.
var parent: Node2D = null
var exploded: bool = false
var enemyBomb: bool = false
var danger: Danger = Danger.new()

func _ready() -> void:
	Global.nextTurn.connect(turnEnd)
	add_child(danger)
	parent = get_parent()
	# It lies on the floor, not on who dropped it, and goes when the floor goes.
	var dropper: Node = parent if enemyBomb else parent.get_parent()
	parent.spellFinished()
	parent.remove_child(self)
	dropper.add_sibling(self)
	global_position = parent.global_position

func turnEnd() -> void:
	turnsLeft -= 1
	match turnsLeft:
		1:
			as_bomb.play("1")
			if enemyBomb: markBlast()
		0:
			as_bomb.play("2")
	if turnsLeft <= 0 && !exploded:
		as_bomb.visible = false
		exploded = true
		danger.clear()
		explode()

## The explosions fly until a wall.
func markBlast() -> void:
	var stone: Node2D = get_tree().get_first_node_in_group("stone")
	for towards: Vector2 in DIRECTIONS: danger.markLine(Danger.cellOf(global_position), Vector2i(towards), stone)

func explode() -> void:
	for towards: Vector2 in DIRECTIONS:
		var explosion: Node2D = (ENEMY_SPELL if enemyBomb else SPELL).instantiate()
		explosion.direction = towards
		explosion.manaDamage = manaDamage
		explosion.damage = damage
		if enemyBomb: explosion.tree_exited.connect(spellFinished)
		add_child(explosion)

func spellFinished() -> void:
	flying -= 1
	if flying <= 0:
		queue_free()

func getXP(xp: int = 1) -> void:
	if !is_instance_valid(parent): return
	parent.getXP(xp + randi_range(0, int(sqrt(xp))))
