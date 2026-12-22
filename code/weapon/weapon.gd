extends Node2D

@export var weaponName: String = "Axe"
@export var atk: int = 5
@export var weaponType: Global.weaponType = Global.weaponType.AXE

@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var cs_attack: CollisionShape2D = $hitbox/csAttack
@onready var hitbox: Area2D = $hitbox
@onready var asp_weapon: AudioStreamPlayer2D = $aspWeapon

var level: int = 1

func _ready() -> void:
	level = maxi(1, int(Global.floor - sqrt(Global.floor)))
	atk += int(level / sqrt(atk))
	if level > 25:
		weaponName = tr("Legendary %s") % tr(weaponName)

func attack() -> void:
	asp_weapon.play()
	animation_player.play("atk")

func _on_animation_player_animation_finished(_anim_name: StringName) -> void:
	Global.nextTurn.emit()

## Ends a swing the last floor cut short.
func rest() -> void:
	animation_player.stop(true)
	for shape: Node in hitbox.get_children():
		shape.disabled = true

## Called by the swing's animation.
func disableHitbox(v: bool = true) -> void:
	for shape: Node in hitbox.get_children():
		shape.set_deferred("disabled", v)
		shape.swipe()

func _on_hitbox_body_entered(body: Node2D) -> void:
	if body.is_in_group("Enemy"):
		get_parent().passiveManaRegen()
		if body.getHit(randi_range(0, int(sqrt(atk))) + atk + get_parent().atk):
			get_parent().getXP(body.xp + randi_range(0, int(sqrt(body.xp))))
		cs_attack.set_deferred("disabled", true)

func flip(towards: Vector2) -> void:
	match towards:
		Vector2.RIGHT:
			hitbox.rotation_degrees = 0
		Vector2.LEFT:
			hitbox.rotation_degrees = 180
		Vector2.UP:
			hitbox.rotation_degrees = -90
		Vector2.DOWN:
			hitbox.rotation_degrees = 90
