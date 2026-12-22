extends WimiNodeTestCase
## The game can be played on a pad alone, paused, left and taken up again.

const MENU: String = "res://code/HUD/main_menu.tscn"
const ACTIONS: Array[String] = ["up", "down", "left", "right", "attack", "teleport", "spell", "collect",
		"tpRangeUp", "tpRangeDown", "pause", "ui_accept", "ui_cancel"]


func before_each() -> void:
	Settings.device.focus_override = 1
	Settings.device.use_pad(false)
	Global.seed = "azenx"


func after_each() -> void:
	get_tree().paused = false
	await Play.leave(self)
	if get_tree().current_scene != null:
		get_tree().current_scene.queue_free()
		get_tree().current_scene = null
		await settle()
	Settings.device.reset()


func send(event: InputEvent) -> void:
	for down: bool in [true, false]:
		var one: InputEvent = event.duplicate()
		one.set("pressed", down)
		Input.parse_input_event(one)
		Input.flush_buffered_events()
		await frames(2)


func pad(button: JoyButton) -> void:
	var event: InputEventJoypadButton = InputEventJoypadButton.new()
	event.button_index = button
	await send(event)


func key(code: Key) -> void:
	var event: InputEventKey = InputEventKey.new()
	event.keycode = code
	event.physical_keycode = code
	event.unicode = code if code < 128 else 0
	await send(event)


func scene() -> String:
	return get_tree().current_scene.scene_file_path.get_file() if get_tree().current_scene != null else ""


func open_menu() -> void:
	get_tree().change_scene_to_file(MENU)
	await wait_until(func() -> bool: return scene() == "main_menu.tscn", 3.0)
	await settle()


func start_arcade() -> void:
	await open_menu()
	await pad(JOY_BUTTON_A)
	await wait_until(func() -> bool: return scene() == "floor.tscn", 3.0)
	await settle()
	Global.godMode = true


func test_every_action_has_a_pad_button() -> void:
	for action: String in ACTIONS:
		var on_pad: bool = InputMap.action_get_events(action).any(func(event: InputEvent) -> bool:
			return event is InputEventJoypadButton)
		check(on_pad, "%s is on the pad" % action)
	var taken: Dictionary[int, String] = {}
	for action: String in ACTIONS.slice(0, 11):
		for event: InputEvent in InputMap.action_get_events(action):
			if event is InputEventJoypadButton:
				var button: int = (event as InputEventJoypadButton).button_index
				check(not taken.has(button), "%s has a button of its own, not %s's" % [action, taken.get(button, "")])
				taken[button] = action


func test_a_stick_walks_in_four_directions() -> void:
	var body: Script = load("res://code/player/cb_2_player.gd")
	check_eq(body.steer(0.8, 0.3), Vector2(1, 0), "mostly right is right")
	check_eq(body.steer(-0.2, -0.6), Vector2(0, -1), "mostly up is up")
	check_eq(body.steer(0.0, 0.0), Vector2.ZERO, "at rest is still")
	check_eq(body.steer(1.0, -1.0), Vector2(1, -1), "two keys still aim diagonally")


func test_a_run_on_the_pad() -> void:
	await start_arcade()
	check_eq(scene(), "floor.tscn", "A starts Arcade")
	var body: CharacterBody2D = Play.body()
	var turns: Array[int] = [0]
	Global.nextTurn.connect(func() -> void: turns[0] += 1)
	await wait_until(func() -> bool: return not body.blockMovement, 2.0)
	await pad(JOY_BUTTON_A)
	check(await wait_until(func() -> bool: return turns[0] > 0, 2.0), "A attacks, which is a turn")
	body.equipSpell(load("res://code/spell/spell.tscn"))
	await wait_until(func() -> bool: return not body.blockMovement, 2.0)
	var mana: int = body.mana
	await pad(JOY_BUTTON_X)
	check_lt(body.mana, mana, "X casts")
	await pad(JOY_BUTTON_RIGHT_SHOULDER)
	check_eq(body.teleportRange, 3, "RB teleports further")
	await pad(JOY_BUTTON_LEFT_SHOULDER)
	check_eq(body.teleportRange, 2, "LB teleports nearer")


func test_prompts_name_the_device_in_use() -> void:
	await key(KEY_V)
	check_eq(Settings.prompt("collect"), "V", "a key for the keyboard")
	await pad(JOY_BUTTON_DPAD_UP)
	check(Settings.prompt("collect").begins_with("Y"), "a button for the pad")


func test_pause_and_leave() -> void:
	await start_arcade()
	await pad(JOY_BUTTON_START)
	check(get_tree().paused, "Start pauses")
	var time: float = Global.runtime
	await wait_until(func() -> bool: return false, 0.2)
	check_eq(Global.runtime, time, "the run timer waits")
	await pad(JOY_BUTTON_B)
	check(not get_tree().paused, "B goes on")
	await key(KEY_ESCAPE)
	check(get_tree().paused, "Esc pauses")
	await pad(JOY_BUTTON_DPAD_DOWN)
	await pad(JOY_BUTTON_A)
	var pause_menu: Node = get_tree().current_scene.get_node("in_game_HUD/pause_menu")
	check(pause_menu.options != null, "the options open over the floor")
	await pad(JOY_BUTTON_B)
	check(pause_menu.options == null and get_tree().paused, "and close back to the pause")
	await pad(JOY_BUTTON_DPAD_DOWN)
	await pad(JOY_BUTTON_A)
	check(await wait_until(func() -> bool: return scene() == "main_menu.tscn", 3.0), "Main Menu leaves the run")
	check(not get_tree().paused, "nothing stays paused")
	await pad(JOY_BUTTON_A)
	check(await wait_until(func() -> bool: return scene() == "floor.tscn", 3.0), "and a new run starts")


func test_the_seed_box_lets_go() -> void:
	await open_menu()
	var box: LineEdit = get_tree().current_scene.txt_seed
	for i: int in 4: await key(KEY_DOWN)
	check(box.has_focus(), "down reaches the seed")
	await key(KEY_ENTER)
	check_eq(Global.seed, "azenx", "Enter leaves the seed alone")
	await key(KEY_UP)
	check(not box.has_focus(), "up leaves the box")


func test_credits_close_on_the_pad() -> void:
	await open_menu()
	await pad(JOY_BUTTON_DPAD_DOWN)
	await pad(JOY_BUTTON_DPAD_DOWN)
	await pad(JOY_BUTTON_A)
	check(get_tree().current_scene.has_node("credits"), "A opens the credits")
	await pad(JOY_BUTTON_A)
	check(not get_tree().current_scene.has_node("credits"), "A closes them, and doesn't open them again")


func test_doors_lead_one_floor_up() -> void:
	await start_arcade()
	for number: int in [1, 2]:
		var body: CharacterBody2D = Play.body()
		await wait_until(func() -> bool: return not body.blockMovement, 2.0)
		var here: Node = get_tree().current_scene
		var left: int = here.get_instance_id()
		var door: Node2D = null
		for node: Node in here.find_children("*", "Node2D", true, false):
			if node.scene_file_path.ends_with("floor_exit.tscn"): door = node as Node2D
		if door == null:
			fail("floor %d has a door" % (number - 1))
			return
		body.global_position = door.global_position
		check(await wait_until(func() -> bool: return get_tree().current_scene != null and get_tree().current_scene.get_instance_id() != left, 3.0), "the door opens")
		await physics_frames(6)
		check_eq(Global.floor, number, "one floor up, not two")
		check(Global.player.is_inside_tree(), "with the player")


## Picking a weapon up in the middle of a swing took away the weapon the turn
## was waiting for, and the player never moved again.
func test_no_pick_up_in_the_middle_of_a_swing() -> void:
	await start_arcade()
	var body: CharacterBody2D = Play.body()
	await wait_until(func() -> bool: return not body.blockMovement, 2.0)
	var picked: Array[int] = [0]
	body.collectItem.connect(func() -> void: picked[0] += 1)
	await pad(JOY_BUTTON_A)
	check(body.blockMovement, "the swing is on")
	await pad(JOY_BUTTON_Y)
	check_eq(picked[0], 0, "nothing is picked up yet")
	check(await wait_until(func() -> bool: return not body.blockMovement, 2.0), "the turn comes back")
	await pad(JOY_BUTTON_Y)
	check_eq(picked[0], 1, "and then it is")


func test_any_seed_can_be_typed() -> void:
	await open_menu()
	var box: LineEdit = get_tree().current_scene.txt_seed
	box.grab_focus()
	box.edit()
	box.select_all()
	for letter: Key in [KEY_A, KEY_Z, KEY_X, KEY_E, KEY_N, KEY_C, KEY_BACKSPACE]:
		await key(letter)
	check_eq(Global.seed, "AZXEN", "X and Backspace included")
