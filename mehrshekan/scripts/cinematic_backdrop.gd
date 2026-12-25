extends Node2D
class_name MehrshekanCinematicBackdrop

var _clock: float = 0.0

func _process(delta: float) -> void:
	_clock += delta
	queue_redraw()

func _draw() -> void:
	_draw_sky()
	_draw_moon_and_stars()
	_draw_mountain_layers()
	_draw_citadel()
	_draw_arch_and_columns()
	_draw_foreground()
	_draw_particles()
	_draw_ornaments()

func _draw_sky() -> void:
	var top := Color("#081426")
	var middle := Color("#1c2d48")
	var lower := Color("#57364a")
	for i in range(60):
		var t := float(i) / 59.0
		var color := top.lerp(middle, minf(t * 1.9, 1.0))
		if t > 0.52:
			color = middle.lerp(lower, (t - 0.52) / 0.48)
		draw_rect(Rect2(0, i * 12.0, 1280, 13), color)
	draw_rect(Rect2(0, 0, 1280, 3), Color("#b18a58"))
	draw_rect(Rect2(0, 460, 1280, 260), Color(0.025, 0.035, 0.06, 0.38))

func _draw_moon_and_stars() -> void:
	var moon_center := Vector2(845, 188)
	for i in range(9, 0, -1):
		var radius := 28.0 + float(i) * 15.0
		var alpha := 0.012 + float(9 - i) * 0.003
		draw_circle(moon_center, radius, Color(0.85, 0.65, 0.48, alpha))
	draw_circle(moon_center, 52, Color("#e9c99b"))
	draw_circle(moon_center + Vector2(17, -8), 47, Color("#b27e6c"))
	draw_circle(moon_center + Vector2(-8, -17), 44, Color("#e9c99b"))
	for i in range(64):
		var x := fposmod(float(i) * 211.7 + 23.0, 1280.0)
		var y := fposmod(float(i) * 73.1 + 17.0, 390.0)
		var twinkle := 0.35 + 0.45 * absf(sin(_clock * 1.4 + float(i) * 0.77))
		var radius := 1.0 + fposmod(float(i) * 0.37, 1.5)
		draw_circle(Vector2(x, y), radius, Color(0.96, 0.82, 0.66, twinkle))
		if i % 11 == 0:
			draw_line(Vector2(x - 5, y), Vector2(x + 5, y), Color(0.94, 0.80, 0.64, twinkle * 0.5), 1.0, true)
			draw_line(Vector2(x, y - 5), Vector2(x, y + 5), Color(0.94, 0.80, 0.64, twinkle * 0.5), 1.0, true)

func _draw_mountain_layers() -> void:
	draw_colored_polygon(PackedVector2Array([
		Vector2(0, 390), Vector2(110, 254), Vector2(210, 343), Vector2(340, 205),
		Vector2(460, 352), Vector2(590, 226), Vector2(705, 354), Vector2(850, 244),
		Vector2(1000, 360), Vector2(1144, 217), Vector2(1280, 345), Vector2(1280, 540),
		Vector2(0, 540)
	]), Color("#253752"))
	draw_colored_polygon(PackedVector2Array([
		Vector2(0, 425), Vector2(155, 310), Vector2(262, 395), Vector2(414, 276),
		Vector2(565, 405), Vector2(700, 299), Vector2(836, 412), Vector2(990, 292),
		Vector2(1128, 403), Vector2(1280, 322), Vector2(1280, 590), Vector2(0, 590)
	]), Color("#1b2d43"))
	draw_colored_polygon(PackedVector2Array([
		Vector2(0, 468), Vector2(135, 390), Vector2(253, 455), Vector2(375, 366),
		Vector2(520, 462), Vector2(664, 376), Vector2(794, 467), Vector2(946, 370),
		Vector2(1100, 465), Vector2(1210, 385), Vector2(1280, 420), Vector2(1280, 625),
		Vector2(0, 625)
	]), Color("#14283d"))
	draw_line(Vector2(0, 470), Vector2(1280, 470), Color(0.53, 0.61, 0.69, 0.18), 2.0)

func _draw_citadel() -> void:
	var stone := Color("#70566a")
	var light_stone := Color("#b18b6b")
	var shadow := Color("#302d45")
	_draw_tower(Vector2(95, 382), 118, 160, stone, light_stone)
	_draw_tower(Vector2(1060, 365), 150, 190, stone, light_stone)
	_draw_tower(Vector2(215, 430), 72, 110, shadow, light_stone)
	_draw_tower(Vector2(950, 428), 88, 125, shadow, light_stone)
	for i in range(5):
		var x := 360.0 + float(i) * 117.0
		draw_rect(Rect2(x, 400, 76, 145), Color("#473d55"))
		draw_colored_polygon(PackedVector2Array([
			Vector2(x - 10, 403), Vector2(x + 38, 355), Vector2(x + 86, 403)
		]), light_stone.darkened(0.18))
		draw_rect(Rect2(x + 15, 445, 14, 34), Color("#f1bd77", 0.55))
		draw_rect(Rect2(x + 47, 445, 14, 34), Color("#f1bd77", 0.45))
		draw_arc(Vector2(x + 38, 520), 20, PI, TAU, 18, light_stone, 3.0, true)
	# A distant central gate, kept behind the character silhouettes.
	draw_rect(Rect2(560, 380, 160, 180), Color("#172b43"))
	draw_arc(Vector2(640, 395), 80, PI, TAU, 36, Color("#c2915e"), 8.0, true)
	draw_arc(Vector2(640, 395), 61, PI, TAU, 36, Color("#4bd1d1", 0.7), 4.0, true)
	draw_colored_polygon(PackedVector2Array([
		Vector2(640, 355), Vector2(660, 390), Vector2(640, 425), Vector2(620, 390)
	]), Color("#5fe1de", 0.8))
	for x in [572.0, 696.0]:
		draw_line(Vector2(x, 407), Vector2(x, 560), Color("#c99c69"), 5.0, true)

func _draw_tower(position: Vector2, width: float, height: float, base_color: Color, trim: Color) -> void:
	var x := position.x
	var y := position.y
	draw_rect(Rect2(x, y - height, width, height), base_color)
	draw_colored_polygon(PackedVector2Array([
		Vector2(x - 12, y - height), Vector2(x + width * 0.5, y - height - 54),
		Vector2(x + width + 12, y - height)
	]), trim.darkened(0.22))
	draw_rect(Rect2(x + width * 0.18, y - height + 37, width * 0.18, 52), Color("#e4b47b", 0.46))
	draw_rect(Rect2(x + width * 0.64, y - height + 37, width * 0.18, 52), Color("#e4b47b", 0.40))
	draw_arc(Vector2(x + width * 0.5, y - 3), width * 0.20, PI, TAU, 18, trim, 3.0, true)
	draw_line(Vector2(x + 8, y - 12), Vector2(x + width - 8, y - 12), trim, 3.0, true)
	draw_rect(Rect2(x + width * 0.42, y - height - 70, 4, 20), trim)
	draw_colored_polygon(PackedVector2Array([
		Vector2(x + width * 0.44, y - height - 68),
		Vector2(x + width * 0.44 + 37, y - height - 58),
		Vector2(x + width * 0.44, y - height - 28)
	]), Color("#9c5860"))

func _draw_arch_and_columns() -> void:
	draw_arc(Vector2(640, 565), 450, PI, TAU, 70, Color(0.75, 0.57, 0.36, 0.34), 7.0, true)
	draw_arc(Vector2(640, 565), 432, PI, TAU, 70, Color(0.37, 0.75, 0.76, 0.22), 2.0, true)
	for x in [120.0, 175.0, 1104.0, 1159.0]:
		draw_rect(Rect2(x, 360, 24, 184), Color("#273b51"))
		draw_rect(Rect2(x - 6, 354, 36, 12), Color("#b38c60"))
		draw_rect(Rect2(x - 6, 536, 36, 12), Color("#b38c60"))
		for y in range(0, 5):
			draw_line(Vector2(x + 6, 380 + y * 30), Vector2(x + 6, 399 + y * 30), Color(0.81, 0.66, 0.45, 0.24), 2.0)
	# Hanging banners with a subtle coded flutter.
	var flutter := sin(_clock * 1.8) * 7.0
	for x in [270.0, 1010.0]:
		draw_line(Vector2(x, 320), Vector2(x, 465), Color("#b99161"), 3.0)
		draw_colored_polygon(PackedVector2Array([
			Vector2(x, 326), Vector2(x + 55, 342 + flutter),
			Vector2(x + 45, 423), Vector2(x + 22, 408), Vector2(x, 427)
		]), Color("#173f53"))
		draw_colored_polygon(PackedVector2Array([
			Vector2(x + 18, 350), Vector2(x + 28, 365), Vector2(x + 38, 350),
			Vector2(x + 28, 390)
		]), Color("#d2a76c"))

func _draw_foreground() -> void:
	draw_colored_polygon(PackedVector2Array([
		Vector2(0, 556), Vector2(210, 535), Vector2(360, 563), Vector2(530, 540),
		Vector2(720, 566), Vector2(920, 539), Vector2(1090, 560), Vector2(1280, 535),
		Vector2(1280, 720), Vector2(0, 720)
	]), Color("#111d2b"))
	draw_rect(Rect2(0, 674, 1280, 46), Color("#0a1421"))
	for x in range(0, 1280, 52):
		draw_line(Vector2(x, 676), Vector2(x + 20, 676), Color(0.59, 0.48, 0.34, 0.24), 2.0)
	for i in range(12):
		var x := float(i) * 112.0 + 26.0
		draw_line(Vector2(x, 614), Vector2(x - 8.0, 667), Color(0.70, 0.59, 0.45, 0.12), 4.0)

func _draw_particles() -> void:
	for i in range(38):
		var base_x := fposmod(float(i) * 149.0 + _clock * (8.0 + float(i % 3) * 2.0), 1280.0)
		var base_y := fposmod(float(i) * 71.0 + sin(_clock * 0.7 + float(i)) * 26.0, 540.0)
		var radius := 1.3 + fposmod(float(i) * 0.23, 2.1)
		var alpha := 0.18 + 0.24 * absf(sin(_clock * 1.2 + float(i)))
		var tint := Color(0.55, 0.84, 0.84, alpha) if i % 2 == 0 else Color(0.92, 0.69, 0.47, alpha)
		draw_circle(Vector2(base_x, base_y), radius, tint)

func _draw_ornaments() -> void:
	for center_value in [Vector2(70, 90), Vector2(1210, 90)]:
		var center: Vector2 = center_value
		draw_arc(center, 26, 0, TAU, 32, Color(0.72, 0.56, 0.36, 0.35), 2.0, true)
		draw_arc(center, 17, 0, TAU, 32, Color(0.37, 0.76, 0.75, 0.28), 1.5, true)
		for i in range(8):
			var angle := TAU * float(i) / 8.0
			var point: Vector2 = center + Vector2(cos(angle), sin(angle)) * 23.0
			draw_circle(point, 2.0, Color(0.84, 0.66, 0.43, 0.52))
