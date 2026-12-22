extends WimiNodeTestCase
## The boss keeps changing its attack, and what it throws stays in its room.

var room: Node
var boss: CharacterBody2D


func before_each() -> void:
	room = await Play.open_floor(self, 10)
	boss = room.get_node("boss/cbBoss") as CharacterBody2D
	Global.godMode = true


func after_each() -> void:
	await Play.leave(self)


func turn() -> void:
	Global.nextTurn.emit()
	await physics_frames(4)


func test_all_three_attacks_keep_coming() -> void:
	seed(7)
	var seen: Dictionary[int, int] = {}
	for i: int in 100:
		if boss.turnsStandBy == 1:
			seen[boss.nextAttack] = seen.get(boss.nextAttack, 0) + 1
		await turn()
	check_eq(seen.size(), 3, "rain, bombs and swings are all seen in 100 turns: %s" % seen)
	for attack: int in seen:
		check_gt(seen[attack], 3, "attack %d comes back" % attack)


func test_bombs_stay_in_the_room_and_are_cleared() -> void:
	var outside: int = get_tree().root.get_child_count()
	boss.nextAttack = 1
	boss.turnsStandBy = 1
	await turn()
	check_eq(get_tree().root.get_child_count(), outside, "nothing lands outside the room")
	check_gt(bombs().size(), 0, "the bombs are in the room")
	for bomb: Node in bombs():
		bomb.set_meta("first", true)
	for i: int in 3:
		boss.turnsStandBy = 9   # no new attack while these go off
		await turn()
	await wait_until(func() -> bool: return bombs().is_empty(), 5.0)
	check_eq(bombs().size(), 0, "exploded bombs are gone")


func bombs() -> Array[Node]:
	return room.get_children().filter(func(node: Node) -> bool: return node.scene_file_path.ends_with("spell/bomb.tscn"))


func test_the_boss_grows_with_the_floors() -> void:
	var last: Array = []
	for number: int in [10, 20, 30, 50]:
		await Play.leave(self)
		room = await Play.open_floor(self, number)
		boss = room.get_node("boss/cbBoss") as CharacterBody2D
		check_eq([boss.pb_hp.max_value, boss.pb_hp.value], [float(boss.hp), float(boss.hp)], "a full bar on floor %d" % number)
		var now: Array = [boss.atk, boss.hp, boss.xp]
		if number == 10:
			check_eq(now, [5, 50, 50], "the Arcade boss is as it was")
		else:
			for i: int in 3: check_gt(now[i], last[i], "%s on floor %d after %s" % [now, number, last])
		last = now
	boss.nextAttack = 0
	boss.turnsStandBy = 1
	Global.nextTurn.emit()
	var thrown: Array[Node] = room.get_node("boss").get_children().filter(func(node: Node) -> bool: return node.scene_file_path.ends_with("enemy_spell.tscn"))
	check_gt(thrown.size(), 0, "fire rains")
	for fire: Node in thrown: check_eq(fire.damage, boss.atk, "and hits as hard as the boss")
