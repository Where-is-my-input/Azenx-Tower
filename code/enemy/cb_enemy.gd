extends CharacterBody2D

const SPEED: float = 64.0

@onready var animation_player: AnimationPlayer = $"../AnimationPlayer"
@onready var spr_enemy: Sprite2D = $sprEnemy
@onready var navigation_agent_2d: NavigationAgent2D = $NavigationAgent2D
@onready var pb_hp: ProgressBar = $pbHP

@export var hp: int = 25
@export var atk: int = 1
@export var level: int = 1
@export var enemyType: Global.enemyType = Global.enemyType.CHUPA_CU
@export var xp: int = 10
@export var enemyName: String = "Zombie"
@export var spell: PackedScene

var facing: int = 1
var previousPosition: Vector2 = Vector2.ZERO
## Close enough to hit: it attacks instead of walking.
var attackTurn: bool = false:
	set(value):
		attackTurn = value
		alert.visible = value
var alert: Node2D = Node2D.new()
## Who is close enough to hit, and who is seen and walked to.
var target: Node2D = null
var goTo: Node2D = null

func _ready() -> void:
	pb_hp.max_value = hp
	pb_hp.value = hp
	previousPosition = global_position
	spr_enemy.visible = true
	pb_hp.visible = false
	alert.visible = false
	alert.z_index = 6
	alert.draw.connect(drawAlert)
	add_child(alert)

## A red ! over whoever is about to attack.
func drawAlert() -> void:
	for grow: float in [3.0, 0.0]:
		var color: Color = Color(1, 0.25, 0.22) if grow == 0.0 else Color(0.08, 0.06, 0.1)
		alert.draw_rect(Rect2(-4, -56, 8, 16).grow(grow), color)
		alert.draw_rect(Rect2(-4, -36, 8, 7).grow(grow), color)

func levelScale() -> void:
	atk += level
	hp += level * 2
	xp += int(sqrt(xp) * level)

func playTurn() -> void:
	if attackTurn:
		attack()
		return
	var moveTo: Vector2 = Vector2(randi_range(-1, 1), randi_range(-1, 1))
	if goTo != null:
		navigation_agent_2d.target_position = goTo.global_position
		moveTo = towards(navigation_agent_2d.get_next_path_position())
	move(moveTo)

## One step at most on each axis.
func towards(there: Vector2) -> Vector2:
	return (there - global_position).sign()

func attack() -> void:
	if target == null: return
	var side: Vector2 = towards(target.global_position)
	if enemyType == Global.enemyType.GOBLIN:
		if side.x != 0:
			side.y = 0
			if int(side.x) != facing: flip(int(side.x))
		var newSpell: Node2D = spell.instantiate()
		newSpell.direction = side
		newSpell.damage = atk
		add_child(newSpell)
		return
	target.getHit(atk + randi_range(0, int(sqrt(atk))))
	match side:
		Vector2.RIGHT:
			animation_player.play("attack")
		Vector2.LEFT:
			animation_player.play("attackLeft")
		Vector2.DOWN:
			animation_player.play("attackDown")
		Vector2.UP:
			animation_player.play("attackUp")

func flip(v: int = -1) -> void:
	spr_enemy.scale.x *= -1
	facing = v

func move(direction: Vector2) -> void:
	if direction:
		previousPosition = global_position
		if direction.x != 0:
			if int(direction.x) != facing:
				flip(int(direction.x))
			position.x += SPEED * direction.x
		else:
			position.y += SPEED * direction.y
	else:
		velocity = Vector2.ZERO
	if move_and_slide():
		global_position = previousPosition
		if direction.x != 0:
			move(Vector2(0, direction.y))
			global_position = snapped(global_position, Vector2(32, 32))

## True when it was the last hit.
func getHit(damage: int = 1) -> bool:
	if hp <= 0: return false
	hp -= damage
	pb_hp.value = hp
	pb_hp.visible = true
	animation_player.play("getHit")
	Danger.flash(spr_enemy)
	Global.damageAnimLog.emit(Global.logType.DAMAGE, str(damage), global_position)
	Global.damageLog.emit(tr("%s was hit for %d damage") % [tr(enemyName), damage])
	if hp <= 0:
		queue_free()
		return true
	return false

func _on_detection_body_entered(body: Node2D) -> void:
	if body.is_in_group("Player"):
		attackTurn = true
		target = body

func _on_detection_body_exited(body: Node2D) -> void:
	if body.is_in_group("Player"):
		attackTurn = false
		target = null

func _on_detect_player_body_entered(body: Node2D) -> void:
	if body.is_in_group("Player"):
		goTo = body

func _on_detect_player_body_exited(body: Node2D) -> void:
	if body.is_in_group("Player"):
		goTo = null

func _on_navigation_agent_2d_target_reached() -> void:
	goTo = null
