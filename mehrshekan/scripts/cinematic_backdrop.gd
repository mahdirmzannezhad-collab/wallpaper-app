extends Node2D
class_name MehrshekanCinematicBackdrop

const AZARKUH_BACKGROUND: Texture2D = preload("res://assets/backgrounds/azarkuh_hq.jpg")

func _ready() -> void:
	var backdrop := Sprite2D.new()
	backdrop.name = "PaintedCinematicBackdrop"
	backdrop.texture = AZARKUH_BACKGROUND
	var viewport_size := get_viewport_rect().size
	backdrop.position = viewport_size * 0.5
	var fit_scale := maxf(viewport_size.x / float(AZARKUH_BACKGROUND.get_width()), viewport_size.y / float(AZARKUH_BACKGROUND.get_height()))
	backdrop.scale = Vector2.ONE * fit_scale
	backdrop.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	add_child(backdrop)
	var vignette := ColorRect.new()
	vignette.name = "CinematicVignette"
	vignette.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	vignette.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vignette.color = Color(0.012, 0.025, 0.045, 0.28)
	add_child(vignette)
