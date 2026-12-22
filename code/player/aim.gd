extends Node2D
## Where a teleport lands: corners around the tile, blue when it can be done,
## red when something stands there, grey while it recharges.

const FREE: Color = Color(0.35, 0.85, 1.0, 0.95)
const BLOCKED: Color = Color(1.0, 0.3, 0.28, 0.95)
const RECHARGING: Color = Color(0.65, 0.65, 0.72, 0.55)
const HALF: float = 26.0
const ARM: float = 14.0

var color: Color = FREE


func _physics_process(_delta: float) -> void:
	var now: Color = state()
	if now == color: return
	color = now
	queue_redraw()


func state() -> Color:
	var body: CharacterBody2D = get_parent()
	if body.teleportCooldown > 0: return RECHARGING
	var query: PhysicsPointQueryParameters2D = PhysicsPointQueryParameters2D.new()
	query.position = global_position
	query.collision_mask = body.collision_mask
	query.exclude = [body.get_rid()]
	var outside: bool = Global.mapArea.has_area() && !Global.mapArea.has_point(global_position)
	return BLOCKED if outside || !get_world_2d().direct_space_state.intersect_point(query, 1).is_empty() else FREE


func _draw() -> void:
	for corner: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
		var at: Vector2 = corner * HALF
		draw_line(at + Vector2(corner.x * 2, 0), at - Vector2(corner.x * ARM, 0), color, 4.0)
		draw_line(at + Vector2(0, corner.y * 2), at - Vector2(0, corner.y * ARM), color, 4.0)
	draw_rect(Rect2(-4, -4, 8, 8), color)
