extends WimiNodeTestCase
## Arcade starts over; Endless goes on with the climber who got highest.


func before_each() -> void:
	Global.endlessFloor = 0
	Global.endlessClimber = {}
	Global.startRun(Global.gameMode.ARCADE)


func after_each() -> void:
	await Play.leave(self)
	before_each()


func grow() -> void:
	var body: CharacterBody2D = Play.body()
	body.getXP(200)
	body.equipWeapon((load("res://code/weapon/sword.tscn") as PackedScene).instantiate())
	body.equipSpell(load("res://code/spell/bomb.tscn"))


func test_arcade_starts_over() -> void:
	await Play.enter(self, "res://code/debug/debug.tscn")
	grow()
	check_gt(Play.body().level, 1, "the climber grew")
	Global.floor = 6
	await Play.leave(self)
	Global.rememberClimb()
	Global.startRun(Global.gameMode.ARCADE)
	var body: CharacterBody2D = Play.body()
	check_eq([Global.floor, body.level, body.atk, body.hp, body.maxHP], [0, 1, 2, 25, 25], "a new climber on floor 0")
	check_eq(body.weapon.weaponType, Global.weaponType.HANDS, "bare-handed")
	check(body.spell == null, "with no spell")


func test_endless_goes_on_with_the_best_climber() -> void:
	await Play.enter(self, "res://code/debug/debug.tscn")
	grow()
	var before: Dictionary = Play.body().climber()
	Global.floor = 12
	await Play.leave(self)
	Global.rememberClimb()
	Global.startRun(Global.gameMode.ARCADE)
	Global.floor = 3
	Global.rememberClimb()
	Global.startRun(Global.gameMode.ENDLESS)
	check_eq(Global.floor, 12, "from the highest floor")
	await Play.enter(self, "res://code/debug/debug.tscn")
	var body: CharacterBody2D = Play.body()
	check_eq(body.climber(), before, "with the level and gear of that climb")
	check_eq(body.hp, body.maxHP, "healed")
