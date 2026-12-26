extends Node2D
class_name MehrshekanCinematicBackdrop

const AZARKUH_BACKGROUND: Texture2D = preload("res://assets/backgrounds/azarkuh_ruins_07.jpg")

func _ready() -> void:
	var backdrop := Sprite2D.new()
	backdrop.name = "PaintedCinematicBackdrop"
	backdrop.texture = AZARKUH_BACKGROUND
	backdrop.position = Vector2(640.0, 360.0)
	backdrop.scale = Vector2(1280.0 / 1360.0, 720.0 / 768.0)
	backdrop.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(backdrop)
	var vignette := ColorRect.new()
	vignette.name = "CinematicVignette"
	vignette.position = Vector2.ZERO
	vignette.size = Vector2(1280.0, 720.0)
	vignette.color = Color(0.012, 0.025, 0.045, 0.28)
	add_child(vignette)
