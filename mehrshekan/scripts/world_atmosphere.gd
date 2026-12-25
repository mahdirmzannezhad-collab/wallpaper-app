extends Node2D
class_name MehrshekanWorldAtmosphere

var _clock: float = 0.0
var world_phase: int = 0

func _ready() -> void:
	z_index = -7
	set_process(true)

func _process(delta: float) -> void:
	_clock += delta
	queue_redraw()

func set_phase(value: int) -> void:
	world_phase = clampi(value, 0, 1)
	queue_redraw()

func _draw() -> void:
	var accent := Color("#70d9d1") if world_phase == 0 else Color("#b58af4")
	var secondary := Color("#f0bf83") if world_phase == 0 else Color("#8e72c8")

	# Mist stays anchored to the scenery; only its opacity breathes.
	for band in range(3):
		for strip in range(4):
			var x := float(strip) * 1060.0 + 180.0
			var y := 430.0 + float(band) * 44.0
			var alpha := 0.028 + 0.008 * absf(sin(_clock * 0.36 + float(strip + band)))
			draw_line(Vector2(x - 150.0, y), Vector2(x + 185.0, y - 8.0), Color(accent.r, accent.g, accent.b, alpha), 30.0, true)
			draw_line(Vector2(x + 50.0, y + 12.0), Vector2(x + 285.0, y + 7.0), Color(secondary.r, secondary.g, secondary.b, alpha * 0.55), 12.0, true)

	# Dust flecks keep their authored positions and only change brightness.
	for i in range(58):
		var index := float(i)
		var x := fposmod(index * 157.3 + 61.0, 4200.0)
		var y := 105.0 + fposmod(index * 61.9 + 47.0, 470.0)
		var radius := 0.8 + fposmod(index * 0.31, 1.5)
		var alpha := 0.08 + 0.13 * absf(sin(_clock * 1.15 + index * 0.8))
		var tint := accent if i % 3 != 0 else secondary
		draw_circle(Vector2(x, y), radius, Color(tint.r, tint.g, tint.b, alpha))

	# Memory motes pulse in place instead of drifting.
	for i in range(11):
		var index := float(i)
		var x := fposmod(index * 389.0 + 170.0, 4100.0)
		var y := 205.0 + fposmod(index * 97.0 + 90.0, 330.0)
		var pulse := 2.2 + absf(sin(_clock * 1.35 + index)) * 1.8
		draw_circle(Vector2(x, y), pulse * 2.8, Color(accent.r, accent.g, accent.b, 0.028))
		draw_circle(Vector2(x, y), pulse, Color(accent.r, accent.g, accent.b, 0.26))
		draw_circle(Vector2(x, y), 1.0, Color("#f7e5c5", 0.72))
