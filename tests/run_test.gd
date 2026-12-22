extends WimiNodeTestCase
## Every run starts over, whatever the last one reached.


func before_each() -> void:
	Global.startRun(Global.gameMode.ARCADE)


func after_each() -> void:
	await Play.leave(self)
	before_each()


func grow() -> void:
	var body: CharacterBody2D = Play.body()
	body.getXP(200)
	body.equipWeapon((load("res://code/weapon/sword.tscn") as PackedScene).instantiate())
	body.equipSpell(load("res://code/spell/bomb.tscn"))


func test_every_run_starts_over() -> void:
	for mode: int in [Global.gameMode.ARCADE, Global.gameMode.ENDLESS]:
		await Play.enter(self, "res://code/debug/debug.tscn")
		grow()
		check_gt(Play.body().level, 1, "the climber grew")
		Global.floor = 6
		await Play.leave(self)
		Global.startRun(mode)
		var body: CharacterBody2D = Play.body()
		check_eq([Global.floor, body.level, body.atk, body.hp, body.maxHP], [0, 1, 2, 25, 25], "a new climber on floor 0")
		check_eq(body.weapon.weaponType, Global.weaponType.HANDS, "bare-handed")
		check(body.spell == null, "with no spell")
		await Play.leave(self)
