extends Node
const PLAYER = preload("res://code/player/player.tscn")
const ASP_GLOBAL = preload("res://code/system/asp_global.tscn")

signal nextTurn
signal enemyTurn
signal floorGenerated
signal spawnPlayer
signal spawnEnemy
signal spawnExit
signal spawnSpike
signal spawnItem
signal setDoorCoordinates

signal teleported
signal updateHUD
signal updateHUDLevel
signal updateHUDResources
signal updateHUDxp
signal limitCamera
signal damageLog
signal manaLog
signal damageAnimLog

var godMode = false

enum gameMode { ARCADE, ENDLESS }
enum enemyType { CHUPA_CU, SPIRIT_WOLF, GOBLIN }
enum weaponType { AXE, SWORD, FIREBALL, BOMB, HANDS }

var currentGameMode = gameMode.ARCADE
var seed = "azenx"
var floor = 0
var endlessFloor = 0
var endlessClimber: Dictionary = {}
## Where the highest floor and its climber are kept between sessions.
var savePath: String = "user://climb.json"

var player:Node2D = null
var soundTrack = null

func _ready() -> void:
	loadClimb()
	soundTrack = ASP_GLOBAL.instantiate()
	soundTrack.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(soundTrack)
	instantiatePlayer()
	RenderingServer.set_default_clear_color(Color.BLACK)#DARK_SLATE_GRAY

# The player is out of the tree between floors, so nothing else frees it.
func _exit_tree() -> void:
	if is_instance_valid(player) && !player.is_inside_tree():
		player.free()

## Arcade starts with a new climber on floor 0. Endless goes on from the highest
## floor reached, with the climber who got there.
func startRun(mode: gameMode) -> void:
	currentGameMode = mode
	if is_instance_valid(player): player.queue_free()
	instantiatePlayer()
	floor = 0
	if mode == gameMode.ENDLESS:
		floor = endlessFloor
		player.get_child(0).becomeClimber(endlessClimber)
	runtime = 0.0
	timing = true

## Called when a run ends, however it ends.
func rememberClimb() -> void:
	var further: bool = floor > endlessFloor || (currentGameMode == gameMode.ENDLESS && floor == endlessFloor)
	if !further || !is_instance_valid(player): return
	endlessFloor = floor
	endlessClimber = player.get_child(0).climber()
	var error: Error = WimiStorage.write_json(savePath, {"floor": endlessFloor, "climber": endlessClimber})
	if error != OK: push_warning("The climb was not saved: %s" % error_string(error))

func loadClimb() -> void:
	var saved: Dictionary = WimiStorage.read_json_dict(savePath)
	var reached: Variant = saved.get("floor", 0)
	var who: Variant = saved.get("climber", {})
	if !(reached is float || reached is int) || !(who is Dictionary): return
	endlessFloor = maxi(0, int(reached))
	endlessClimber = who

## Back to the main menu in the middle of a run.
func leaveRun() -> void:
	timing = false
	if player.get_parent() != null: player.get_parent().remove_child(player)
	get_tree().change_scene_to_file("res://code/HUD/main_menu.tscn")

func _input(event: InputEvent) -> void:
	return
	if event.is_action_pressed("reset"):
		instantiatePlayer()
		get_tree().change_scene_to_file("res://code/main.tscn")
	elif event.is_action_pressed("primeTest"):
		Global.floor += 1
		var xpNeeded:int = floor + ((25 + floor) * floor) + sqrt(floor)
		var floorMobLevel:int = floor - (sqrt(floor) * 2) + floor - sqrt(floor) + 1 - sqrt(floor)
		floorMobLevel = floor - sqrt(floor) * 2 + 2
		print(floorMobLevel, " - ", floor)

func isPrime(number: int) -> bool:
	if number % 2 == 0: return false
	var tester: int = 3
	while tester * tester <= number:
		if number % tester == 0: return false
		tester += 2
	return true

func changeFloor():
	rememberClimb()
	get_tree().change_scene_to_file(floorScene(floor))

# Every 10th floor is the boss, prime floors (and floor 1) a campfire.
func floorScene(number: int) -> String:
	if number % 10 == 0:
		return "res://code/boss/boss_phase_one.tscn"
	if isPrime(number):
		return "res://code/world/camp_fire.tscn"
	return "res://code/debug/debug.tscn"

func instantiatePlayer():
	#if player == null || player.is_empty(): 
	player = PLAYER.instantiate()
	add_child(player)
	remove_child(player)

## Seconds of play in this run; the pause and the screens after it don't count.
var runtime: float = 0.0
var timing: bool = false

func _process(delta: float) -> void:
	if timing: runtime += delta

## The run time as hours:minutes:seconds.thousandths.
func timeText() -> String:
	var msec: int = roundi(runtime * 1000)
	return "%02d:%02d:%02d.%03d" % [msec / 3600000, msec / 60000 % 60, msec / 1000 % 60, msec % 1000]
