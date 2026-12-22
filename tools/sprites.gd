extends SceneTree
## Cuts the drawn sheets of art/ into the game's pictures, on a true pixel grid.
## Run it after changing a sheet:
##   godot --headless --path . --script res://tools/sprites.gd --log-file build/sprites.log
##
## A drawing's square pixels are not quite even. PIXEL says how large they are in
## each sheet, measured by eye; the tool takes one colour from the middle of each,
## merges shades that are almost the same, and enlarges the result by whole pixels.

const FROM: String = "res://art/"
const TO: String = "res://assets/sprites/"
## A pixel of the drawing is this many in the picture, shown at half size or so.
const ENLARGE: int = 3
const SAME_SHADE: float = 0.075
const PIXEL: Dictionary[String, float] = {"mobs": 11.7, "items": 13.5, "effects": 9.0, "climber": 5.3, "boss": 5.2,
		"menu_room": 8.0, "forge": 5.7, "logo": 6.0, "portrait": 7.8}

## Sheet, columns, rows, and the picture of each cell ("" skips one).
const SINGLES: Array[Array] = [
	["mobs", 3, 1, ["mobs/zombie", "mobs/wolf", "mobs/goblin"]],
	["items", 4, 2, ["items/axe", "items/sword", "items/heart", "items/scroll", "items/bomb1", "items/bomb2", "items/bomb3", "teleport"]],
	["effects", 3, 2, ["fireball", "slash", "swipe", "spikes", "door", "bonfire"]],
]
## Sheets of three steps by three directions: front, back, right. Left is right
## mirrored. Every frame is a square of this many drawn pixels.
const WALKERS: Dictionary[String, String] = {"climber": "climber", "boss": "boss"}
const SCENERY: Array[String] = ["menu_room", "forge"]
## A tile is this many drawn pixels wide, a quarter of it the lit cap of a wall.
const TILE: int = 32
const CAP: int = 8
const FRAME: int = 76
## The bombs share a frame, so they stay put while they tick.
const BOMB: Vector2i = Vector2i(24, 30)


func _initialize() -> void:
	for sheet: Array in SINGLES:
		var image: Image = load_sheet(sheet[0])
		if image == null: continue
		var cells: Array[Image] = []
		for i: int in (sheet[3] as Array).size(): cells.append(cell(image, sheet[1], sheet[2], i))
		for i: int in (sheet[3] as Array).size():
			var path: String = sheet[3][i]
			if path == "": continue
			var drawn: Image = snap(cells[i], PIXEL[sheet[0]])
			save(framed(drawn, BOMB) if path.begins_with("items/bomb") else drawn, path)
	for sheet: String in WALKERS:
		var image: Image = load_sheet(sheet)
		if image != null: save(walker(image, PIXEL[sheet]), WALKERS[sheet])
	for called: String in SCENERY:
		var image: Image = load_sheet(called)
		if image != null: save(snap(image, PIXEL[called], 0.03), "../backgrounds/" + called)
	var title: Image = load_sheet("logo")
	if title != null:
		title = trimmed(title)
		title = snap(title, PIXEL["logo"])
		save(title.duplicate(), "logo")
		save(icon(title), "icon")
	var portrait: Image = load_sheet("portrait")
	if portrait != null:
		portrait = trimmed(portrait)
		save(snap(portrait, PIXEL["portrait"]), "portrait")
	var stones: Image = load_sheet("tiles")
	if stones != null: tiles(stones).save_png("res://assets/tilesets/stone.png")
	quit()


## In a frame, from its lower left corner.
func framed(image: Image, size: Vector2i) -> Image:
	var result: Image = Image.create(size.x, size.y, false, Image.FORMAT_RGBA8)
	result.blit_rect(image, Rect2i(Vector2i.ZERO, image.get_size()), Vector2i(2, size.y - 2 - image.get_height()))
	return result


func load_sheet(called: String) -> Image:
	var path: String = FROM + called + ".png"
	if !FileAccess.file_exists(path):
		print("no ", path)
		return null
	var image: Image = Image.load_from_file(ProjectSettings.globalize_path(path))
	image.convert(Image.FORMAT_RGBA8)
	return image


func save(image: Image, called: String) -> void:
	var path: String = TO + called + ".png"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(path.get_base_dir()))
	var drawn: Vector2i = image.get_size()
	image.resize(drawn.x * ENLARGE, drawn.y * ENLARGE, Image.INTERPOLATE_NEAREST)
	image.save_png(path)
	print("%s: %s drawn pixels" % [called, drawn])


func cell(image: Image, columns: int, rows: int, index: int) -> Image:
	var size: Vector2 = Vector2(image.get_size()) / Vector2(columns, rows)
	var at: Vector2 = Vector2(index % columns, index / columns) * size
	return trimmed(image.get_region(Rect2i(at.round(), size.floor())))


## Without the empty margin. Faint specks don't count.
func trimmed(image: Image) -> Image:
	var data: PackedByteArray = image.get_data()
	var size: Vector2i = image.get_size()
	var across: PackedInt32Array = []
	var down: PackedInt32Array = []
	across.resize(size.x)
	down.resize(size.y)
	for y: int in size.y:
		for x: int in size.x:
			if data[(y * size.x + x) * 4 + 3] > 127:
				across[x] += 1
				down[y] += 1
	var from: Vector2i = Vector2i(first(across, 4), first(down, 4))
	across.reverse()
	down.reverse()
	return image.get_region(Rect2i(from, size - Vector2i(first(across, 4), first(down, 4)) - from))


func first(counts: PackedInt32Array, least: int) -> int:
	for i: int in counts.size():
		if counts[i] >= least: return i
	return 0


## One colour for each drawn pixel.
func snap(image: Image, pitch: float, same: float = SAME_SHADE) -> Image:
	var size: Vector2i = image.get_size()
	var drawn: Vector2i = Vector2i((Vector2(size) / pitch).round()).max(Vector2i.ONE)
	var step: Vector2 = Vector2(size) / Vector2(drawn)
	var result: Image = Image.create(drawn.x, drawn.y, false, Image.FORMAT_RGBA8)
	var shades: Array[Color] = []
	for y: int in drawn.y:
		for x: int in drawn.x:
			var sum: Color = Color(0, 0, 0, 0)
			var opaque: int = 0
			for i: int in 25:
				var at: Vector2 = (Vector2(x, y) + Vector2(0.3 + 0.1 * (i % 5), 0.3 + 0.1 * (i / 5))) * step
				var color: Color = image.get_pixelv(Vector2i(at).min(size - Vector2i.ONE))
				if color.a < 0.5: continue
				sum += color
				opaque += 1
			if opaque < 13: continue
			var shade: Color = Color(sum.r / opaque, sum.g / opaque, sum.b / opaque)
			result.set_pixel(x, y, nearest(shades, shade, same))
	return result


## The shade already used that looks the same, or this one.
func nearest(shades: Array[Color], shade: Color, same: float) -> Color:
	for used: Color in shades:
		if Vector3(used.r - shade.r, used.g - shade.g, used.b - shade.b).length() < same: return used
	shades.append(shade)
	return shade


## Three steps by four directions: front, back, right, left.
func walker(image: Image, pitch: float) -> Image:
	var sheet: Image = Image.create(FRAME * 3, FRAME * 4, false, Image.FORMAT_RGBA8)
	var cells: Array[Image] = []
	for i: int in 9: cells.append(cell(image, 3, 3, i))
	for i: int in 9:
		var figure: Image = snap(cells[i], pitch)
		put(sheet, figure, Vector2i(i % 3, i / 3))
		if i >= 6:
			figure.flip_x()
			put(sheet, figure, Vector2i(i % 3, 3))
	return sheet


## Feet on the same line, and the head in the middle, so steps don't jump.
func put(sheet: Image, figure: Image, place: Vector2i) -> void:
	var size: Vector2i = figure.get_size()
	var head: Rect2i = figure.get_region(Rect2i(0, 0, size.x, size.y * 2 / 5)).get_used_rect()
	var at: Vector2i = Vector2i(FRAME / 2 - head.get_center().x, FRAME - 4 - size.y)
	sheet.blit_rect(figure, Rect2i(Vector2i.ZERO, size), place * FRAME + at)


## The tower of the logo, alone in a square.
func icon(title: Image) -> Image:
	var tower: Image = title.get_region(Rect2i(0, 0, title.get_width() * 28 / 100, title.get_height()))
	var side: int = maxi(tower.get_width(), tower.get_height()) + 2
	var result: Image = Image.create(side, side, false, Image.FORMAT_RGBA8)
	result.blit_rect(tower, Rect2i(Vector2i.ZERO, tower.get_size()), (Vector2i(side, side) - tower.get_size()) / 2)
	return result


## Four floors; three walls and a torch; then the caps of the walls turned, for
## the walls to the right and to the left of a floor.
func tiles(sheet: Image) -> Image:
	var result: Image = Image.create(TILE * 4, TILE * 4, false, Image.FORMAT_RGBA8)
	var side: float = sheet.get_height() / 2.0
	for i: int in 8:
		var place: Vector2i = Vector2i(i % 4, i / 4)
		# A little inside, off the seams.
		var tile: Image = sheet.get_region(Rect2i((Vector2(place) * side).ceil() + Vector2(4, 4), Vector2(side - 8, side - 8)))
		if i == 7: tile = without_magenta(tile)
		tile = snap(tile, tile.get_width() / float(TILE), 0.03)
		result.blit_rect(tile, Rect2i(0, 0, TILE, TILE), place * TILE)
		if i < 4 || i == 7: continue
		for turned: int in 2:
			var cap: Image = tile.get_region(Rect2i(0, 0, TILE, CAP))
			cap.rotate_90(COUNTERCLOCKWISE if turned == 0 else CLOCKWISE)
			result.blit_rect(cap, Rect2i(0, 0, CAP, TILE), Vector2i(place.x, 2 + turned) * TILE)
	return result


func without_magenta(image: Image) -> Image:
	for y: int in image.get_height():
		for x: int in image.get_width():
			var color: Color = image.get_pixel(x, y)
			if color.r > 0.6 && color.b > 0.6 && color.g < 0.45: image.set_pixel(x, y, Color(0, 0, 0, 0))
	return image
