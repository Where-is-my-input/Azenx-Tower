extends Control

func _input(event: InputEvent) -> void:
	# Handled here, so the menu underneath doesn't get the same press.
	var clicked: bool = event is InputEventMouseButton && event.is_pressed()
	if clicked || event.is_action_pressed("ui_cancel") || event.is_action_pressed("ui_accept"):
		accept_event()
		queue_free()
