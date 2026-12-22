extends Node2D
@onready var cb_2_player: CharacterBody2D = $cb2Player
@onready var camera_2d: Camera2D = $cb2Player/Camera2D

## Call it with the position set, before the player is added to the floor.
func enterFloor():
	forgetOldPlace()
	#cb_2_player.global_position = pos
	process_mode = Node.PROCESS_MODE_INHERIT
	Global.updateHUD.emit(cb_2_player)
	Global.updateHUDLevel.emit(cb_2_player)
	Global.updateHUDResources.emit(cb_2_player)
	cb_2_player.pos = cb_2_player.global_position
	Global.enemyTurn.emit()
	if cb_2_player != null:
		if cb_2_player.testOutsideBoundaries():
			cb_2_player.global_position = Vector2(32, 32)

## The physics server keeps the body where it last was for one more step, where
## it would open doors and step on spikes of the new floor. As a body just made
## kinematic it starts at its new place.
func forgetOldPlace() -> void:
	var body: RID = cb_2_player.get_rid()
	PhysicsServer2D.body_set_mode(body, PhysicsServer2D.BODY_MODE_STATIC)
	PhysicsServer2D.body_set_mode(body, PhysicsServer2D.BODY_MODE_KINEMATIC)

func dead():
	get_parent().remove_child(self)
	Global.player = self

func setCameraOffset(v = 0):
	camera_2d.drag_vertical_offset = v
