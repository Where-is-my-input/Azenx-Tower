extends CharacterBody2D

enum attacks { FIREHELL, BOMBSHELLING, ONEHUNDREDSWINGS }

@onready var as_boss: AnimatedSprite2D = $asBoss
@onready var pb_hp: ProgressBar = $pbHp
@onready var animation_player: AnimationPlayer = $"../AnimationPlayer"

@export var xp: int = 50
@export var maxHP: int = 50
@export var atk: int = 5

var hp: int = maxHP
var turnsStandBy: int = 2
var nextAttack: attacks = attacks.FIREHELL
var attacking: bool = false

func _ready() -> void:
	levelScale()
	pb_hp.max_value = maxHP
	pb_hp.value = hp
	Global.nextTurn.connect(playTurn)
	prepareAttack()
	as_boss.play("down")

## Grows as the other enemies do (floor.gd), counted from floor 10, whose boss
## is the one Arcade is won by.
func levelScale() -> void:
	var growth: int = roundi(maxf(0.0, Global.enemyLevel(Global.floor) - Global.enemyLevel(10)))
	atk += growth
	maxHP += growth * 2
	hp = maxHP
	xp += roundi(sqrt(xp) * growth)

func prepareAttack() -> void:
	if attacking: return
	nextAttack = randi_range(0, 2) as attacks
	warn()

## The rain gives no other sign: the bombs tick, and the swings wait a turn.
func warn() -> void:
	if !attacking && turnsStandBy == 1 && nextAttack == attacks.FIREHELL: get_parent().warnOfFire()

func playTurn() -> void:
	turnsStandBy -= 1
	warn()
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

## True when it was the last hit.
func getHit(damage: int = 1) -> bool:
	if hp <= 0: return false
	hp -= damage
	pb_hp.value = hp
	Global.damageAnimLog.emit(Global.logType.DAMAGE, str(damage), global_position)
	Global.damageLog.emit(tr("%s was hit for %d damage") % ["Cecilia", damage])
	if hp <= 0:
		queue_free()
		get_parent().floorOver()
		return true
	animation_player.play("getHit")
	Danger.flash(as_boss)
	return false
