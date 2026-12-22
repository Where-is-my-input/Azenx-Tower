extends Node2D

const ENEMY_SPELL: PackedScene = preload("res://code/enemy/enemy_spell.tscn")
const BOMB: PackedScene = preload("res://code/spell/bomb.tscn")
const ONE_HUNDRED_SWINGS: PackedScene = preload("res://code/boss/one_hundred_swings.tscn")

@onready var firehell: Node = $firehell
@onready var cb_boss: CharacterBody2D = $cbBoss
@onready var bombshelling: Node = $bombshelling

func floorOver() -> void:
	get_parent().floorOver()

func spellFinished() -> void:
	cb_boss.attacking = false
	cb_boss.prepareAttack()
	Global.enemyTurn.emit()

func spawnFirehell() -> void:
	for place: Node2D in firehell.get_children():
		if randi_range(0, 2) == 0: continue
		var fire: Node2D = ENEMY_SPELL.instantiate()
		fire.direction = Vector2.DOWN
		fire.damage = cb_boss.atk
		add_child(fire)
		fire.global_position = place.global_position
	spellFinished()

func bombShelling() -> void:
	for place: Node2D in bombshelling.get_children():
		if randi_range(0, 2) == 0: continue
		var bomb: Node2D = BOMB.instantiate()
		bomb.enemyBomb = true
		bomb.damage = cb_boss.atk
		add_child(bomb)
		bomb.global_position = place.global_position
	spellFinished()

func oneHundredSwings() -> void:
	var swings: Node2D = ONE_HUNDRED_SWINGS.instantiate()
	swings.damage = cb_boss.atk
	add_child(swings)
	swings.global_position = cb_boss.global_position
