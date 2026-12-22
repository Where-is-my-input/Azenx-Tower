extends CollisionShape2D

@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var spr_swipe: Sprite2D = $sprSwipe

## Whether the tile it reaches is shown on the floor.
var marked: bool = true

func _ready() -> void:
	spr_swipe.visible = false

func swipe() -> void:
	animation_player.play("swipe")

func _draw() -> void:
	if !marked: return
	draw_rect(Rect2(-26, -26, 52, 52), Color(1, 1, 1, 0.07))
	draw_rect(Rect2(-26, -26, 52, 52), Color(1, 1, 1, 0.16), false, 2.0)
