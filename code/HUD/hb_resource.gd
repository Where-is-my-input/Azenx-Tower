extends PanelContainer
## A slot of the HUD: what is carried, its picture and how much it adds.

@onready var icon: TextureRect = $row/icon
@onready var lbl_name: Label = $row/words/lblName
@onready var lbl_atk: Label = $row/words/lblAtk

func setResource(called: String, strength: int, picture: Texture2D) -> void:
	lbl_name.text = called
	lbl_atk.text = "+%d" % strength
	icon.texture = picture
	icon.visible = picture != null
	# The small pictures are pixel art.
	var small: bool = picture != null && picture.get_width() <= 48
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST if small else CanvasItem.TEXTURE_FILTER_LINEAR
	visible = true
