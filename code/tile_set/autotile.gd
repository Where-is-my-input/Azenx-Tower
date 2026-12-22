extends Node2D
## Generates a floor from the seed and the floor number: the same two always
## give the same floor, with a walkable path from the start to the exit.

@onready var tile_map_layer: TileMapLayer = $TileMapLayer
@onready var tile_set: Node2D = $tileSet
@onready var tile_map_layer_2: TileMapLayer = $TileMapLayer2
@onready var tile_map_layer_3: TileMapLayer = $TileMapLayer3

@export var size: Vector2 = Vector2(50, 50)
@export var noiseOctaves: int = 1
@export var noiseLacunarity: float = 0.4
@export var noiseThreshold: float = 0.3

const WALL: Vector2i = Vector2i(0, 0)
const FLOOR: Vector2i = Vector2i(14, 1)
const SIDES: Array[Vector2i] = [Vector2i.RIGHT, Vector2i.LEFT, Vector2i.DOWN, Vector2i.UP]

var simplexNoise: FastNoiseLite = FastNoiseLite.new()
## The noise of every walkable cell, in the order they are laid.
var cells: Dictionary[Vector2i, float] = {}
var start: Vector2i
var exit: Vector2i

func clear() -> void:
	tile_map_layer.clear()
	tile_map_layer_2.clear()
	tile_map_layer_3.clear()

func generate() -> void:
	clear()
	var floorSeed: int = (str(Global.floor) + Global.seed).hash()
	# Everything drawn while the floor is laid follows the seed, what spawns on
	# it included. The dice of the fights do not.
	seed(floorSeed)
	size = Vector2(randi_range(5, 50), randi_range(5, 50))
	readNoise(floorSeed)
	var room: Dictionary[Vector2i, bool] = largestRoom()
	openCorner(room)
	start = pick(room, -0.8, -0.6, Vector2i(-1, -1))
	exit = pick(room, -0.1, 0.0, start)
	layTiles()
	Global.spawnPlayer.emit(start)
	Global.spawnExit.emit(exit)
	spawnRest()
	randomize()
	tile_set.setBorder(Vector2i(size))
	var paved: Array[Vector2i] = []
	paved.assign(cells.keys())
	tile_set.layStone(paved)
	for layer: TileMapLayer in [tile_map_layer, tile_map_layer_2, tile_map_layer_3]: layer.self_modulate.a = 0.0
	Global.floorGenerated.emit()

func readNoise(floorSeed: int) -> void:
	simplexNoise.seed = floorSeed
	simplexNoise.fractal_octaves = noiseOctaves
	simplexNoise.fractal_lacunarity = noiseLacunarity
	simplexNoise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	simplexNoise.frequency = 0.25
	cells.clear()
	for cx: int in int(size.x):
		for cy: int in int(size.y):
			var noise: float = simplexNoise.get_noise_2d(cx, cy)
			if noise < noiseThreshold:
				cells[Vector2i(cx, cy)] = noise

## Every cell that can be walked to from `from`.
func roomOf(from: Vector2i) -> Dictionary[Vector2i, bool]:
	var room: Dictionary[Vector2i, bool] = {from: true}
	var next: Array[Vector2i] = [from]
	while !next.is_empty():
		var cell: Vector2i = next.pop_back()
		for side: Vector2i in SIDES:
			var near: Vector2i = cell + side
			if cells.has(near) && !room.has(near):
				room[near] = true
				next.append(near)
	return room

func largestRoom() -> Dictionary[Vector2i, bool]:
	var largest: Dictionary[Vector2i, bool] = {}
	var seen: Dictionary[Vector2i, bool] = {}
	for cell: Vector2i in cells:
		if seen.has(cell): continue
		var room: Dictionary[Vector2i, bool] = roomOf(cell)
		seen.merge(room)
		if room.size() > largest.size():
			largest = room
	return largest

## The player is put back in the top left corner when they get stuck, so the
## corner is always open, and the walls between it and the room are dug out.
func openCorner(room: Dictionary[Vector2i, bool]) -> void:
	var corner: Vector2i = Vector2i.ZERO
	var goal: Vector2i = corner
	var nearest: int = 1000
	for cell: Vector2i in room:
		if cell.x + cell.y < nearest:
			nearest = cell.x + cell.y
			goal = cell
	var cell: Vector2i = corner
	while !room.has(cell):
		if !cells.has(cell): cells[cell] = noiseThreshold
		room[cell] = true
		if cell.x < goal.x: cell.x += 1
		elif cell.y < goal.y: cell.y += 1

## A cell of the room whose noise is in the range: mostly one of the first, as
## the floors always were, and never the corner. Any cell of the room when none is in the range.
func pick(room: Dictionary[Vector2i, bool], low: float, high: float, taken: Vector2i) -> Vector2i:
	var last: Vector2i = taken
	for cell: Vector2i in cells:
		if !room.has(cell) || cell == taken || cell == Vector2i.ZERO || cells[cell] <= low || cells[cell] >= high: continue
		last = cell
		if randf() < 0.1: break
	if last != taken: return last
	var free: Array = room.keys()
	free.erase(taken)
	if free.size() > 1: free.erase(Vector2i.ZERO)
	return free[randi_range(0, free.size() - 1)]

func layTiles() -> void:
	for cx: int in int(size.x):
		for cy: int in int(size.y):
			var cell: Vector2i = Vector2i(cx, cy)
			if cells.has(cell):
				tile_map_layer_3.set_cell(cell, 0, FLOOR)
			else:
				tile_map_layer.set_cell(cell, 0, WALL)

func spawnRest() -> void:
	for cell: Vector2i in cells:
		if cell == start || cell == exit || cell == Vector2i.ZERO: continue
		var noise: float = cells[cell]
		if noise > -0.5 && noise < -0.4:
			Global.spawnEnemy.emit(Vector2(cell))
		elif noise > 0.1 && noise < 0.2:
			Global.spawnSpike.emit(Vector2(cell))
		elif noise > 0.299 && noise < noiseThreshold:
			Global.spawnItem.emit(Vector2(cell))
