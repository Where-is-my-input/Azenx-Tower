extends WimiNodeTestCase
## What the game remembers between sessions, and the run timer.


func before_each() -> void:
	Global.savePath = temp_dir().path_join("climb.json")
	WimiStorage.delete(Global.savePath)
	Global.endlessFloor = 0
	Global.endlessClimber = {}


func after_each() -> void:
	await Play.leave(self)
	Global.savePath = "user://climb.json"
	Global.endlessFloor = 0
	Global.endlessClimber = {}


func restart() -> void:
	Global.endlessFloor = 0
	Global.endlessClimber = {}
	Global.loadClimb()


func test_the_climb_is_kept() -> void:
	Global.startRun(Global.gameMode.ARCADE)
	await Play.enter(self, "res://code/debug/debug.tscn")
	Play.body().getXP(200)
	Play.body().equipWeapon((load("res://code/weapon/axe.tscn") as PackedScene).instantiate())
	var climber: Dictionary = Play.body().climber()
	Global.floor = 14
	Global.rememberClimb()
	await Play.leave(self)
	restart()
	Global.startRun(Global.gameMode.ENDLESS)
	check_eq(Global.floor, 14, "the floor after a restart")
	await Play.enter(self, "res://code/debug/debug.tscn")
	check_eq(Play.body().climber(), climber, "and the climber")


func test_a_broken_save_starts_over() -> void:
	for text: String in ["", "nonsense", "[]", "{\"floor\": \"ten\"}", "{\"floor\": 3, \"climber\": 5}"]:
		WimiStorage.write_text(Global.savePath, text, false)
		restart()
		check_eq(Global.endlessFloor, 0, "%s is not a climb" % text)


func test_the_volume_is_kept() -> void:
	var level: float = Settings.get_volume("bgm")
	Settings.set_volume("bgm", 0.4)
	Settings.save()
	Settings.set_volume("bgm", 0.9)
	Settings.load_settings()
	check_near(Settings.get_volume("bgm"), 0.4, 0.001, "the volume saved is the one that comes back")
	Settings.set_volume("bgm", level)


func test_the_options_open_in_silence() -> void:
	var options: Node = (load("res://code/HUD/options.tscn") as PackedScene).instantiate()
	add_child(options)
	await settle()
	check(not options.aspsfx.playing and not options.aspva.playing, "no test sound on opening")
	Settings.set_volume("sfx", 0.5)
	check(options.aspsfx.playing, "one when the volume changes")
	Settings.set_volume("sfx", 1.0)


func test_run_time() -> void:
	for pair: Array in [[20.56, "00:00:20.560"], [0.007, "00:00:00.007"], [75.25, "00:01:15.250"], [3725.5, "01:02:05.500"]]:
		Global.runtime = pair[0]
		check_eq(Global.timeText(), pair[1])


func test_the_timer_stops_with_the_player() -> void:
	Global.startRun(Global.gameMode.ARCADE)
	await Play.enter(self, "res://code/boss/boss_phase_one.tscn")
	check(Global.timing, "it runs during the run")
	Play.body().hp = 1
	Global.player.get_child(0).dead.disconnect(get_child(0).gameOver)
	Play.body().getHit(5)
	check(not Global.timing, "and stops at the death")
	Play.body().getHit(5)
