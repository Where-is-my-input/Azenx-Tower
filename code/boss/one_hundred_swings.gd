extends Node2D

@onready var a_swings: Area2D = $aSwings

var turnsUntilAttack: int = 1
var damage: int = 1
var danger: Danger = Danger.new()

func _ready() -> void:
	Global.nextTurn.connect(nextTurn)
	add_child(danger)
	for swing: Node2D in a_swings.get_children():
		swing.marked = false
		swing.spr_swipe.modulate = Color(1, 0.45, 0.4, 0.9)
	markTiles.call_deferred()   # the boss puts it in its place after adding it

func markTiles() -> void:
	for swing: Node2D in a_swings.get_children(): danger.mark(Danger.cellOf(swing.global_position))

func nextTurn() -> void:
	turnsUntilAttack -= 1
	if turnsUntilAttack > 0: return
	danger.clear()
	for swing: Node in a_swings.get_children():
		swing.set_deferred("disabled", false)
		swing.swipe()
	var tree: SceneTree = get_tree()
	get_parent().spellFinished()
	# Long enough for the physics to see who stands in them.
	for i: int in 3: await tree.physics_frame
	queue_free()

func _on_a_swings_body_entered(body: Node2D) -> void:
	if body.is_in_group("Player"):
		body.getHit(damage)
