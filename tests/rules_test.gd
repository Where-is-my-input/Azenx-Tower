extends WimiNodeTestCase
## Rules that were broken once: the edges of the map, blows that count twice,
## and winning or climbing while dead.


func after_each() -> void:
	await Play.leave(self)
	Global.seed = "azenx"


func make(path: String) -> Node:
	var node: Node = (load(path) as PackedScene).instantiate()
	add_child(node)
	return node


func test_no_teleport_out_of_the_map() -> void:
	for i: int in 5:
		Global.seed = "edge %d" % i
		await Play.open_floor(self, 0)
		var body: CharacterBody2D = Play.body()
		body.global_position = Vector2(32, 32)
		for side: Vector2 in [Vector2.LEFT, Vector2.UP]:
			for tiles: int in range(2, 9):
				body.dirLooking = side
				body.teleportRange = tiles
				body.teleport()
				check_eq(body.global_position, Vector2(32, 32), "%d tiles %s of the corner" % [tiles, side])
		await Play.leave(self)


func test_the_shortest_teleport_always_works() -> void:
	await Play.open_floor(self, 1)
	var body: CharacterBody2D = Play.body()
	await physics_frames(2)
	var from: Vector2 = body.global_position
	body.mana = 1
	body.dirLooking = Vector2.RIGHT
	body.teleport()
	check_eq(body.global_position, from + Vector2(128, 0), "with 1 mana left")
	check_eq(body.mana, 0, "which it takes")


func test_the_dead_are_not_hit_again() -> void:
	var enemy: Node = make("res://code/enemy/zombie.tscn").get_child(0)
	check_eq([enemy.getHit(999), enemy.getHit(999)], [true, false], "an enemy pays its XP once")
	await Play.open_floor(self, 10)
	var boss: Node = Global.player.get_parent().get_node("boss/cbBoss")
	check_eq([boss.getHit(999), boss.getHit(999)], [true, false], "the boss falls once")


func test_no_climbing_and_no_winning_while_dead() -> void:
	var room: Node = await Play.open_floor(self, 10)
	var body: CharacterBody2D = Play.body()
	body.hp = 0
	room.win()
	check(body.is_inside_tree(), "a dead climber doesn't win")
	var door: Node = make("res://code/world/floor_exit.tscn")
	door.climb(body)
	check_eq(Global.floor, 10, "nor climb")


func test_the_swings_hit_who_attacks_beside_the_boss() -> void:
	var room: Node = await Play.open_floor(self, 10)
	var body: CharacterBody2D = Play.body()
	var boss: CharacterBody2D = room.get_node("boss/cbBoss")
	body.global_position = boss.global_position + Vector2(0, 64)
	body.pos = body.global_position
	body.previousPosition = body.global_position
	await physics_frames(2)
	boss.nextAttack = 2
	boss.turnsStandBy = 1
	Global.nextTurn.emit()
	await physics_frames(4)
	check_eq(body.hp, body.maxHP, "they are announced a turn before")
	body.weapon.attack()
	await physics_frames(20)
	check_eq(body.hp, body.maxHP - boss.atk, "and then they hit")


func test_bombs_burst_in_eight_directions() -> void:
	var fire: Node2D = (load("res://code/enemy/enemy_spell.tscn") as PackedScene).instantiate()
	fire.direction = Vector2(1, -1)
	add_child(fire)
	check_eq(fire.direction, Vector2(1, -1), "diagonals too")
	check_near(fire.spr_spell.rotation_degrees, 45.0, 0.01, "and the picture points there")


func test_a_spell_is_one_turn() -> void:
	await Play.open_floor(self, 10)
	var turns: Array[int] = [0]
	var count: Callable = func() -> void: turns[0] += 1
	Global.nextTurn.connect(count)
	var fire: Node2D = (load("res://code/spell/spell.tscn") as PackedScene).instantiate()
	Play.body().add_child(fire)
	var wall: StaticBody2D = StaticBody2D.new()
	add_child(wall)
	fire._on_hitbox_body_entered(wall)
	fire._on_hitbox_body_entered(wall)
	await settle()
	Global.nextTurn.disconnect(count)
	check_eq(turns[0], 1, "even when it touches two things")


func test_numbers_float_on_every_kind_of_floor() -> void:
	for number: int in [0, 1, 10]:
		var scene: Node = await Play.open_floor(self, number)
		var before: int = scene.get_child_count()
		Global.damageAnimLog.emit(Global.logType.DAMAGE, "3", Vector2.ZERO)
		check_eq(scene.get_child_count(), before + 1, "floor %d" % number)
		await Play.leave(self)
