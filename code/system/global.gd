extends Node

const PLAYER: PackedScene = preload("res://code/player/player.tscn")
const ASP_GLOBAL: PackedScene = preload("res://code/system/asp_global.tscn")

## The player acted; the enemies are next.
signal nextTurn
## The enemies acted; the player is next.
signal enemyTurn

## A floor being laid. Cells of the map, not pixels.
signal spawnPlayer(cell: Vector2)
signal spawnEnemy(cell: Vector2)
signal spawnExit(cell: Vector2)
signal spawnSpike(cell: Vector2)
signal spawnItem(cell: Vector2)
signal floorGenerated
signal limitCamera(left: int, right: int, top: int, bottom: int)

signal dropItem(pos: Vector2, kind: weaponType)
signal teleported

signal updateHUD(player: Node2D)
signal updateHUDLevel(player: Node2D)
signal updateHUDResources(player: Node2D)
signal updateHUDxp(player: Node2D)
signal damageLog(line: String)
signal manaLog(line: String)
signal damageAnimLog(type: logType, value: String, pos: Vector2)

enum gameMode { ARCADE, ENDLESS }
enum enemyType { CHUPA_CU, SPIRIT_WOLF, GOBLIN }
enum weaponType { AXE, SWORD, FIREBALL, BOMB, HANDS }
enum logType { DAMAGE, HEAL, LEVEL_UP, MANA, XP }

var currentGameMode: gameMode = gameMode.ARCADE
var seed: String = "azenx"
var floor: int = 0
## Hits do nothing to the player. For the tests.
var godMode: bool = false

## Seconds of play in this run; the pause and the screens after it don't count.
var runtime: float = 0.0
var timing: bool = false

## The map with its walls, in pixels: where a climber can be.
var mapArea: Rect2 = Rect2()

var player: Node2D = null
var soundTrack: AudioStreamPlayer = null

func _ready() -> void:
	soundTrack = ASP_GLOBAL.instantiate()
	soundTrack.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(soundTrack)
	instantiatePlayer()
	RenderingServer.set_default_clear_color(Color8(24, 22, 30))   # the inside of the walls (stone.gd)

func _process(delta: float) -> void:
	if timing: runtime += delta

# The player is out of the tree between floors, so nothing else frees it.
func _exit_tree() -> void:
	if is_instance_valid(player) && !player.is_inside_tree():
		player.free()

## Both modes start with a new climber on floor 0. Arcade ends with the floor 10
## boss; Endless has no end.
func startRun(mode: gameMode) -> void:
	currentGameMode = mode
	if is_instance_valid(player): player.queue_free()
	instantiatePlayer()
	floor = 0
	runtime = 0.0
	timing = true

## Back to the main menu in the middle of a run.
func leaveRun() -> void:
	timing = false
	if player.get_parent() != null: player.get_parent().remove_child(player)
	get_tree().change_scene_to_file("res://code/HUD/main_menu.tscn")

func isPrime(number: int) -> bool:
	if number % 2 == 0: return false
	var tester: int = 3
	while tester * tester <= number:
		if number % tester == 0: return false
		tester += 2
	return true

func changeFloor() -> void:
	get_tree().change_scene_to_file(floorScene(floor))

## Every 10th floor is the boss, odd prime floors (and floor 1) a campfire.
func floorScene(number: int) -> String:
	if number % 10 == 0:
		return "res://code/boss/boss_phase_one.tscn"
	if isPrime(number):
		return "res://code/world/camp_fire.tscn"
	return "res://code/world/floor.tscn"

## The level of the enemies on a floor.
func enemyLevel(number: int) -> float:
	return number - sqrt(number) * 2 + 1

func instantiatePlayer() -> void:
	player = PLAYER.instantiate()
	# In and out of the tree, so that it is ready.
	add_child(player)
	remove_child(player)

## The run time as hours:minutes:seconds.thousandths.
func timeText() -> String:
	var msec: int = roundi(runtime * 1000)
	return "%02d:%02d:%02d.%03d" % [msec / 3600000, msec / 60000 % 60, msec / 1000 % 60, msec % 1000]
