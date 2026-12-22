extends Node2D

const AXE: PackedScene = preload("res://code/weapon/axe.tscn")
const SWORD: PackedScene = preload("res://code/weapon/sword.tscn")

@export var itemType: Global.weaponType = Global.weaponType.AXE
@export var SPELL: PackedScene
@export var BOMB: PackedScene

@onready var as_item: AnimatedSprite2D = $asItem

var weaponName: String = "Axe"
## The player standing on it.
var player: Node2D = null

func _ready() -> void:
	match itemType:
		Global.weaponType.SWORD:
			as_item.play("sword")
			weaponName = "Sword"
		Global.weaponType.FIREBALL:
			as_item.play("fireball")
			weaponName = "Fireball"
		Global.weaponType.BOMB:
			as_item.play("bomb")
			weaponName = "Bomb"

func _on_a_item_body_entered(body: Node2D) -> void:
	if body.is_in_group("Player"):
		Global.manaLog.emit(tr("Press %s to pick up the %s") % [Settings.prompt("collect"), tr(weaponName)])
		player = body
		body.collectItem.connect(collect)

func _on_a_item_body_exited(body: Node2D) -> void:
	if body.is_in_group("Player"):
		body.collectItem.disconnect(collect)
		player = null

func collect() -> void:
	match itemType:
		Global.weaponType.AXE:
			player.equipWeapon(AXE.instantiate())
		Global.weaponType.FIREBALL:
			player.equipSpell(SPELL)
		Global.weaponType.BOMB:
			player.equipSpell(BOMB)
		_:
			player.equipWeapon(SWORD.instantiate())
	queue_free()
