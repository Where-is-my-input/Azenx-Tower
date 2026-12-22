extends Control

func _input(event: InputEvent) -> void:
	# Handled here, so the menu underneath doesn't get the same press.
	if event.is_action_pressed("ui_cancel") || event.is_action_pressed("ui_accept"):
		accept_event()
		queue_free()
