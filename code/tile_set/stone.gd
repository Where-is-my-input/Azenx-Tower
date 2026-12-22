extends Node2D
## What a floor looks like: paving, brick walls with a lit rim, and torches.
## It only draws. What is wall and what is floor is up to the tile maps.

## The sheet's tiles are 32 px, a cell of the game is 64. tools/sprites.gd makes it.
const SHEET: Texture2D = preload("res://assets/tilesets/stone.png")
const PIXEL: float = 2.0
const TILE: float = 32.0
## How thick the lit cap of a wall is.
const CAP: float = 8.0
const CELL: float = 64.0

## Places in the sheet, in tiles.
const PLAIN: Array[Vector2] = [Vector2(0, 0), Vector2(0, 0), Vector2(1, 0)]
const WORN: Vector2 = Vector2(2, 0)
const DRAIN: Vector2 = Vector2(3, 0)
const TORCH: Vector2 = Vector2(3, 1)
const JOINT: Color = Color(0.1, 0.09, 0.14, 0.35)
const SHADE: Color = Color(0.06, 0.05, 0.1, 0.4)
const FIRELIGHT: Color = Color(1.0, 0.55, 0.2, 0.34)
## The inside of the walls: the clear colour set in global.gd.
const SOLID: Color = Color8(24, 22, 30)
## How many cells a torch lights.
const REACH: int = 3

var open: Dictionary[Vector2i, bool] = {}
## Walls whose front is seen: there is floor below them.
var faces: Array[Vector2i] = []
var torches: Array[Vector2i] = []
var glows: Array[Sprite2D] = []
var time: float = 0.0
## Drawn over the torchlight, so that it stays out of the walls.
var solid: Node2D = Node2D.new()


func _init() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	z_index = -2   # under the danger marks
	add_to_group("stone")
	add_child(solid)
	solid.draw.connect(drawSolid)


## Draws the floor made of these cells, and walls around it.
func lay(cells: Array[Vector2i]) -> void:
	open.clear()
	faces.clear()
	torches.clear()
	for glow: Sprite2D in glows: glow.queue_free()
	glows.clear()
	for cell: Vector2i in cells: open[cell] = true
	for cell: Vector2i in cells:
		var above: Vector2i = cell + Vector2i.UP
		if open.has(above): continue
		faces.append(above)
		if chance(above, 7) == 0 && !torches.has(above + Vector2i.LEFT) && !torches.has(above + Vector2i.RIGHT):
			torches.append(above)
			addGlow(above)
	move_child(solid, -1)
	queue_redraw()
	solid.queue_redraw()


## The same number for the same cell each time, without touching the seed's dice.
func chance(cell: Vector2i, sides: int) -> int:
	return absi(hash(cell)) % sides


func addGlow(cell: Vector2i) -> void:
	var gradient: Gradient = Gradient.new()
	gradient.set_color(0, FIRELIGHT)
	gradient.set_color(1, Color(FIRELIGHT, 0.0))
	var light: GradientTexture2D = GradientTexture2D.new()
	light.gradient = gradient
	light.fill = GradientTexture2D.FILL_RADIAL
	light.fill_from = Vector2(0.5, 0.5)
	light.fill_to = Vector2(1.0, 0.5)
	light.width = 128
	light.height = 128
	var glow: Sprite2D = Sprite2D.new()
	glow.texture = light
	glow.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	glow.material = CanvasItemMaterial.new()
	(glow.material as CanvasItemMaterial).blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	glow.position = Vector2(cell) * CELL + Vector2(32, 28)
	glow.scale = Vector2(3, 3)
	add_child(glow)
	glows.append(glow)


func _process(delta: float) -> void:
	time += delta
	for i: int in glows.size():
		glows[i].modulate.a = 0.85 + 0.1 * sin(time * 7.0 + i * 2.1) + 0.05 * sin(time * 17.0 + i)


func _draw() -> void:
	for cell: Vector2i in open: drawFloor(cell)
	for cell: Vector2i in faces: drawFace(cell)
	for cell: Vector2i in torches:
		piece(cell, Rect2(TORCH * TILE, Vector2(TILE, TILE)), Vector2(0, 2))


## Part of the sheet, `at` sheet pixels into the cell.
func piece(cell: Vector2i, region: Rect2, at: Vector2 = Vector2.ZERO, tint: Color = Color.WHITE, on: CanvasItem = self) -> void:
	on.draw_texture_rect_region(SHEET, Rect2(Vector2(cell) * CELL + at * PIXEL, region.size * PIXEL), region, tint)


func drawFloor(cell: Vector2i) -> void:
	var from: Vector2 = Vector2(cell) * CELL
	var at: Vector2 = PLAIN[chance(cell, PLAIN.size())]
	if chance(cell + Vector2i(5, 3), 11) == 0: at = WORN
	if chance(cell + Vector2i(13, 17), 120) == 0: at = DRAIN
	var light: float = 1.0 + 0.035 * (chance(cell + Vector2i(31, 7), 5) - 2)
	piece(cell, Rect2(at * TILE, Vector2(TILE, TILE)), Vector2.ZERO, Color(light, light, light))
	# The joints between the slabs show the steps.
	draw_rect(Rect2(from, Vector2(CELL, PIXEL * 2)), JOINT)
	draw_rect(Rect2(from, Vector2(PIXEL * 2, CELL)), JOINT)
	if !open.has(cell + Vector2i.UP):
		draw_rect(Rect2(from, Vector2(CELL, PIXEL * 4)), SHADE)
		draw_rect(Rect2(from, Vector2(CELL, PIXEL * 8)), SHADE)


## The front of a wall: its lit edge, the bricks and their foot.
func drawFace(cell: Vector2i) -> void:
	piece(cell, Rect2(Vector2(posmod(cell.x, 5) % 3, 1) * TILE, Vector2(TILE, TILE)))


func drawSolid() -> void:
	var dark: Dictionary[Vector2i, bool] = {}
	for torch: Vector2i in torches:
		for x: int in range(-REACH, REACH + 1):
			for y: int in range(-REACH, REACH + 1):
				var cell: Vector2i = torch + Vector2i(x, y)
				if !open.has(cell) && !faces.has(cell): dark[cell] = true
	for cell: Vector2i in dark: solid.draw_rect(Rect2(Vector2(cell) * CELL, Vector2(CELL, CELL)), SOLID)
	for cell: Vector2i in open: drawRims(cell)


## The lit edges of the walls beside and below a cell of floor.
func drawRims(cell: Vector2i) -> void:
	var across: float = TILE * (posmod(cell.x, 5) % 3)
	var along: float = TILE * (posmod(cell.y, 5) % 3)
	var right: Vector2i = cell + Vector2i.RIGHT
	var left: Vector2i = cell + Vector2i.LEFT
	var below: Vector2i = cell + Vector2i.DOWN
	if !open.has(right) && !faces.has(right): piece(right, Rect2(along, TILE * 2, CAP, TILE), Vector2.ZERO, Color.WHITE, solid)
	if !open.has(left) && !faces.has(left): piece(left, Rect2(along, TILE * 3, CAP, TILE), Vector2(TILE - CAP, 0), Color.WHITE, solid)
	if !open.has(below) && !faces.has(below): piece(below, Rect2(across, TILE, TILE, CAP), Vector2.ZERO, Color.WHITE, solid)
