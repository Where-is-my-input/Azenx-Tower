extends Node2D

@export var direction: Vector2 = Vector2.RIGHT
@export var speed: Vector2 = Vector2(16, 16)
@export var damage: int = 1
@export var spellName: String = "Fireball"

@onready var spr_spell: Sprite2D = $hitbox/sprSpell
@onready var asp_spell: AudioStreamPlayer2D = $aspSpell

var manaDamage: int = 0

func _ready() -> void:
	asp_spell.play()
	# The picture points up.
	spr_spell.rotation = direction.angle() + PI / 2

func _physics_process(_delta: float) -> void:
	global_position += direction * speed

func _on_hitbox_body_entered(body: Node2D) -> void:
	if body.is_in_group("Player"):
		body.getHit(damage + randi_range(0, int(sqrt(damage))))
	if !body.is_in_group("Enemy"):
		queue_free()
