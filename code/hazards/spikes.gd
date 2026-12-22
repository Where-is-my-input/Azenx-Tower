extends Node2D

var damage: int = 5

func _ready() -> void:
	damage += randi_range(-4, int(sqrt(Global.floor)))

func _on_a_spikes_body_entered(body: Node2D) -> void:
	if body.is_in_group("Player"):
		body.getHit(damage + randi_range(0, int(sqrt(damage))))
