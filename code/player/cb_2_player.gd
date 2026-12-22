extends CharacterBody2D

signal dead
signal collectItem

const SPEED: float = 64.0
const CORNER: Vector2 = Vector2(32, 32)

@onready var animation_player: AnimationPlayer = $"../AnimationPlayer"
@onready var camera_2d: Camera2D = $Camera2D
@onready var aim: Node2D = $aim
@onready var asp_attack: AudioStreamPlayer2D = $aspAttack
@onready var asp_spell: AudioStreamPlayer2D = $aspSpell
@onready var asp_level_up: AudioStreamPlayer2D = $aspLevelUp
@onready var tmr_movement_cooldown: Timer = $"../tmrMovement"
@onready var as_player: AnimatedSprite2D = $asPlayer

@export var spell: PackedScene
@export var weapon: Node2D
@export var hp: int = 25
@export var maxHP: int = 25
@export var level: int = 1
@export var atk: int = 2
@export var mana: int = 50
@export var maxMana: int = 50

var xp: int = 0
var xpNeeded: int = 0
var teleportCooldown: int = 0
var teleportRange: int = 2
## True from the player's action until the enemies have acted.
var blockMovement: bool = false
var pos: Vector2 = Vector2.ZERO
var previousPosition: Vector2 = Vector2.ZERO
var direction: Vector2 = Vector2.ZERO
var dirLooking: Vector2 = Vector2.UP

func _ready() -> void:
	calculateXpNeeded()
	weapon.global_position.x += 64
	pos = global_position
	previousPosition = global_position
	Global.updateHUD.emit(self)
	Global.nextTurn.connect(nextTurn)
	Global.limitCamera.connect(limitCamera)
	Global.enemyTurn.connect(startTurn)
	Global.updateHUDLevel.emit(self)
	Global.updateHUDxp.emit(self)
	if testOutsideBoundaries():
		global_position = CORNER

func limitCamera(limitLeft: int, limitRight: int, limitTop: int, limitBottom: int) -> void:
	camera_2d.limit_left = limitLeft if limitRight != 0 else -10000000
	camera_2d.limit_right = limitRight if limitRight != 0 else 10000000
	camera_2d.limit_top = limitTop if limitBottom != 0 else -10000000
	camera_2d.limit_bottom = limitBottom if limitBottom != 0 else 10000000

func startTurn() -> void:
	blockMovement = false

func nextTurn() -> void:
	teleportCooldown -= 1

func passiveManaRegen() -> void:
	regenMana(int(level + sqrt(level)))

func _physics_process(_delta: float) -> void:
	direction = steer(Input.get_axis("left", "right"), Input.get_axis("up", "down"))
	if direction && tmr_movement_cooldown.is_stopped() && !blockMovement:
		pos = global_position
		previousPosition = global_position
		# The first press only turns.
		if direction == dirLooking:
			if direction.x != 0:
				position.x += SPEED * direction.x
			else:
				position.y += SPEED * direction.y
		tmr_movement_cooldown.start(0.25)
		dirLooking = direction
	else:
		velocity = Vector2.ZERO
		if direction:
			dirLooking = direction
	if move_and_slide() || testOutsideBoundaries():
		if testOutsideBoundaries():
			global_position = CORNER
			return
		if !Global.godMode && global_position != previousPosition:
			global_position = previousPosition
			blockMovement = false
			flip()
			if move_and_slide():
				global_position = CORNER
	else:
		playAnimation(dirLooking)
		flip()
	if pos.round() != global_position.round():
		blockMovement = true
		Global.nextTurn.emit()
		pos = global_position

## Whole steps only: keys and the d-pad may hold two directions, a stick goes
## where it leans most.
static func steer(x: float, y: float) -> Vector2:
	if absf(x) == 1.0 && absf(y) == 1.0: return Vector2(x, y)
	if x == 0.0 && y == 0.0: return Vector2.ZERO
	return Vector2(signf(x), 0) if absf(x) >= absf(y) else Vector2(0, signf(y))

func flip() -> void:
	aim.global_position = global_position + SPEED * teleportRange * dirLooking
	weapon.global_position = global_position + SPEED * dirLooking
	weapon.flip(dirLooking)

func playAnimation(towards: Vector2) -> void:
	match towards:
		Vector2.DOWN:
			as_player.play("down")
		Vector2.UP:
			as_player.play("up")
		Vector2.RIGHT:
			as_player.play("right")
		Vector2.LEFT:
			as_player.play("left")

func testOutsideBoundaries() -> bool:
	return Global.mapArea.has_area() && !Global.mapArea.has_point(position)

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("attack") && tmr_movement_cooldown.is_stopped() && !blockMovement:
		blockMovement = true
		weapon.attack()
		asp_attack.play()
		tmr_movement_cooldown.start(0.15)
	elif event.is_action_pressed("teleport") && !blockMovement:
		teleport()
	elif event.is_action_pressed("spell") && !blockMovement && spell != null:
		cast()
	elif event.is_action_pressed("collect") && !blockMovement:
		# Not in the middle of a swing: the turn ends with the weapon in hand.
		collectItem.emit()
	if event.is_action_pressed("tpRangeUp"):
		teleportRange = maxi(2, teleportRange - 1)
	elif event.is_action_pressed("tpRangeDown"):
		if teleportRange < 8 && mana >= teleportMana(teleportRange + 1):
			teleportRange += 1

func teleportMana(tiles: int) -> int:
	return int(maxMana * 0.05 * (tiles - 1))

func teleport() -> void:
	if testOutsideBoundaries():
		global_position = CORNER
	var manaRequired: int = teleportMana(teleportRange)
	# The shortest one takes what is left, so nobody is walled in for good.
	if teleportRange == 2: manaRequired = mini(manaRequired, mana)
	if mana < manaRequired:
		notEnoughMana(manaRequired)
	elif teleportCooldown > 0:
		Global.manaLog.emit(tr("Teleport is in cooldown"))
		Global.manaLog.emit(tr("%d turns left") % teleportCooldown)
	else:
		previousPosition = global_position
		position += dirLooking * (SPEED * teleportRange)
		if move_and_slide() || testOutsideBoundaries():
			Global.manaLog.emit(tr("Path obstructed"))
			global_position = previousPosition
			blockMovement = false
		else:
			Global.teleported.emit()
			blockMovement = true
			teleportCooldown = 5
			useMana(manaRequired)
			teleportRange = 2
			Global.updateHUD.emit(self)
			tmr_movement_cooldown.start(0.25)

func cast() -> void:
	var manaRequired: int = int(maxMana * 0.25)
	if mana < manaRequired:
		notEnoughMana(manaRequired)
		return
	asp_spell.play()
	blockMovement = true
	var usedSpell: Node2D = spell.instantiate()
	usedSpell.direction = dirLooking
	usedSpell.manaDamage = mana
	useMana(manaRequired)
	add_child(usedSpell)
	Global.updateHUD.emit(self)

func notEnoughMana(required: int) -> void:
	Global.manaLog.emit(tr("Not enough mana"))
	Global.manaLog.emit(tr("%d required") % required)

func spellFinished() -> void:
	Global.nextTurn.emit()

func getHit(damage: int = 1) -> void:
	if hp <= 0: return
	if !Global.godMode: hp -= damage
	Global.damageLog.emit(tr("You were hit for %d damage") % damage)
	Global.damageAnimLog.emit(Global.logType.DAMAGE, str(damage), global_position)
	Global.updateHUD.emit(self)
	animation_player.play("getHit")
	Danger.flash(as_player)
	if hp <= 0:
		hp = 0
		Global.timing = false
		die.call_deferred()   # hits come from collisions, where nothing may leave the tree

func die() -> void:
	if get_parent().get_parent() == null: return
	get_parent().dead()
	dead.emit()

func leaveFloor() -> void:
	get_parent().process_mode = Node.PROCESS_MODE_DISABLED
	get_parent().get_parent().remove_child(get_parent())
	Global.player = get_parent()

func heal(v: int = 1) -> void:
	if hp < maxHP:
		Global.damageLog.emit(tr("Healed for %d HP") % v)
		Global.damageAnimLog.emit(Global.logType.HEAL, str(v), global_position)
	hp = mini(hp + v, maxHP)
	Global.updateHUD.emit(self)

func getXP(v: int = 1) -> void:
	xp += v
	Global.damageLog.emit(tr("Gained %d XP") % v)
	Global.updateHUDxp.emit(self)
	Global.damageAnimLog.emit(Global.logType.XP, tr("%d xp") % v, global_position)
	levelUp()

func calculateXpNeeded() -> void:
	xpNeeded = int(level + ((25 + level) * level) + sqrt(level))

func levelUp() -> void:
	while xp >= xpNeeded:
		asp_level_up.play()
		level += 1
		Global.damageLog.emit(tr("Leveled up to level %d") % level)
		Global.damageAnimLog.emit(Global.logType.LEVEL_UP, tr("Level up!"), global_position)
		xp -= xpNeeded
		calculateXpNeeded()
		scaleStats()
		Global.updateHUDLevel.emit(self)
		Global.updateHUD.emit(self)

func useMana(v: int = 1) -> void:
	mana -= v
	Global.damageAnimLog.emit(Global.logType.MANA, str(-v), global_position)
	Global.damageLog.emit(tr("%d mana used") % v)

func regenMana(v: int = 1) -> void:
	if mana < maxMana:
		Global.damageLog.emit(tr("%d mana regenerated") % v)
		Global.damageAnimLog.emit(Global.logType.MANA, str(v), global_position)
	mana = mini(mana + v, maxMana)
	Global.updateHUD.emit(self)

func scaleStats() -> void:
	maxHP += level + 2
	maxMana = int(maxMana + level + sqrt(level))
	heal(maxHP / 2)
	atk += 1

func equipWeapon(w: Node2D) -> void:
	if weapon.weaponType != Global.weaponType.HANDS:
		Global.dropItem.emit(global_position, weapon.weaponType)
	weapon.queue_free()
	weapon = w
	add_child(weapon)
	Global.updateHUDResources.emit(self)

func equipSpell(s: PackedScene) -> void:
	if spell != null:
		var isBomb: bool = spell.resource_path == "res://code/spell/bomb.tscn"
		Global.dropItem.emit(global_position, Global.weaponType.BOMB if isBomb else Global.weaponType.FIREBALL)
	spell = s
	Global.updateHUDResources.emit(self)

func _on_turn_area_body_entered(body: Node2D) -> void:
	if body.is_in_group("Enemy"):
		body.add_to_group("PlayTurn")

func _on_turn_area_body_exited(body: Node2D) -> void:
	if body.is_in_group("Enemy"):
		body.remove_from_group("PlayTurn")
