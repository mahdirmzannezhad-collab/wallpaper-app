extends Node2D
class_name MehrshekanSealPylon

signal activated(pylon_index: int)

var pylon_index: int = 1
var required_phase: int = 0
var current_phase: int = 0
var active: bool = false
var _clock: float = 0.0

func configure(number: int, phase_required: int) -> void:
	pylon_index = maxi(1, number)
	required_phase = clampi(phase_required, 0, 1)
	queue_redraw()

func set_phase(value: int) -> void:
	current_phase = clampi(value, 0, 1)
	queue_redraw()

func activate() -> void:
	if active:
		return
	active = true
	queue_redraw()
	activated.emit(pylon_index)

func _process(delta: float) -> void:
	_clock += delta
	if not active:
		queue_redraw()

func _draw() -> void:
	var pulse := 0.5 + 0.5 * sin(_clock * 2.2)
	var usable := current_phase == required_phase
	var glow := Color("#75ded4") if required_phase == 0 else Color("#c39aff")
	if active:
		glow = Color("#f0c77f")
	var opacity := 0.92 if active else (0.82 if usable else 0.34)

	draw_circle(Vector2(0, 5), 39.0, Color(0.015, 0.02, 0.035, 0.50))
	draw_colored_polygon(PackedVector2Array([
		Vector2(-43, 0), Vector2(-35, -15), Vector2(35, -15),
		Vector2(43, 0), Vector2(32, 10), Vector2(-32, 10)
	]), Color("#3a3337"))
	draw_colored_polygon(PackedVector2Array([
		Vector2(-30, -14), Vector2(-25, -142), Vector2(-15, -162),
		Vector2(15, -162), Vector2(25, -142), Vector2(30, -14)
	]), Color("#5c5050") if not active else Color("#74604c"))
	draw_colored_polygon(PackedVector2Array([
		Vector2(-22, -24), Vector2(-18, -135), Vector2(-10, -151),
		Vector2(10, -151), Vector2(18, -135), Vector2(22, -24)
	]), Color("#252a33"))
	draw_line(Vector2(-25, -139), Vector2(25, -139), Color("#a98a60", 0.8), 3.0)
	draw_line(Vector2(-22, -25), Vector2(-17, -134), Color("#b79a70", 0.55), 2.0)
	draw_line(Vector2(22, -25), Vector2(17, -134), Color("#b79a70", 0.55), 2.0)

	var centre := Vector2(0, -91)
	for ring in range(3, 0, -1):
		var radius := 18.0 + float(ring) * 8.0 + pulse * 2.0
		draw_arc(centre, radius, 0.0, TAU, 48, Color(glow.r, glow.g, glow.b, opacity * (0.10 + float(ring) * 0.035)), 5.0, true)
	draw_arc(centre, 26.0, 0.0, TAU, 48, Color(glow.r, glow.g, glow.b, opacity), 3.5, true)
	draw_colored_polygon(PackedVector2Array([
		centre + Vector2(0, -18), centre + Vector2(13, 0),
		centre + Vector2(0, 18), centre + Vector2(-13, 0)
	]), Color(glow.r, glow.g, glow.b, opacity * (0.72 if active else 0.38 + pulse * 0.18)))
	draw_circle(centre, 4.5 + pulse * 1.8, Color("#fff2d2", opacity))
	for rune in range(7):
		var angle := TAU * float(rune) / 7.0 - PI * 0.5
		var point := centre + Vector2(cos(angle), sin(angle)) * 39.0
		draw_line(point, point + Vector2(cos(angle), sin(angle)) * 7.0, Color(glow.r, glow.g, glow.b, opacity * 0.8), 2.2, true)
		draw_circle(point, 2.4, Color("#f2d6a6", opacity * 0.8))

	draw_colored_polygon(PackedVector2Array([
		Vector2(-19, -163), Vector2(-12, -176), Vector2(12, -176),
		Vector2(19, -163), Vector2(0, -154)
	]), Color("#8b735d"))
	var font := ThemeDB.fallback_font
	if font:
		draw_string(font, Vector2(-5, -181), str(pylon_index), HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color("#f5e2bd"))
	if active:
		draw_arc(Vector2(0, -89), 52.0 + pulse * 8.0, 0.0, TAU, 56, Color(glow.r, glow.g, glow.b, 0.28), 3.0, true)
