class_name Play
extends RefCounted
## What the suites share: put the player on a floor, take it off again.


## The player's body: Global.player is the scene around it.
static func body() -> CharacterBody2D:
	return Global.player.get_child(0) as CharacterBody2D


## Opens floor `number` under `suite` with a new player on it.
static func open_floor(suite: WimiNodeTestCase, number: int) -> Node:
	if is_instance_valid(Global.player):
		Global.player.queue_free()
	Global.instantiatePlayer()
	Global.floor = number
	return await enter(suite, Global.floorScene(number) if number > 0 else "res://code/debug/debug.tscn")


static func enter(suite: WimiNodeTestCase, path: String) -> Node:
	var scene: Node = (load(path) as PackedScene).instantiate()
	suite.add_child(scene)
	await suite.settle()
	return scene


## Takes the player out before the floor around it is freed.
static func leave(suite: WimiNodeTestCase) -> void:
	Global.godMode = false
	if is_instance_valid(Global.player) and Global.player.get_parent() != null:
		Global.player.get_parent().remove_child(Global.player)
	for child: Node in suite.get_children():
		child.queue_free()
	await suite.settle()
