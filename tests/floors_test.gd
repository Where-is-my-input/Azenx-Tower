extends WimiNodeTestCase
## Every scene opens without an error, and each floor number leads where it should.

const BOSS: String = "res://code/boss/boss_phase_one.tscn"
const CAMP: String = "res://code/world/camp_fire.tscn"
const NORMAL: String = "res://code/debug/debug.tscn"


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
