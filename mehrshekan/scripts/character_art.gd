extends Node2D
class_name MehrshekanCharacterArt

enum Character { AATRIN, RASTA, MAHDOKHT, VARDAN, TARME }

var character_id: int = Character.AATRIN
var motion: String = "idle"
var expression: String = "neutral"
var facing: int = 1
var world_phase: int = 0
var speaking: bool = false

var _clock: float = 0.0
var _blink_clock: float = 2.1
var _blink_amount: float = 0.0
var _pulse: float = 0.0
var _previous_motion: String = "idle"
var _motion_blend: float = 1.0

func _ready() -> void:
	set_process(true)

func _process(delta: float) -> void:
	_clock += delta
	_blink_clock -= delta
	if _blink_clock <= 0.0 and _blink_amount <= 0.0:
		_blink_amount = 0.15
		_blink_clock = 2.2 + fposmod(sin(_clock * 2.13) * 1.7, 2.6)
	if _blink_amount > 0.0:
		_blink_amount -= delta
	_pulse += delta * 2.0
	_motion_blend = minf(1.0, _motion_blend + delta * 8.0)
	queue_redraw()

func set_character(value: int) -> void:
	character_id = clampi(value, Character.AATRIN, Character.TARME)
	queue_redraw()

func set_motion(value: String) -> void:
	if motion == value:
		return
	_previous_motion = motion
	motion = value
	_motion_blend = 0.0
	queue_redraw()

func set_expression(value: String) -> void:
	expression = value
	queue_redraw()

func set_facing(value: int) -> void:
	facing = -1 if value < 0 else 1
	queue_redraw()

func set_phase(value: int) -> void:
	world_phase = clampi(value, 0, 1)
	queue_redraw()

func set_talking(value: bool) -> void:
	speaking = value
	queue_redraw()

func _draw() -> void:
	if character_id == Character.TARME:
		_draw_tarme()
		return

	var blend := _motion_blend * _motion_blend * (3.0 - 2.0 * _motion_blend)
	var old_pose := _pose_for_motion(_previous_motion)
	var new_pose := _pose_for_motion(motion)
	var pose := old_pose.lerp(new_pose, blend)
	var bob := pose.x
	var lean := pose.y
	var squash := pose.z
	draw_set_transform(Vector2(0.0, bob), lean, Vector2(1.0 + (1.0 - squash) * 0.45, squash))
	_draw_shadow()
	_draw_legs()
	_draw_cloak_back()
	_draw_torso()
	_draw_arms()
	_draw_neck_and_head()
	_draw_hair_and_accessories()
	_draw_expression()
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _pose_for_motion(state: String) -> Vector3:
	match state:
		"run":
			var step := absf(sin(_clock * 13.0))
			return Vector3(step * 5.0, -0.035 * float(facing), 0.965 + step * 0.035)
		"jump":
			return Vector3(-4.0, -0.07 * float(facing), 1.055)
		"fall":
			return Vector3(2.0, 0.05 * float(facing), 0.98)
		"land":
			var settle := 1.0 - minf(1.0, _motion_blend * 1.9)
			return Vector3(2.0 + settle * 3.0, 0.025 * float(facing), 0.91 + settle * 0.04)
		"cast":
			return Vector3(-1.5, -0.085 * float(facing), 1.025)
		"hurt":
			return Vector3(1.5, -0.11 * float(facing), 0.96)
		_:
			return Vector3(sin(_clock * 2.6) * 2.8, sin(_clock * 1.1) * 0.012, 1.0)

func _palette() -> Dictionary:
	match character_id:
		Character.RASTA:
			return {
				"skin": Color("#d59a76"), "hair": Color("#4a292b"),
				"cloth": Color("#174b59"), "cloth_light": Color("#287989"),
				"lining": Color("#d9c69a"), "metal": Color("#d99b50"),
				"accent": Color("#69d9d0"), "dark": Color("#102d39"),
				"trouser": Color("#263b45")
			}
		Character.MAHDOKHT:
			return {
				"skin": Color("#bd866d"), "hair": Color("#a8a19a"),
				"cloth": Color("#542b43"), "cloth_light": Color("#77415b"),
				"lining": Color("#d6bd9a"), "metal": Color("#cba46c"),
				"accent": Color("#a8c8bd"), "dark": Color("#2b1d32"),
				"trouser": Color("#3c2b3b")
			}
		Character.VARDAN:
			return {
				"skin": Color("#9f735e"), "hair": Color("#282b34"),
				"cloth": Color("#252a37"), "cloth_light": Color("#44424d"),
				"lining": Color("#8a4b45"), "metal": Color("#ad8551"),
				"accent": Color("#c16c59"), "dark": Color("#151a25"),
				"trouser": Color("#252631")
			}
		_:
			return {
				"skin": Color("#c98d6c"), "hair": Color("#28212a"),
				"cloth": Color("#172d45"), "cloth_light": Color("#284c65"),
				"lining": Color("#d7bd8c"), "metal": Color("#d4a45d"),
				"accent": Color("#49d3d5") if world_phase == 0 else Color("#b38aff"),
				"dark": Color("#0c1b2c"), "trouser": Color("#1c2b3b")
			}

func _draw_shadow() -> void:
	var shadow := Color(0.015, 0.025, 0.04, 0.34)
	draw_circle(Vector2(0, 2), 26.0, Color(0.015, 0.025, 0.04, 0.10))
	draw_colored_polygon(PackedVector2Array([
		Vector2(-34, 3), Vector2(-22, -2), Vector2(22, -2),
		Vector2(34, 3), Vector2(22, 8), Vector2(-22, 8)
	]), shadow)
	if motion == "run" or motion == "land":
		var dust := 0.10 + absf(sin(_clock * 13.0)) * 0.10
		for i in range(3):
			var side := -1.0 if i % 2 == 0 else 1.0
			var point := Vector2(side * (25.0 + float(i) * 5.0), 1.0 + float(i % 2) * 2.0)
			draw_circle(point, 2.0 + float(i) * 1.1, Color(0.82, 0.72, 0.59, dust))

func _draw_legs() -> void:
	var p := _palette()
	var stride := sin(_clock * 13.0) * 13.0 if motion == "run" else 0.0
	var jump_spread := 8.0 if motion == "jump" else 0.0
	var landing_bend := 9.0 if motion == "land" else 0.0
	var left_knee := Vector2(-20.0 + stride * 0.42, -34.0 - jump_spread + landing_bend)
	var right_knee := Vector2(20.0 - stride * 0.42, -34.0 - jump_spread + landing_bend)
	var left_foot := Vector2(-23.0 + stride, -5.0)
	var right_foot := Vector2(23.0 - stride, -5.0)
	draw_line(Vector2(-15, -75), left_knee, p.trouser, 16.0, true)
	draw_line(left_knee, left_foot, p.trouser.lightened(0.08), 13.0, true)
	draw_line(Vector2(15, -75), right_knee, p.trouser, 16.0, true)
	draw_line(right_knee, right_foot, p.trouser.lightened(0.08), 13.0, true)
	draw_colored_polygon(PackedVector2Array([
		left_foot + Vector2(-10, 0), left_foot + Vector2(10, 0),
		left_foot + Vector2(13, 6), left_foot + Vector2(-12, 6)
	]), p.dark)
	draw_colored_polygon(PackedVector2Array([
		right_foot + Vector2(-10, 0), right_foot + Vector2(10, 0),
		right_foot + Vector2(13, 6), right_foot + Vector2(-12, 6)
	]), p.dark)
	draw_line(left_foot + Vector2(-8, 1), left_foot + Vector2(7, 1), p.metal, 2.0)
	draw_line(right_foot + Vector2(-8, 1), right_foot + Vector2(7, 1), p.metal, 2.0)

func _draw_cloak_back() -> void:
	var p := _palette()
	var flutter := sin(_clock * (7.0 if motion == "run" else 2.0)) * (12.0 if motion == "run" else 4.0)
	var lower := 0.0
	if motion == "jump":
		lower = -11.0
	draw_colored_polygon(PackedVector2Array([
		Vector2(-25, -178), Vector2(-42, -155), Vector2(-54, -83),
		Vector2(-49 + flutter, -25 + lower), Vector2(-29 + flutter, -51),
		Vector2(-4, -24), Vector2(18 + flutter * 0.35, -48),
		Vector2(48 + flutter, -22 + lower), Vector2(45, -118),
		Vector2(28, -174)
	]), p.dark)
	draw_colored_polygon(PackedVector2Array([
		Vector2(-33, -146), Vector2(-45, -72), Vector2(-37 + flutter, -33),
		Vector2(-19, -66), Vector2(-9, -153)
	]), p.cloth_light.darkened(0.12))

func _draw_torso() -> void:
	var p := _palette()
	draw_colored_polygon(PackedVector2Array([
		Vector2(-27, -180), Vector2(-43, -163), Vector2(-37, -111),
		Vector2(-49, -62), Vector2(-33, -37), Vector2(0, -48),
		Vector2(35, -36), Vector2(49, -62), Vector2(36, -112),
		Vector2(43, -163), Vector2(26, -180)
	]), p.cloth)
	draw_colored_polygon(PackedVector2Array([
		Vector2(-27, -174), Vector2(-12, -163), Vector2(-18, -73),
		Vector2(-37, -57), Vector2(-32, -119)
	]), p.cloth_light)
	draw_colored_polygon(PackedVector2Array([
		Vector2(27, -174), Vector2(12, -163), Vector2(18, -73),
		Vector2(37, -57), Vector2(32, -119)
	]), p.dark)
	draw_colored_polygon(PackedVector2Array([
		Vector2(-25, -173), Vector2(0, -156), Vector2(25, -173),
		Vector2(0, -117)
	]), p.lining)
	# Layered cuirass, crossed leather straps and shoulder plates add depth to the silhouette.
	draw_colored_polygon(PackedVector2Array([
		Vector2(-27, -165), Vector2(-12, -158), Vector2(-7, -120),
		Vector2(-22, -108), Vector2(-34, -132)
	]), p.dark.lightened(0.12))
	draw_colored_polygon(PackedVector2Array([
		Vector2(27, -165), Vector2(12, -158), Vector2(7, -120),
		Vector2(22, -108), Vector2(34, -132)
	]), p.cloth_light.darkened(0.08))
	draw_colored_polygon(PackedVector2Array([
		Vector2(-18, -151), Vector2(0, -144), Vector2(18, -151),
		Vector2(14, -111), Vector2(0, -103), Vector2(-14, -111)
	]), p.cloth.darkened(0.10))
	draw_line(Vector2(-12, -148), Vector2(11, -116), p.metal.darkened(0.15), 3.0, true)
	draw_line(Vector2(12, -148), Vector2(-11, -116), p.lining.darkened(0.1), 2.0, true)
	draw_colored_polygon(PackedVector2Array([
		Vector2(-44, -164), Vector2(-31, -180), Vector2(-14, -174),
		Vector2(-18, -157), Vector2(-38, -150)
	]), p.dark)
	draw_colored_polygon(PackedVector2Array([
		Vector2(44, -164), Vector2(31, -180), Vector2(14, -174),
		Vector2(18, -157), Vector2(38, -150)
	]), p.cloth_light.darkened(0.1))
	draw_arc(Vector2(0, -124), 13.0, 0.0, TAU, 28, p.metal, 2.0, true)
	draw_circle(Vector2(0, -124), 3.0, p.accent)
	draw_colored_polygon(PackedVector2Array([
		Vector2(-8, -159), Vector2(0, -151), Vector2(8, -159),
		Vector2(0, -131)
	]), p.cloth)
	draw_line(Vector2(-34, -76), Vector2(34, -76), p.metal, 5.0, true)
	draw_circle(Vector2(0, -76), 6.5, p.metal)
	draw_circle(Vector2(0, -76), 2.7, p.accent)
	draw_line(Vector2(-29, -95), Vector2(-20, -95), p.metal.darkened(0.1), 2.0)
	draw_line(Vector2(20, -95), Vector2(29, -95), p.metal.darkened(0.1), 2.0)
	for i in range(3):
		draw_circle(Vector2(-5.0 + float(i) * 5.0, -113.0 - float(i) * 7.0), 1.8, p.metal)
	# Tailored seam work and tiny woven diamonds give every costume readable texture.
	for side in [-1.0, 1.0]:
		draw_line(Vector2(side * 31.0, -158.0), Vector2(side * 23.0, -103.0), p.metal.darkened(0.12), 2.0, true)
		for row in range(4):
			var y := -142.0 + float(row) * 12.0
			draw_colored_polygon(PackedVector2Array([
				Vector2(side * 25.0, y - 3.0), Vector2(side * 29.0, y),
				Vector2(side * 25.0, y + 3.0), Vector2(side * 21.0, y)
			]), p.lining.darkened(0.16))
	# Pendant glow is emitted as several soft rings, not a flat decal.
	for ring in range(3, 0, -1):
		var glow_radius := 7.0 + float(ring) * 3.0 + sin(_clock * 2.0) * 0.8
		draw_circle(Vector2(0, -76), glow_radius, Color(p.accent.r, p.accent.g, p.accent.b, 0.035))

func _draw_arms() -> void:
	var p := _palette()
	var swing := sin(_clock * 13.0) * 20.0 if motion == "run" else sin(_clock * 2.2) * 2.5
	var pulse_raise := -23.0 if motion == "cast" else 0.0
	var left_hand := Vector2(-42.0 - swing * 0.45, -78.0 + swing * 0.35)
	var right_hand := Vector2(42.0 + swing * 0.45, -78.0 - swing * 0.35 + pulse_raise)
	draw_line(Vector2(-30, -166), Vector2(-42, -122), p.cloth, 18.0, true)
	draw_line(Vector2(-42, -122), left_hand, p.skin, 12.0, true)
	draw_line(Vector2(30, -166), Vector2(42, -122), p.cloth_light, 18.0, true)
	draw_line(Vector2(42, -122), right_hand, p.skin, 12.0, true)
	draw_line(Vector2(-47, -91), Vector2(-37, -91), p.metal, 6.0, true)
	draw_line(Vector2(37, -91), Vector2(47, -91), p.metal, 6.0, true)
	draw_circle(left_hand, 7.0, p.skin)
	draw_circle(right_hand, 7.0, p.skin)
	draw_circle(right_hand, 4.0, p.accent)
	draw_line(left_hand + Vector2(-4, -2), left_hand + Vector2(4, -2), p.skin.lightened(0.24), 1.5, true)
	draw_line(right_hand + Vector2(-4, -2), right_hand + Vector2(4, -2), p.skin.lightened(0.24), 1.5, true)
	draw_line(Vector2(-48, -121), Vector2(-37, -121), p.metal, 3.0, true)
	draw_line(Vector2(37, -121), Vector2(48, -121), p.metal, 3.0, true)

func _draw_neck_and_head() -> void:
	var p := _palette()
	draw_rect(Rect2(-10, -205, 20, 30), p.skin)
	draw_colored_polygon(PackedVector2Array([
		Vector2(-39, -225), Vector2(-35, -250), Vector2(-18, -270),
		Vector2(11, -273), Vector2(34, -254), Vector2(40, -228),
		Vector2(33, -195), Vector2(15, -179), Vector2(-17, -184),
		Vector2(-34, -201)
	]), p.skin)
	draw_colored_polygon(PackedVector2Array([
		Vector2(-39, -230), Vector2(-35, -255), Vector2(-15, -278),
		Vector2(18, -277), Vector2(38, -255), Vector2(42, -228),
		Vector2(26, -244), Vector2(12, -250), Vector2(-6, -245),
		Vector2(-25, -229)
	]), p.hair)
	draw_colored_polygon(PackedVector2Array([
		Vector2(-39, -231), Vector2(-47, -213), Vector2(-39, -191),
		Vector2(-29, -208)
	]), p.hair.darkened(0.12))
	draw_circle(Vector2(37, -220), 5.0, p.skin.lightened(0.08))
	if character_id == Character.MAHDOKHT:
		draw_arc(Vector2(0, -226), 42.0, PI, TAU, 22, p.lining, 7.0, true)
	if character_id == Character.VARDAN:
		draw_colored_polygon(PackedVector2Array([
			Vector2(-25, -207), Vector2(-16, -189), Vector2(0, -183),
			Vector2(18, -190), Vector2(28, -209), Vector2(18, -199),
			Vector2(0, -202), Vector2(-17, -197)
		]), p.hair)
		draw_line(Vector2(-17, -220), Vector2(-7, -220), p.hair.darkened(0.3), 3.0)

func _draw_hair_and_accessories() -> void:
	var p := _palette()
	match character_id:
		Character.RASTA:
			draw_colored_polygon(PackedVector2Array([
				Vector2(-33, -247), Vector2(-55, -225), Vector2(-50, -165),
				Vector2(-35, -133), Vector2(-23, -177), Vector2(-25, -228)
			]), p.hair)
			draw_colored_polygon(PackedVector2Array([
				Vector2(28, -248), Vector2(48, -224), Vector2(54, -174),
				Vector2(43, -133), Vector2(31, -178), Vector2(34, -225)
			]), p.hair)
			draw_line(Vector2(44, -178), Vector2(53, -108), p.hair, 7.0, true)
			draw_circle(Vector2(53, -105), 5.0, p.metal)
			draw_arc(Vector2(0, -243), 39.0, PI + 0.2, TAU - 0.2, 18, p.metal, 3.0, true)
			draw_circle(Vector2(0, -185), 9.0, p.accent)
		Character.MAHDOKHT:
			draw_colored_polygon(PackedVector2Array([
				Vector2(-42, -245), Vector2(-49, -270), Vector2(-24, -289),
				Vector2(20, -291), Vector2(46, -264), Vector2(40, -235),
				Vector2(25, -258), Vector2(-8, -266), Vector2(-28, -249)
			]), p.cloth_light)
			draw_arc(Vector2(0, -237), 45.0, PI, TAU, 24, p.metal, 4.0, true)
			draw_line(Vector2(-28, -251), Vector2(-12, -268), p.hair.lightened(0.3), 5.0, true)
			draw_circle(Vector2(-34, -181), 7.0, p.metal)
			draw_line(Vector2(-34, -174), Vector2(-44, -150), p.metal, 2.0)
		Character.VARDAN:
			draw_colored_polygon(PackedVector2Array([
				Vector2(-35, -250), Vector2(-52, -232), Vector2(-44, -198),
				Vector2(-31, -211), Vector2(-26, -242)
			]), p.hair)
			draw_colored_polygon(PackedVector2Array([
				Vector2(-25, -203), Vector2(-16, -187), Vector2(0, -180),
				Vector2(19, -187), Vector2(29, -205), Vector2(22, -180),
				Vector2(9, -160), Vector2(-9, -158), Vector2(-23, -178)
			]), p.hair)
			draw_colored_polygon(PackedVector2Array([
				Vector2(-34, -168), Vector2(-20, -150), Vector2(0, -146),
				Vector2(21, -151), Vector2(35, -173), Vector2(25, -139),
				Vector2(0, -126), Vector2(-24, -140)
			]), p.lining)
			draw_line(Vector2(-20, -151), Vector2(-4, -136), p.hair, 3.0)
			draw_line(Vector2(20, -151), Vector2(4, -136), p.hair, 3.0)
			draw_circle(Vector2(-37, -165), 8.0, p.metal)
		_:
			draw_colored_polygon(PackedVector2Array([
				Vector2(-35, -252), Vector2(-53, -226), Vector2(-45, -178),
				Vector2(-31, -193), Vector2(-27, -236)
			]), p.hair.darkened(0.15))
			draw_colored_polygon(PackedVector2Array([
				Vector2(22, -259), Vector2(43, -242), Vector2(53, -206),
				Vector2(43, -176), Vector2(31, -206), Vector2(30, -239)
			]), p.hair)
			draw_colored_polygon(PackedVector2Array([
				Vector2(-14, -275), Vector2(1, -282), Vector2(17, -272),
				Vector2(5, -267)
			]), p.accent)
			draw_arc(Vector2(0, -243), 39.0, PI + 0.1, TAU - 0.1, 18, p.metal, 3.0, true)
			draw_circle(Vector2(42, -178), 5.0, p.metal)
			draw_line(Vector2(42, -173), Vector2(49, -155), p.metal, 2.0, true)
	# Fine strands and metal inlays keep the silhouette alive while the head turns.
	if character_id == Character.AATRIN:
		draw_line(Vector2(-31, -251), Vector2(-18, -268), p.hair.lightened(0.22), 2.0, true)
		draw_line(Vector2(15, -267), Vector2(32, -249), p.hair.lightened(0.18), 2.0, true)
		draw_line(Vector2(31, -231), Vector2(38, -207), p.hair.lightened(0.14), 1.6, true)
	elif character_id == Character.RASTA:
		draw_line(Vector2(-43, -222), Vector2(-37, -177), p.hair.lightened(0.22), 2.0, true)
		draw_line(Vector2(39, -220), Vector2(47, -173), p.hair.lightened(0.2), 2.0, true)
		draw_circle(Vector2(53, -105), 2.2, p.accent)
	elif character_id == Character.MAHDOKHT:
		draw_line(Vector2(-26, -262), Vector2(-8, -281), p.hair.lightened(0.32), 3.0, true)
		draw_line(Vector2(6, -285), Vector2(26, -267), p.hair.lightened(0.26), 2.0, true)
	else:
		draw_line(Vector2(-23, -187), Vector2(-10, -169), p.lining.lightened(0.18), 2.0, true)
		draw_line(Vector2(22, -188), Vector2(10, -168), p.lining.lightened(0.18), 2.0, true)

func _draw_expression() -> void:
	var p := _palette()
	var eye_y := -226.0
	var eye_size := 3.2 if _blink_amount <= 0.0 else 0.8
	var brow_drop := 0.0
	if expression == "worried" or expression == "sad":
		brow_drop = -4.0
	elif expression == "determined" or expression == "angry":
		brow_drop = 4.0
	for eye_x in [-14.0, 13.0]:
		draw_line(Vector2(eye_x - 6.0, eye_y - 9.0 + brow_drop), Vector2(eye_x + 5.0, eye_y - 7.0 - brow_drop * 0.3), p.hair, 3.0, true)
		if _blink_amount <= 0.0:
			draw_circle(Vector2(eye_x, eye_y), eye_size, Color("#241d27"))
			draw_circle(Vector2(eye_x + 1.0, eye_y - 1.0), 1.0, Color("#fff1d6"))
		else:
			draw_line(Vector2(eye_x - 4.0, eye_y), Vector2(eye_x + 4.0, eye_y), p.hair, 2.0)
	# Subtle facial planes: nose bridge, cheek warmth, lower eyelid and catchlights.
	draw_line(Vector2(2.0, -222.0), Vector2(4.0, -210.0), p.skin.darkened(0.16), 1.5, true)
	draw_circle(Vector2(-23.0, -207.0), 5.0, Color(0.92, 0.45, 0.40, 0.12))
	draw_circle(Vector2(24.0, -207.0), 5.0, Color(0.92, 0.45, 0.40, 0.12))
	draw_arc(Vector2(0, -226), 29.0, 0.15, PI - 0.15, 18, p.skin.lightened(0.10), 1.0, true)
	var mouth_center := Vector2(2.0, -202.0)
	if speaking:
		var open_amount := 2.0 + absf(sin(_clock * 17.0)) * 6.0
		draw_ellipse_placeholder(mouth_center, Vector2(5.0, open_amount), Color("#44212a"))
	elif expression == "smile" or expression == "warm":
		draw_arc(mouth_center + Vector2(0, -2), 8.0, 0.25, PI - 0.25, 12, Color("#7c3d42"), 2.4, true)
	elif expression == "sad":
		draw_arc(mouth_center + Vector2(0, 6), 7.0, PI + 0.2, TAU - 0.2, 12, Color("#7c3d42"), 2.4, true)
	elif expression == "surprised":
		draw_circle(mouth_center, 4.2, Color("#54232c"))
	else:
		draw_line(mouth_center + Vector2(-5, 0), mouth_center + Vector2(5, 0), Color("#7c3d42"), 2.2, true)

func draw_ellipse_placeholder(center: Vector2, radii: Vector2, color: Color) -> void:
	var points := PackedVector2Array()
	for i in range(16):
		var angle := TAU * float(i) / 16.0
		points.append(center + Vector2(cos(angle) * radii.x, sin(angle) * radii.y))
	draw_colored_polygon(points, color)

func _draw_tarme() -> void:
	var flap := sin(_clock * 11.0) * 0.52
	var bob := sin(_clock * 2.8) * 4.0
	var metal := Color("#b77943")
	var bright := Color("#e3b56e")
	var dark := Color("#4b3b3a")
	var cyan := Color("#63e2e4") if world_phase == 0 else Color("#c39bff")
	draw_set_transform(Vector2(0, bob), 0.0, Vector2.ONE)
	draw_colored_polygon(PackedVector2Array([
		Vector2(-46, -146), Vector2(-20, -174), Vector2(24, -167),
		Vector2(45, -140), Vector2(23, -112), Vector2(-24, -112)
	]), metal)
	draw_colored_polygon(PackedVector2Array([
		Vector2(-31, -147), Vector2(-15, -165), Vector2(19, -160),
		Vector2(32, -141), Vector2(12, -124), Vector2(-20, -127)
	]), bright)
	draw_colored_polygon(PackedVector2Array([
		Vector2(30, -145), Vector2(68, -157), Vector2(94, -145),
		Vector2(58, -130), Vector2(31, -132)
	]), bright)
	# Far wing and near wing have separate feather sweeps.
	draw_colored_polygon(PackedVector2Array([
		Vector2(5, -153), Vector2(36, -181 - flap * 31.0),
		Vector2(71, -194 - flap * 36.0), Vector2(53, -150),
		Vector2(28, -127)
	]), metal.darkened(0.08))
	draw_colored_polygon(PackedVector2Array([
		Vector2(12, -151), Vector2(42, -174 - flap * 25.0),
		Vector2(62, -177 - flap * 30.0), Vector2(48, -147),
		Vector2(27, -132)
	]), bright)
	draw_colored_polygon(PackedVector2Array([
		Vector2(-28, -150), Vector2(-68, -178 - flap * 34.0),
		Vector2(-97, -189 - flap * 40.0), Vector2(-78, -144),
		Vector2(-48, -126)
	]), metal)
	draw_colored_polygon(PackedVector2Array([
		Vector2(-50, -145), Vector2(-78, -169 - flap * 28.0),
		Vector2(-86, -151), Vector2(-56, -132)
	]), bright)
	for feather in range(4):
		var feather_x := -75.0 + float(feather) * 9.0
		draw_line(Vector2(-47, -142), Vector2(feather_x, -169.0 - flap * (20.0 + float(feather) * 3.0)), Color("#f0ca8b", 0.72), 2.0, true)
	for gear in range(3):
		draw_arc(Vector2(-7.0 + float(gear) * 7.0, -145.0), 5.0, 0.3, 2.7, 16, dark, 1.3, true)
	draw_line(Vector2(-25, -113), Vector2(-38, -95), dark, 6.0, true)
	draw_line(Vector2(3, -113), Vector2(0, -93), dark, 6.0, true)
	draw_line(Vector2(-43, -95), Vector2(-30, -95), bright, 3.0, true)
	draw_line(Vector2(-5, -93), Vector2(8, -93), bright, 3.0, true)
	draw_circle(Vector2(20, -146), 7.0, dark)
	draw_circle(Vector2(22, -148), 4.2, cyan)
	draw_circle(Vector2(23, -149), 1.5, Color.WHITE)
	draw_line(Vector2(-4, -139), Vector2(14, -134), bright, 2.0, true)
	for i in range(3):
		draw_line(Vector2(-35.0 - float(i) * 8.0, -121.0), Vector2(-47.0 - float(i) * 8.0, -103.0), metal, 3.0, true)
	draw_circle(Vector2(-4, -139), 4.0, cyan)
	var rune_y := -120.0 + sin(_clock * 3.4) * 2.0
	draw_arc(Vector2(-4, rune_y), 14.0, 0.0, TAU, 24, Color(cyan.r, cyan.g, cyan.b, 0.24), 2.0, true)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
