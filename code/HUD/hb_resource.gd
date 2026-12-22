extends HBoxContainer

@onready var lbl_name: Label = $lblName
@onready var lbl_atk: Label = $lblAtk

func setResource(called: String, strength: int) -> void:
	lbl_name.text = called
	lbl_atk.text = str(strength)
