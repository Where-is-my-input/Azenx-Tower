extends Node2D

var used: bool = false

func _on_a_2d_exit_body_entered(body: Node2D) -> void:
	if body.is_in_group("Player") && !used:
		used = true
		# Not during the collision itself: nothing may leave the tree there.
		climb.call_deferred(body)

func climb(body: Node2D) -> void:
	if body.hp <= 0 || !body.is_inside_tree(): return
	body.leaveFloor()
	Global.floor += 1
	Global.changeFloor()
