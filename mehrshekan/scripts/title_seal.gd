extends Node2D
class_name MehrshekanTitleSeal

var _clock: float = 0.0

func _process(delta: float) -> void:
	_clock += delta
	queue_redraw()

func _draw() -> void:
	var center := Vector2.ZERO
	var glow := 0.10 + absf(sin(_clock * 1.5)) * 0.06
	for radius in [62.0, 55.0, 42.0]:
		draw_arc(center, radius, 0, TAU, 72, Color(0.28, 0.79, 0.79, glow + 0.08), 2.0, true)
	draw_arc(center, 49, 0, TAU, 72, Color("#d5a96b"), 2.0, true)
	var points := PackedVector2Array()
	for i in range(14):
		var angle := -PI / 2.0 + TAU * float(i) / 14.0 + sin(_clock * 0.28) * 0.035
		var radius := 36.0 if i % 2 == 0 else 19.0
		points.append(Vector2(cos(angle), sin(angle)) * radius)
	draw_colored_polygon(points, Color(0.10, 0.27, 0.35, 0.82))
	draw_polyline(points + PackedVector2Array([points[0]]), Color("#d5a96b"), 2.2, true)
	draw_colored_polygon(PackedVector2Array([
		Vector2(0, -27), Vector2(10, -9), Vector2(0, 9), Vector2(-10, -9)
	]), Color("#6ce0df"))
	draw_circle(center, 5.0, Color("#f2d7a6"))
	for i in range(7):
		var angle := TAU * float(i) / 7.0 - _clock * 0.12
		var point := Vector2(cos(angle), sin(angle)) * 50.0
		draw_circle(point, 3.2, Color("#e4b878"))
		draw_circle(point, 1.4, Color("#75dddd"))
