extends Node2D

const WALL: Vector2i = Vector2i(0, 0)

@onready var tile_map_layer: TileMapLayer = $TileMapLayer
@onready var stone: Node2D = $stone

## Two rows of wall around a map of `size` cells.
func setBorder(size: Vector2i) -> void:
	tile_map_layer.clear()
	for x: int in range(-2, size.x + 2):
		for y: int in range(-2, size.y + 2):
			if x < 0 || y < 0 || x >= size.x || y >= size.y:
				tile_map_layer.set_cell(Vector2i(x, y), 0, WALL)
	signalSize()

## A side longer than the window limits the camera; `force` limits it anyway.
func signalSize(force: bool = false) -> void:
	var window: Vector2i = get_viewport().size
	var used: Rect2i = tile_map_layer.get_used_rect()
	var cell: Vector2i = tile_map_layer.tile_set.tile_size
	var from: Vector2i = used.position * cell
	var to: Vector2i = used.end * cell
	Global.mapArea = Rect2(from, to - from)
	Global.limitCamera.emit(from.x, to.x if window.x < to.x || force else 0, from.y, to.y if window.y < to.y || force else 0)

## The cells of this map that can be stood on.
func openCells() -> Array[Vector2i]:
	var open: Array[Vector2i] = []
	for cell: Vector2i in tile_map_layer.get_used_cells():
		if tile_map_layer.get_cell_tile_data(cell).get_collision_polygons_count(0) == 0:
			open.append(cell)
	return open

## Draws the floor in stone. The tile map stays for its walls and is not seen.
func layStone(open: Array[Vector2i]) -> void:
	tile_map_layer.self_modulate.a = 0.0
	stone.lay(open)
