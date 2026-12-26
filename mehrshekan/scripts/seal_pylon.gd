extends Node2D
class_name MehrshekanSealPylon

signal activated(pylon_index: int)

const SHRINE_TEXTURE: Texture2D = preload("res://assets/props/seal_shrine_sprite.jpg")

var pylon_index: int = 1
var required_phase: int = 0
var current_phase: int = 0
var active: bool = false
var _clock: float = 0.0
var _shrine: Sprite2D
var _base_y: float = -112.0

func _ready() -> void:
	z_index = 1
	_build_shrine()
	set_process(true)

func configure(number: int, phase_required: int) -> void:
	pylon_index = maxi(1, number)
	required_phase = clampi(phase_required, 0, 1)
	_refresh_appearance()
	queue_redraw()

func set_phase(value: int) -> void:
	current_phase = clampi(value, 0, 1)
	_refresh_appearance()
	queue_redraw()

func activate() -> void:
	if active:
		return
	active = true
	_refresh_appearance()
	activated.emit(pylon_index)

func _build_shrine() -> void:
	_shrine = Sprite2D.new()
	_shrine.name = "SealShrineArt"
	_shrine.texture = SHRINE_TEXTURE
	_shrine.centered = true
	_shrine.position = Vector2(0.0, _base_y)
	_shrine.scale = Vector2(0.22, 0.22)
	_shrine.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	var shader := Shader.new()
	shader.code = """
shader_type canvas_item;
void fragment() {
	vec4 texel = texture(TEXTURE, UV);
	// Remove only the vivid magenta studio background; keep the dark outline and stone.
	if (texel.r > 0.55 && texel.b > 0.16 && texel.g < 0.38
		&& texel.r - texel.g > 0.34 && texel.b - texel.g > 0.12) {
		texel.a = 0.0;
	}
	COLOR = texel;
}
"""
	var material := ShaderMaterial.new()
	material.shader = shader
	_shrine.material = material
	add_child(_shrine)
	_refresh_appearance()

func _refresh_appearance() -> void:
	if not is_instance_valid(_shrine):
		return
	var tint := Color("#ffffff")
	if not active and current_phase != required_phase:
		tint = Color(0.76, 0.80, 0.90, 1.0)
	elif active:
		tint = Color(1.0, 0.98, 0.87, 1.0)
	_shrine.modulate = tint

func _process(delta: float) -> void:
	_clock += delta
	if is_instance_valid(_shrine):
		_shrine.position.y = _base_y + sin(_clock * 1.7) * 1.8
	queue_redraw()

func _draw() -> void:
	var pulse := 0.5 + 0.5 * sin(_clock * 2.2)
	var usable := current_phase == required_phase
	var glow := Color("#75ded4") if required_phase == 0 else Color("#c39aff")
	if active:
		glow = Color("#f0c77f")
	var opacity := 0.92 if active else (0.70 if usable else 0.34)

	# Soft ground contact and restrained circular aura; the shrine itself is painted art.
	draw_circle(Vector2(0.0, 1.0), 43.0, Color(0.015, 0.02, 0.035, 0.30))
	for ring in range(3, 0, -1):
		var radius := 31.0 + float(ring) * 11.0 + pulse * 2.0
		draw_arc(Vector2(0.0, -115.0), radius, 0.0, TAU, 56,
			Color(glow.r, glow.g, glow.b, opacity * (0.08 + float(ring) * 0.025)), 2.8, true)
	draw_arc(Vector2(0.0, -115.0), 25.0, 0.0, TAU, 56,
		Color(glow.r, glow.g, glow.b, opacity * 0.68), 1.8, true)
	draw_circle(Vector2(0.0, -115.0), 4.0 + pulse * 1.8, Color("#fff4d7", opacity))
	if active:
		draw_arc(Vector2(0.0, -115.0), 56.0 + pulse * 7.0, 0.0, TAU, 64,
			Color(glow.r, glow.g, glow.b, 0.24), 2.5, true)

	var font := ThemeDB.fallback_font
	if font:
		draw_string(font, Vector2(-4.5, -226.0), str(pylon_index),
			HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color("#f5e2bd"))
