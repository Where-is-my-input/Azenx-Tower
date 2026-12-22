class_name Danger
extends Node2D
## Red tiles on the floor: standing there next turn hurts.

const CELL: float = 64.0
const FILL: Color = Color(0.9, 0.12, 0.15, 0.26)
const EDGE: Color = Color(1.0, 0.3, 0.28, 0.75)

var cells: Dictionary[Vector2i, bool] = {}


func _init() -> void:
	top_level = true
	z_index = -1   # over the stone, under everyone
	add_to_group("danger")
	tree_exiting.connect(refresh)


## A tile in two dangers is drawn once, so the others follow each change.
func refresh() -> void:
	if is_inside_tree(): get_tree().call_group("danger", "queue_redraw")


func shownBefore(cell: Vector2i, others: Array[Node]) -> bool:
	for other: Node in others:
		if other == self: return false
		if (other as Danger).cells.has(cell): return true
	return false


static func cellOf(place: Vector2) -> Vector2i:
	return Vector2i((place / CELL).floor())


func mark(cell: Vector2i) -> void:
	cells[cell] = true
	refresh()


## Marks from a cell on, as far as a wall lets something fly.
func markLine(from: Vector2i, step: Vector2i, stone: Node2D) -> void:
	if stone == null: return
	var cell: Vector2i = from
	while stone.open.has(cell):
		mark(cell)
		cell += step


func clear() -> void:
	if cells.is_empty(): return
	cells.clear()
	refresh()


func _draw() -> void:
	var others: Array[Node] = get_tree().get_nodes_in_group("danger")
	for cell: Vector2i in cells:
		if shownBefore(cell, others): continue
		var tile: Rect2 = Rect2(Vector2(cell) * CELL, Vector2(CELL, CELL)).grow(-4)
		draw_rect(tile, FILL)
		draw_rect(tile.grow(-2), EDGE, false, 4.0)


## A blink of light on whoever was hit.
static func flash(sprite: CanvasItem) -> void:
	sprite.modulate = Color(4, 4, 4)
	sprite.create_tween().tween_property(sprite, "modulate", Color.WHITE, 0.25)
