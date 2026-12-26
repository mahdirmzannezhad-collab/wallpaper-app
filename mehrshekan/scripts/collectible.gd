extends Area2D
class_name MehrshekanMemoryShard

signal collected

const BLOSSOM_TEXTURE: Texture2D = preload("res://assets/collectibles/memory_blossom_sprite.jpg")

var phase: int = 0
var pulse: float = 0.0
var collecting: bool = false
var collect_clock: float = 0.0
var _blossom: Sprite2D
var _base_scale := Vector2(0.135, 0.135)
var _base_position := Vector2.ZERO

func _ready() -> void:
	collision_layer = 0
	collision_mask = 1
	var shape_node := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = 38.0
	shape_node.shape = shape
	add_child(shape_node)
	body_entered.connect(_on_body_entered)
	_build_blossom()

func _build_blossom() -> void:
	_blossom = Sprite2D.new()
	_blossom.name = "MemoryBloom"
	_blossom.texture = BLOSSOM_TEXTURE
	_blossom.centered = true
	_blossom.scale = _base_scale
	_blossom.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	var shader := Shader.new()
	shader.code = """
shader_type canvas_item;
void fragment() {
	vec4 texel = texture(TEXTURE, UV);
	float chroma = max(texel.r, texel.b) - texel.g;
	// The artwork has a deep magenta patterned backdrop. Remove that hue, not the cyan petals or gold heart.
	if (texel.r > 0.32 && texel.b > 0.10 && chroma > 0.16
		&& texel.r > texel.g * 1.28 && texel.b > texel.g * 1.12) {
		texel.a = 0.0;
	}
	COLOR = texel;
}
"""
	var material := ShaderMaterial.new()
	material.shader = shader
	_blossom.material = material
	add_child(_blossom)

func _process(delta: float) -> void:
	pulse += delta * 2.2
	if collecting:
		collect_clock = minf(0.34, collect_clock + delta)
		var progress := collect_clock / 0.34
		_blossom.scale = _base_scale * (1.0 + progress * 0.75)
		_blossom.modulate.a = 1.0 - progress
		rotation = progress * 0.5
		if collect_clock >= 0.34:
			queue_free()
	else:
		_blossom.position.y = sin(pulse * 0.72) * 5.0
		_blossom.rotation = sin(pulse * 0.42) * 0.035
		_blossom.scale = _base_scale * (1.0 + sin(pulse) * 0.025)
	queue_redraw()

func _on_body_entered(body: Node2D) -> void:
	if body is MehrshekanPlayer and not collecting:
		collecting = true
		set_deferred("monitoring", false)
		collected.emit()

func _draw() -> void:
	var tint := Color("#70dcd6") if phase == 0 else Color("#bd8bff")
	if collecting:
		tint = tint.lightened(0.25)
	var breathe := 0.5 + 0.5 * sin(pulse)
	for ring in range(3, 0, -1):
		var radius := 24.0 + float(ring) * 9.0 + breathe * 2.0
		draw_arc(Vector2.ZERO, radius, 0.0, TAU, 48,
			Color(tint.r, tint.g, tint.b, 0.035 + float(ring) * 0.012), 2.0, true)
	draw_circle(Vector2.ZERO, 3.0 + breathe * 1.2, Color("#fff4d7", 0.62))
	if collecting:
		for spark in range(10):
			var angle := TAU * float(spark) / 10.0
			var radius := 34.0 + collect_clock * 100.0
			var point := Vector2(cos(angle), sin(angle)) * radius
			draw_circle(point, 2.0, Color("#fff0ce", 0.85 * (1.0 - collect_clock / 0.34)))
