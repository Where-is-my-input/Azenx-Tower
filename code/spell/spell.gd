extends Node2D

@export var direction: Vector2 = Vector2.RIGHT
@export var speed: Vector2 = Vector2(16, 16)
@export var damage: int = 5
@export var spellName: String = "Fireball"

@onready var spr_spell: Sprite2D = $sprSpell
@onready var asp_spell: AudioStreamPlayer2D = $aspSpell

var manaDamage: int = 0
var finished: bool = false

func _ready() -> void:
	asp_spell.play()
	# The picture points up.
	spr_spell.rotation = direction.angle() + PI / 2

func _physics_process(_delta: float) -> void:
	global_position += direction * speed

func _on_hitbox_body_entered(body: Node2D) -> void:
	if body.is_in_group("Enemy"):
		if body.getHit(randi_range(0, int(sqrt(damage))) + damage + manaDamage / 10):
			get_parent().getXP(body.xp + randi_range(0, int(sqrt(body.xp))))
	if !body.is_in_group("Player") && !finished:
		finished = true   # it may touch two at once, and that is still one turn
		get_parent().spellFinished.call_deferred()
		queue_free()
