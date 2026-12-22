extends Control

const LBL_LOG: PackedScene = preload("res://code/HUD/lbl_log.tscn")
const LBL_ANIMATED_LOG: PackedScene = preload("res://code/HUD/lbl_animated_log.tscn")

@onready var progress_bar: ProgressBar = $CanvasLayer/topHUD/ProgressBar
@onready var lbl_hp: Label = $CanvasLayer/topHUD/ProgressBar/lblHP
@onready var pb_mana: ProgressBar = $CanvasLayer/topHUD/pbMana
@onready var lbl_mana: Label = $CanvasLayer/topHUD/pbMana/lblMana
@onready var lbl_floor_number: Label = $CanvasLayer/downHUD/lblFloorNumber
@onready var tp_teleport: TextureProgressBar = $CanvasLayer/downRightHUD/tpTeleport
@onready var pb_xp: ProgressBar = $CanvasLayer/topLeftHUD/pbXP
@onready var lbl_current_atk: Label = $CanvasLayer/topLeftHUD/HBoxContainer/lblCurrentAtk
@onready var lbl_current_lvl: Label = $CanvasLayer/topLeftHUD/hbLevel/lblCurrentLvl
@onready var hb_weapon: HBoxContainer = $CanvasLayer/topLeftHUD/hbWeapon
@onready var hb_spell: HBoxContainer = $CanvasLayer/topLeftHUD/hbSpell
@onready var top_right_hud: VBoxContainer = $CanvasLayer/topRightHUD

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
	lbl_floor_number.text = str(Global.floor)

## A line that goes with the turns.
func HUDlog(line: String) -> Label:
	var entry: Label = LBL_LOG.instantiate()
	entry.text = line
	top_right_hud.add_child(entry)
	return entry

## A line that also goes after two seconds.
func timedLog(line: String) -> void:
	if top_right_hud.get_child_count() > 25: return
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
	lbl_current_lvl.text = str(player.level)
	lbl_current_atk.text = str(player.atk)
	progress_bar.max_value = player.maxHP
	pb_mana.max_value = player.maxMana
	pb_xp.max_value = player.xpNeeded
	pb_xp.value = player.xp

func update(player: Node2D) -> void:
	progress_bar.value = player.hp
	lbl_hp.text = str(player.hp)
	pb_mana.value = player.mana
	lbl_mana.text = str(player.mana)
	tp_teleport.value = 5 - player.teleportCooldown

func updateResources(player: Node2D) -> void:
	hb_weapon.setResource(player.weapon.weaponName, player.weapon.atk)
	if player.spell != null:
		var spell: Node = player.spell.instantiate()
		hb_spell.setResource(spell.spellName, spell.damage)
		spell.free()
