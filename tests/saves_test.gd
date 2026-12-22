extends WimiNodeTestCase
## What the game remembers between sessions, and the run timer.


func after_each() -> void:
	await Play.leave(self)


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
