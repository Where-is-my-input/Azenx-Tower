extends WimiNodeTestCase
## What is about to hurt is shown a turn before.

var scene: Node


func after_each() -> void:
	await Play.leave(self)


func boss_room() -> CharacterBody2D:
	scene = await Play.open_floor(self, 10)
	Global.godMode = true
	return scene.get_node("boss/cbBoss") as CharacterBody2D


func turn() -> void:
	Global.nextTurn.emit()
	await physics_frames(4)


func test_fire_falls_where_it_was_shown() -> void:
	var boss: CharacterBody2D = await boss_room()
	boss.nextAttack = 0
	boss.turnsStandBy = 2
	await turn()
	var rain: Node2D = boss.get_parent()
	var shown: Dictionary = rain.danger.cells.duplicate()
	check_gt(shown.size(), 0, "the columns are marked")
	Global.nextTurn.emit()
	var fires: Array[Node] = rain.get_children().filter(func(node: Node) -> bool: return node.scene_file_path.ends_with("enemy_spell.tscn"))
	check_gt(fires.size(), 0, "fire falls")
	var columns: Dictionary = {}
	for fire: Node2D in fires:
		columns[Danger.cellOf(fire.global_position).x] = true
		check(shown.has(Danger.cellOf(fire.global_position)), "fire at %s was marked" % fire.global_position)
	for cell: Vector2i in shown: check(columns.has(cell.x), "no mark without fire at %s" % cell)
	check(rain.danger.cells.is_empty(), "and the marks go")


func test_swings_and_bombs_are_shown() -> void:
	var boss: CharacterBody2D = await boss_room()
	boss.get_parent().oneHundredSwings()
	await physics_frames(2)
	var swings: Node = boss.get_parent().get_child(-1)
	check(swings.danger.cells.has(Danger.cellOf(boss.global_position) + Vector2i.DOWN), "swings are marked around the boss")
	check_eq(swings.danger.cells.size(), swings.a_swings.get_child_count(), "each of them")
	boss.turnsStandBy = 9
	await turn()
	boss.turnsStandBy = 9
	boss.get_parent().bombShelling()
	await physics_frames(2)
	var bombs: Array[Node] = scene.get_children().filter(func(node: Node) -> bool: return node.scene_file_path.ends_with("spell/bomb.tscn"))
	check_gt(bombs.size(), 0, "bombs lie there")
	for bomb: Node in bombs: check(bomb.danger.cells.is_empty(), "a fresh bomb is no danger yet")
	for i: int in 2:
		boss.turnsStandBy = 9
		await turn()
	for bomb: Node2D in bombs:
		check(bomb.danger.cells.has(Danger.cellOf(bomb.global_position)), "it is marked the turn before it bursts")


func test_health_bars_and_alerts_only_when_they_matter() -> void:
	scene = await Play.open_floor(self, 0)
	var enemy: Node = null
	for node: Node in scene.spawns.get_children():
		if node.is_in_group("Enemy"): enemy = node.get_child(0)
	check(not enemy.pb_hp.visible, "an unhurt enemy has no bar")
	enemy.getHit(1)
	check(enemy.pb_hp.visible, "a hurt one has")
	enemy.attackTurn = true
	check(enemy.alert.visible, "about to attack")
	enemy.attackTurn = false
	check(not enemy.alert.visible, "and not any more")


func test_the_aim_tells_whether_a_teleport_lands() -> void:
	await boss_room()
	var body: CharacterBody2D = Play.body()
	body.aim.global_position = body.global_position + Vector2(0, -128)
	check_eq(body.aim.state(), body.aim.FREE, "open floor")
	body.aim.global_position = (scene.get_node("boss/cbBoss") as Node2D).global_position
	check_eq(body.aim.state(), body.aim.BLOCKED, "somebody stands there")
	body.aim.global_position = Vector2(-640, -640)
	check_eq(body.aim.state(), body.aim.BLOCKED, "outside")
	body.teleportCooldown = 3
	check_eq(body.aim.state(), body.aim.RECHARGING, "recharging")


func test_two_dangers_on_a_tile_are_drawn_once() -> void:
	var first: Danger = Danger.new()
	var second: Danger = Danger.new()
	add_child(first)
	add_child(second)
	for danger: Danger in [first, second]: danger.mark(Vector2i(2, 2))
	var all: Array[Node] = get_tree().get_nodes_in_group("danger")
	check(not first.shownBefore(Vector2i(2, 2), all), "the first draws it")
	check(second.shownBefore(Vector2i(2, 2), all), "the second doesn't")
	first.clear()
	check(not second.shownBefore(Vector2i(2, 2), all), "until the first is gone")
