extends WimiNodeTestCase
## Every scene opens without an error, and each floor number leads where it should.

const BOSS: String = "res://code/boss/boss_phase_one.tscn"
const CAMP: String = "res://code/world/camp_fire.tscn"
const NORMAL: String = "res://code/world/floor.tscn"


func after_each() -> void:
	await Play.leave(self)


func test_floor_numbers_lead_to_their_scenes() -> void:
	for number: int in [10, 20, 30, 100]:
		check_eq(Global.floorScene(number), BOSS, "floor %d is the boss" % number)
	for number: int in [1, 3, 5, 7, 11, 13, 97]:
		check_eq(Global.floorScene(number), CAMP, "floor %d is a campfire" % number)
	for number: int in [2, 4, 6, 8, 9, 15, 21, 25, 49]:
		check_eq(Global.floorScene(number), NORMAL, "floor %d is a normal floor" % number)


func test_menu_screens_open() -> void:
	for path: String in ["main_menu", "options", "credits", "game_over", "you_win"]:
		var scene: Node = (load("res://code/HUD/%s.tscn" % path) as PackedScene).instantiate()
		add_child(scene)
		await settle()
		check(scene.is_inside_tree(), "%s opens" % path)
		scene.queue_free()
		await settle()


func test_each_kind_of_floor_opens() -> void:
	for number: int in [0, 1, 10]:
		var scene: Node = await Play.open_floor(self, number)
		check(scene.is_ancestor_of(Global.player), "the player is on floor %d" % number)
		check(not Play.body().blockMovement, "the player can act on floor %d" % number)
		await Play.leave(self)


func test_levelling_up() -> void:
	await Play.open_floor(self, 1)
	var body: CharacterBody2D = Play.body()
	var before: Dictionary = {"level": body.level, "atk": body.atk, "maxHP": body.maxHP}
	body.getXP(body.xpNeeded)
	check_eq(body.level, before["level"] + 1, "enough XP gives a level")
	check_eq(body.atk, before["atk"] + 1, "and one attack")
	check_gt(body.maxHP, before["maxHP"], "and more health")
	check_eq(body.xp, 0, "the XP is spent")


func test_nothing_happens_before_the_first_step() -> void:
	for i: int in 30:
		Global.seed = "still %d" % i
		var scene: Node = await Play.open_floor(self, 0)
		var body: CharacterBody2D = Play.body()
		await physics_frames(3)
		check_eq([Global.floor, body.hp, body.global_position], [0, 25, scene.playerStart], "seed %d" % i)
		await Play.leave(self)
	Global.seed = "azenx"


func test_the_boss_room_after_a_tiny_floor() -> void:
	await Play.open_floor(self, 0)
	Play.body().limitCamera(-128, 448, -128, 448)
	Global.mapArea = Rect2(-128, -128, 576, 576)
	var room: Node = (load("res://code/boss/boss_phase_one.tscn") as PackedScene).instantiate()
	Global.player.get_parent().remove_child(Global.player)
	add_child(room)
	await physics_frames(2)
	check_eq(Play.body().global_position, Vector2(608, 544), "the player stands before the boss")


## Where the player stood on the last floor must not matter on the next one,
## even when its door is right there.
func test_the_old_place_opens_no_door() -> void:
	var tried: int = 0
	for i: int in 200:
		if tried == 3: break
		Global.seed = "old %d" % i
		var scene: Node = await Play.open_floor(self, 0)
		var door: Vector2i = scene.tile.exit
		await Play.leave(self)
		if door.x < 11 or door.x > 14 or door.y < 3 or door.y > 6: continue
		tried += 1
		await Play.open_floor(self, 1)   # the campfire, whose floor is open there
		Play.body().global_position = Vector2(door) * 64.0 + Vector2(32, 32)
		await physics_frames(3)
		Global.player.get_parent().remove_child(Global.player)
		Global.floor = 0
		await Play.enter(self, "res://code/world/floor.tscn")
		await physics_frames(3)
		check_eq(Global.floor, 0, "still on the floor just entered (%s)" % Global.seed)
		await Play.leave(self)
	Global.seed = "azenx"
	check_eq(tried, 3, "three such floors were found")
