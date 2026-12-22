extends WimiNodeTestCase
## The HUD says what is true and keeps inside the window.

const SWORD: PackedScene = preload("res://code/weapon/sword.tscn")
const BOMB: PackedScene = preload("res://code/spell/bomb.tscn")

var scene: Node
var hud: Control


func before_each() -> void:
	scene = await Play.open_floor(self, 1)
	hud = scene.get_node("in_game_HUD") as Control


func after_each() -> void:
	await Play.leave(self)


func panels() -> Array[Control]:
	var all: Array[Control] = []
	for node: Node in hud.get_node("CanvasLayer").get_children():
		if (node as Control).visible: all.append(node as Control)
	return all


func test_it_shows_the_climber() -> void:
	var body: CharacterBody2D = Play.body()
	body.getHit(4)
	check_eq(hud.lbl_hp.text, "%d / %d" % [body.hp, body.maxHP], "health")
	check_eq(int(hud.pb_hp.value), body.hp, "and its bar")
	check_eq(hud.lbl_mana.text, "%d / %d" % [body.mana, body.maxMana], "mana")
	check(hud.weapon_slot.visible and not hud.weapon_slot.icon.visible, "bare hands have no picture")
	check(not hud.spell_slot.visible, "no spell, no slot")
	body.equipSpell(BOMB)
	check(hud.spell_slot.visible, "a spell gets one")
	check_eq(hud.spell_slot.icon.texture.resource_path, "res://assets/sprites/items/16_bit_bomb3.png", "with its picture")


func test_everything_fits_and_nothing_overlaps() -> void:
	var body: CharacterBody2D = Play.body()
	body.equipWeapon(SWORD.instantiate())
	body.equipSpell(BOMB)
	body.weapon.weaponName = "Legendary Sword"
	body.weapon.atk = 99999
	body.maxHP = 99999
	body.hp = 99999
	Global.updateHUD.emit(body)
	Global.updateHUDResources.emit(body)
	for i: int in 40: Global.damageLog.emit("Cecilia was hit for %d damage" % (99999 - i))
	await settle()
	check_eq(hud.lines.get_child_count(), hud.LOG_LINES, "old lines make room")
	var window: Rect2 = hud.get_viewport_rect()
	var all: Array[Control] = panels()
	for panel: Control in all:
		check(window.grow(-8).encloses(panel.get_global_rect()), "%s is inside: %s" % [panel.name, panel.get_global_rect()])
		for other: Control in all:
			if other != panel: check(not panel.get_global_rect().intersects(other.get_global_rect()), "%s is clear of %s" % [panel.name, other.name])


func test_the_screens_fit_the_window() -> void:
	for path: String in ["main_menu", "credits", "you_win", "game_over"]:
		var screen: Control = (load("res://code/HUD/%s.tscn" % path) as PackedScene).instantiate()
		add_child(screen)
		await settle()
		var window: Rect2 = screen.get_viewport_rect()
		for node: Node in screen.find_children("*", "Control", true, false):
			if node is Label or node is Button or node is LineEdit or node is PanelContainer:
				check(window.encloses((node as Control).get_global_rect()), "%s: %s is inside" % [path, node.name])
		screen.queue_free()
		await settle()
