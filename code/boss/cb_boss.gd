extends CharacterBody2D

enum attacks { FIREHELL, BOMBSHELLING, ONEHUNDREDSWINGS}
@onready var as_boss: AnimatedSprite2D = $asBoss
@onready var pb_hp: ProgressBar = $pbHp
@onready var animation_player: AnimationPlayer = $"../AnimationPlayer"

@export var xp = 50
@export var maxHP = 50
@export var atk = 5
var hp = maxHP

var turnsStandBy = 2

var odds:Array = [3, 6, 9]
var nextAttack:attacks = attacks.FIREHELL

var attacking = false

## Grows as the other enemies do (debug.gd), counted from floor 10, whose boss
## is the one Arcade is won by.
func levelScale() -> void:
	var growth: int = roundi(maxf(0.0, enemyLevel(Global.floor) - enemyLevel(10)))
	atk += growth
	maxHP += growth * 2
	hp = maxHP
	xp += roundi(sqrt(xp) * growth)

func enemyLevel(number: int) -> float:
	return number - sqrt(number) * 2 + 1

func _ready() -> void:
	levelScale()
	pb_hp.max_value = maxHP
	pb_hp.value = hp
	Global.connect("nextTurn", playTurn)
	prepareAttack()
	as_boss.play("down")

func prepareAttack():
	if attacking: return
	var nextMove = randi_range(1,9)
	if nextMove <= odds[0]:
		nextAttack = attacks.FIREHELL
	elif nextMove <= odds[1]:
		nextAttack = attacks.BOMBSHELLING
	elif nextMove <= odds[2]:
		nextAttack = attacks.ONEHUNDREDSWINGS

func playTurn():
	turnsStandBy -= 1
	Global.enemyTurn.emit()
	if turnsStandBy > 0: return
	attacking = true
	match nextAttack:
		attacks.FIREHELL:
			get_parent().spawnFirehell()
		attacks.BOMBSHELLING:
			get_parent().bombShelling()
		_:
			get_parent().oneHundredSwings()
	turnsStandBy = 2

func getHit(damage = 1):
	hp -= damage
	pb_hp.value = hp
	Global.damageAnimLog.emit(0, damage, global_position)
	Global.damageLog.emit("Cecilia was hit for " + str(damage) + " damage")
	if hp <= 0:
		queue_free()
		get_parent().floorOver()
		return true
	animation_player.play("getHit")
	return false
