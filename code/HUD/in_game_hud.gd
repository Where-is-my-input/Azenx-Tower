extends Control

const LBL_LOG: PackedScene = preload("res://code/HUD/lbl_log.tscn")
const LBL_ANIMATED_LOG: PackedScene = preload("res://code/HUD/lbl_animated_log.tscn")

const PICTURES: Dictionary[int, Texture2D] = {
	Global.weaponType.SWORD: preload("res://assets/sprites/items/sword.png"),
	Global.weaponType.AXE: preload("res://assets/sprites/items/axe.png"),
	Global.weaponType.FIREBALL: preload("res://assets/sprites/items/fire-scroll.png"),
	Global.weaponType.BOMB: preload("res://assets/sprites/items/16_bit_bomb3.png"),
}
## More lines than this would reach the slots below.
const LOG_LINES: int = 12

@onready var pb_hp: ProgressBar = $CanvasLayer/status/rows/hp
@onready var pb_mana: ProgressBar = $CanvasLayer/status/rows/mana
@onready var pb_xp: ProgressBar = $CanvasLayer/status/rows/xp
@onready var lbl_hp: Label = $CanvasLayer/status/rows/hp/label
@onready var lbl_mana: Label = $CanvasLayer/status/rows/mana/label
@onready var lbl_level: Label = $CanvasLayer/status/rows/heads/level
@onready var lbl_attack: Label = $CanvasLayer/status/rows/heads/attack
@onready var lbl_floor: Label = $CanvasLayer/floorPanel/floor
@onready var weapon_slot: PanelContainer = $CanvasLayer/slots/weapon
@onready var spell_slot: PanelContainer = $CanvasLayer/slots/spell
@onready var tp_teleport: TextureProgressBar = $CanvasLayer/slots/teleport/tpTeleport
@onready var lines: VBoxContainer = $CanvasLayer/log

func _ready() -> void:
	Global.updateHUD.connect(update)
	Global.updateHUDLevel.connect(updateLevel)
	Global.updateHUDxp.connect(updateXp)
	Global.updateHUDResources.connect(updateResources)
	Global.nextTurn.connect(nextTurn)
	Global.teleported.connect(teleported)
	Global.damageLog.connect(HUDlog)
	Global.manaLog.connect(timedLog)
	Global.damageAnimLog.connect(floatingLog)
	lbl_floor.text = tr("Floor %d") % Global.floor

## A line that goes with the turns.
func HUDlog(line: String) -> Label:
	var entry: Label = LBL_LOG.instantiate()
	entry.text = line
	if lines.get_child_count() >= LOG_LINES: lines.get_child(0).free()
	lines.add_child(entry)
	return entry

## A line that also goes after two seconds.
func timedLog(line: String) -> void:
	HUDlog(line).startTimer(2)

## A number that rises from where it happened, on the floor.
func floatingLog(type: Global.logType, value: String, pos: Vector2) -> void:
	var entry: Node = LBL_ANIMATED_LOG.instantiate()
	entry.get_child(0).setValues(type, value)
	get_parent().add_child(entry)
	entry.global_position = pos

func teleported() -> void:
	tp_teleport.value = 0

func nextTurn() -> void:
	tp_teleport.value += 1

func updateXp(player: Node2D) -> void:
	pb_xp.value = player.xp

func updateLevel(player: Node2D) -> void:
	lbl_level.text = tr("Level %d") % player.level
	lbl_attack.text = tr("Attack %d") % player.atk
	pb_hp.max_value = player.maxHP
	pb_mana.max_value = player.maxMana
	pb_xp.max_value = player.xpNeeded
	pb_xp.value = player.xp

func update(player: Node2D) -> void:
	pb_hp.max_value = player.maxHP
	pb_mana.max_value = player.maxMana
	pb_hp.value = player.hp
	lbl_hp.text = "%d / %d" % [player.hp, player.maxHP]
	pb_mana.value = player.mana
	lbl_mana.text = "%d / %d" % [player.mana, player.maxMana]
	tp_teleport.value = 5 - player.teleportCooldown

func updateResources(player: Node2D) -> void:
	var weapon: Node2D = player.weapon
	weapon_slot.setResource(weapon.weaponName, weapon.atk, PICTURES.get(weapon.weaponType))
	if player.spell != null:
		var spell: Node = player.spell.instantiate()
		var isBomb: bool = player.spell.resource_path == "res://code/spell/bomb.tscn"
		spell_slot.setResource(spell.spellName, spell.damage, PICTURES[Global.weaponType.BOMB if isBomb else Global.weaponType.FIREBALL])
		spell.free()
