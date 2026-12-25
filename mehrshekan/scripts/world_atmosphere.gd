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

	# Slow, screen-independent mist ribbons create depth behind the platforms.
	for band in range(3):
		for strip in range(4):
			var x := fposmod(float(strip) * 1190.0 + _clock * (7.0 + float(band) * 4.0), 4300.0)
			var y := 435.0 + float(band) * 43.0 + sin(_clock * 0.42 + float(strip) * 1.8) * 17.0
			var alpha := 0.035 + 0.012 * absf(sin(_clock * 0.55 + float(strip + band)))
			draw_line(Vector2(x - 95.0, y), Vector2(x + 260.0, y - 15.0), Color(accent.r, accent.g, accent.b, alpha), 26.0, true)
			draw_line(Vector2(x + 75.0, y + 13.0), Vector2(x + 340.0, y + 4.0), Color(secondary.r, secondary.g, secondary.b, alpha * 0.6), 12.0, true)

	# Floating dust motes drift at different speeds and heights.
	for i in range(84):
		var index := float(i)
		var speed := 5.0 + float(i % 6) * 2.8
		var x := fposmod(index * 157.3 + _clock * speed, 4300.0)
		var y := 105.0 + fposmod(index * 61.9 + sin(_clock * 0.72 + index) * 34.0, 470.0)
		var radius := 0.9 + fposmod(index * 0.31, 2.0)
		var alpha := 0.10 + 0.22 * absf(sin(_clock * 1.3 + index * 0.8))
		var tint := accent if i % 3 != 0 else secondary
		draw_circle(Vector2(x, y), radius, Color(tint.r, tint.g, tint.b, alpha))

	# A few larger memory motes pulse softly around the ruins.
	for i in range(11):
		var index := float(i)
		var x := fposmod(index * 389.0 + _clock * (8.0 + index), 4300.0)
		var y := 210.0 + fposmod(index * 97.0 + sin(_clock * 0.5 + index) * 28.0, 330.0)
		var pulse := 2.4 + absf(sin(_clock * 1.7 + index)) * 2.0
		draw_circle(Vector2(x, y), pulse * 2.8, Color(accent.r, accent.g, accent.b, 0.035))
		draw_circle(Vector2(x, y), pulse, Color(accent.r, accent.g, accent.b, 0.32))
		draw_circle(Vector2(x, y), 1.0, Color("#f7e5c5", 0.75))
