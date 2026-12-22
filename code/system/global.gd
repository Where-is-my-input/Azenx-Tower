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

var player:Node2D = null
var soundTrack = null

func _ready() -> void:
	soundTrack = ASP_GLOBAL.instantiate()
	add_child(soundTrack)
	instantiatePlayer()
	RenderingServer.set_default_clear_color(Color.BLACK)#DARK_SLATE_GRAY

# The player is out of the tree between floors, so nothing else frees it.
func _exit_tree() -> void:
	if is_instance_valid(player) && !player.is_inside_tree():
		player.free()

func healPlayer():
	player.fullHeal()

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

var showTimer = false
var timed = false
var time: float = 0.0
var hours: int = 0
var minutes: int = 0
var seconds: int = 0
var msec: int = 0

func _process(delta):
	time += delta
	msec = fmod(time, 1) * 100
	seconds = fmod(time, 60)
	minutes = fmod(time, 3600) / 60
	hours = floor(time / 60 / 60 / 60)

func resetIGT():
	time = 0.0
	hours = 0
	minutes = 0
	seconds = 0
	msec = 0
