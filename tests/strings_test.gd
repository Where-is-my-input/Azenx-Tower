extends WimiNodeTestCase
## Everything the player reads can be translated.

const Strings: GDScript = preload("res://tools/strings.gd")
const LANGUAGE: String = "eo"

var translation: Translation


## A language that only puts every text in brackets.
func before_each() -> void:
	translation = Translation.new()
	translation.locale = LANGUAGE
	var texts: Array[String] = Strings.collect()
	for text: String in texts:
		translation.add_message(text, "[%s]" % text)
	TranslationServer.add_translation(translation)
	TranslationServer.set_locale(LANGUAGE)


func after_each() -> void:
	await Play.leave(self)
	TranslationServer.remove_translation(translation)
	TranslationServer.set_locale("en")


func test_the_list_is_up_to_date() -> void:
	var texts: Array[String] = Strings.collect()
	check_gt(texts.size(), 40, "the texts are found")
	var listed: String = FileAccess.get_file_as_string(Strings.POT).replace("\r", "")
	check(listed == Strings.pot(), "translations/azenx.pot is out of date: run tools/strings.gd")


func test_what_the_game_says_is_translated() -> void:
	await Play.open_floor(self, 9)
	var said: Array[String] = []
	var hear: Callable = func(line: String) -> void: said.append(line)
	Global.damageLog.connect(hear)
	Global.manaLog.connect(hear)
	var body: CharacterBody2D = Play.body()
	body.hp = 20
	body.getHit(3)
	body.heal(2)
	body.getXP(100)
	body.mana = 0
	body.regenMana(1)
	body.useMana(1)
	body.spell = load("res://code/spell/spell.tscn")
	body.cast()
	body.teleport()
	body.mana = body.maxMana
	body.teleportCooldown = 3
	body.teleport()
	var enemy: Node = (load("res://code/enemy/goblin.tscn") as PackedScene).instantiate()
	add_child(enemy)
	enemy.get_child(0).getHit(1)
	Global.damageLog.disconnect(hear)
	Global.manaLog.disconnect(hear)
	check_gt(said.size(), 10, "it said something: %s" % [said])
	for line: String in said:
		check(line.begins_with("["), "\"%s\" is translated" % line)
	check(said.any(func(line: String) -> bool: return line.contains("[Goblin]")), "names too")
