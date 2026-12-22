extends WimiSettings
## The player's options: volumes, window and controls, kept between sessions.
## It also knows the device in use, so prompts name the right button.

var device: WimiInputDevice = WimiInputDevice.new()

func _init() -> void:
	audio_buses = ["Master", "bgm", "sfx", "va"]
	audio_bus_labels = {"Master": "Master", "bgm": "Music", "sfx": "Sound effects", "va": "Voices"}
	bindable_groups = [
		{"title": "Movement", "actions": [["up", "Up"], ["down", "Down"], ["left", "Left"], ["right", "Right"]]},
		{"title": "Actions", "actions": [
			["attack", "Attack"], ["spell", "Cast the spell"], ["collect", "Pick up"],
			["teleport", "Teleport"], ["tpRangeDown", "Teleport further"], ["tpRangeUp", "Teleport nearer"],
			["pause", "Pause"],
		]},
	]
	isolate_script_runs = true
	process_mode = Node.PROCESS_MODE_ALWAYS

func _input(event: InputEvent) -> void:
	device.note(event)

## The first input of an action on the device in use: "V", or "Y" on a pad.
func prompt(action: String) -> String:
	var slot: WimiInputEvents.Slot = WimiInputEvents.Slot.PAD if device.pad else WimiInputEvents.Slot.KEYBOARD
	var bound: Array = get_bindings(action, slot)
	if bound.is_empty(): return binding_label(action, slot)
	return WimiInputEvents.label(bound[0], WimiInputEvents.connected_pad_style())
