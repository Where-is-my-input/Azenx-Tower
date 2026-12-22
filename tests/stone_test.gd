extends WimiNodeTestCase
## The stone drawn over a floor shows what the maps really are.


func after_each() -> void:
	await Play.leave(self)
	Global.seed = "azenx"


func stone_of(scene: Node) -> Node2D:
	return scene.find_child("stone", true, false) as Node2D


func test_it_shows_the_floor_that_is_there() -> void:
	for i: int in 5:
		Global.seed = "stone %d" % i
		var scene: Node = await Play.open_floor(self, 0)
		var stone: Node2D = stone_of(scene)
		check_eq(stone.open.size(), scene.tile.cells.size(), "every cell of floor is paved")
		for cell: Vector2i in stone.faces:
			if stone.open.has(cell) or not stone.open.has(cell + Vector2i.DOWN): fail("a wall's front at %s" % cell)
		for cell: Vector2i in stone.torches: check(stone.faces.has(cell), "torches hang on walls")
		await Play.leave(self)


func test_the_rooms_are_paved_where_one_can_stand() -> void:
	for number: int in [1, 10]:
		var scene: Node = await Play.open_floor(self, number)
		var stone: Node2D = stone_of(scene)
		check_gt(stone.open.size(), 20, "floor %d has a floor" % number)
		check(stone.open.has(Vector2i((Play.body().global_position / 64).floor())), "the player stands on it")
		for node: Node in scene.find_children("*", "Node2D", true, false):
			if node.scene_file_path.ends_with("floor_exit.tscn"):
				check(stone.open.has(Vector2i(((node as Node2D).global_position / 64).floor())), "and so does the door")
		await Play.leave(self)


func test_a_floor_always_looks_the_same() -> void:
	var first: Node2D = stone_of(await Play.open_floor(self, 0))
	var torches: Array = first.torches.duplicate()
	await Play.leave(self)
	var again: Node2D = stone_of(await Play.open_floor(self, 0))
	check_eq(again.torches, torches, "the same seed lights the same torches")
