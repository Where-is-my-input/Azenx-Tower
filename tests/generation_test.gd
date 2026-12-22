extends WimiNodeTestCase
## A seed always gives the same floor, and every floor can be crossed on foot.

var tiles: Node2D
var spawned: Array = []


func _init() -> void:
	time_limit = 120.0


func before_each() -> void:
	tiles = (load("res://code/tile_set/autotile.tscn") as PackedScene).instantiate() as Node2D
	add_child(tiles)
	for kind: String in ["spawnPlayer", "spawnExit", "spawnEnemy", "spawnSpike", "spawnItem"]:
		Global.connect(kind, note.bind(kind))


func after_each() -> void:
	for kind: String in ["spawnPlayer", "spawnExit", "spawnEnemy", "spawnSpike", "spawnItem"]:
		Global.disconnect(kind, note)
	Global.seed = "azenx"


func note(pos: Vector2, kind: String) -> void:
	spawned.append([kind, pos])


func test_every_floor_can_be_crossed() -> void:
	var blocked: int = 0
	var alike: int = 0
	var smallest: int = 9999
	for i: int in 1000:
		Global.seed = "seed %d" % (i / 20)
		Global.floor = i % 20
		tiles.generate()
		var room: Dictionary = tiles.roomOf(tiles.start)
		if not room.has(tiles.exit) or not room.has(Vector2i.ZERO): blocked += 1
		if tiles.start == tiles.exit: alike += 1
		smallest = mini(smallest, room.size())
		if tiles.tile_map_layer.get_cell_source_id(tiles.start) != -1: blocked += 1
	check_eq(blocked, 0, "the exit and the corner are in reach on 1000 floors")
	check_eq(alike, 0, "the player never starts on the exit")
	check_gt(smallest, 5, "the smallest floor has room to walk")


func test_a_seed_gives_one_floor() -> void:
	Global.seed = "azenx"
	Global.floor = 4
	spawned.clear()
	tiles.generate()
	var first: Array = [tiles.size, tiles.cells.duplicate(), spawned.duplicate()]
	randf()
	spawned.clear()
	tiles.generate()
	check_eq(tiles.size, first[0], "same size")
	check(tiles.cells == first[1], "same walls")
	check(spawned == first[2], "same places for the player, exit, enemies, spikes and items")
	Global.floor = 6
	tiles.generate()
	check(tiles.cells != first[1], "another floor is another map")


func test_what_spawns_follows_the_seed_too() -> void:
	var looks: Array[String] = []
	for i: int in 2:
		var floor_scene: Node = await Play.open_floor(self, 4)
		var found: Array[String] = []
		for thing: Node in floor_scene.get_node("spawns").get_children():
			found.append("%s %s" % [thing.scene_file_path, thing.position])
		looks.append("\n".join(found) + str(Play.body().global_position))
		var at: Vector2 = Play.body().global_position
		check_eq(Vector2(fposmod(at.x, 64.0), fposmod(at.y, 64.0)), Vector2(32, 32), "the player stands on the grid")
		await Play.leave(self)
	check_eq(looks[0], looks[1], "the same enemies and items twice")


func test_the_fights_are_not_fixed_by_the_seed() -> void:
	var rolls: Array[int] = []
	for i: int in 2:
		tiles.generate()
		rolls.append(randi())
	check_ne(rolls[0], rolls[1], "the dice after the floor is laid differ")
