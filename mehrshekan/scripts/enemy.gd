extends CharacterBody2D
class_name MehrshekanEnemy

signal defeated(points: int)

const GRAVITY := 1500.0
var stability: int = 2
var phase: int = 0
var patrol_left: float = 0.0
var patrol_right: float = 0.0
var direction: int = -1
var speed: float = 80.0
var target: Node2D
var active: bool = true
var hit_flash: float = 0.0
var dying: bool = false
var death_timer: float = 0.0
var _clock: float = 0.0

func _ready() -> void:
	collision_layer = 2
	collision_mask = 1
	var body := CollisionShape2D.new()
	var shape := CapsuleShape2D.new()
	shape.radius = 17.0
	shape.height = 44.0
	body.shape = shape
	body.position.y = -22.0
	add_child(body)

func _physics_process(delta: float) -> void:
	_clock += delta
	if dying:
		death_timer = minf(0.48, death_timer + delta)
		var progress := death_timer / 0.48
		velocity.x = move_toward(velocity.x, 0.0, 520.0 * delta)
		velocity.y = -118.0 + progress * 65.0
		move_and_slide()
		modulate.a = 1.0 - progress
		rotation = sin(_clock * 18.0) * progress * 0.16
		queue_redraw()
		if death_timer >= 0.48:
			queue_free()
		return
	if not active:
		velocity.x = move_toward(velocity.x, 0.0, 900.0 * delta)
		move_and_slide()
		return
	if hit_flash > 0.0:
		hit_flash = maxf(0.0, hit_flash - delta)
	if target and is_instance_valid(target) and absf(target.global_position.x - global_position.x) < 250.0:
		var toward := signf(target.global_position.x - global_position.x)
		if toward != 0.0:
			direction = int(toward)
	else:
		if global_position.x < patrol_left:
			direction = 1
		elif global_position.x > patrol_right:
			direction = -1
	velocity.x = direction * speed
	if not is_on_floor():
		velocity.y += GRAVITY * delta
	else:
		velocity.y = 0.0
	move_and_slide()
	queue_redraw()

func set_phase_active(value: bool) -> void:
	active = value
	visible = value
	set_deferred("collision_layer", 2 if value else 0)

func absorb_pulse(strength: int = 1) -> void:
	if not active or dying:
		return
	stability -= strength
	hit_flash = 0.18
	velocity.x = -float(direction) * 82.0
	if stability <= 0:
		dying = true
		active = false
		set_deferred("collision_layer", 0)
		set_deferred("collision_mask", 0)
		defeated.emit(100)
	queue_redraw()

func _draw() -> void:
	var base := Color("#2c7778") if phase == 0 else Color("#67438f")
	var accent := Color("#87e4df") if phase == 0 else Color("#d3a0ff")
	if hit_flash > 0.0:
		base = Color("#f8dfb2")
		accent = Color.WHITE
	var death_progress := clampf(death_timer / 0.48, 0.0, 1.0) if dying else 0.0
	var bob := sin(_clock * 5.2) * 2.8 - death_progress * 18.0
	var sway := sin(_clock * 3.4) * 0.08
	var body_scale := 1.0 + death_progress * 0.36
	draw_set_transform(Vector2(0.0, bob), sway, Vector2(body_scale, body_scale))
	for ring in range(4, 0, -1):
		var radius := 18.0 + float(ring) * 6.0 + sin(_clock * 2.4 + float(ring)) * 1.4 + death_progress * 24.0
		var ring_alpha := 0.035 + death_progress * 0.12
		draw_arc(Vector2(0, -25), radius, 0.2, TAU - 0.2, 36, Color(accent.r, accent.g, accent.b, ring_alpha), 5.0 + float(ring), true)
	draw_colored_polygon(PackedVector2Array([
		Vector2(-21,-12), Vector2(-25,-33), Vector2(-17,-52), Vector2(-5,-57),
		Vector2(14,-51), Vector2(24,-31), Vector2(18,-8), Vector2(7,2),
		Vector2(-12,1)
	]), base)
	draw_colored_polygon(PackedVector2Array([
		Vector2(-16,-14), Vector2(-13,-37), Vector2(-6,-48),
		Vector2(1,-43), Vector2(-2,-20), Vector2(-7,-5)
	]), base.lightened(0.18))
	draw_colored_polygon(PackedVector2Array([
		Vector2(10,-14), Vector2(16,-35), Vector2(12,-49),
		Vector2(23,-31), Vector2(19,-9)
	]), base.darkened(0.25))
	for side in [-1.0, 1.0]:
		var wave := sin(_clock * 7.0 + side) * 5.0
		draw_line(Vector2(side * 11.0, -12), Vector2(side * 22.0, -1 + wave), accent.darkened(0.18), 4.0, true)
		draw_line(Vector2(side * 22.0, -1 + wave), Vector2(side * 32.0, 5 + wave * 1.3), Color(accent.r, accent.g, accent.b, 0.65), 2.0, true)
	draw_circle(Vector2(-7,-38), 3.0, Color("#17202d"))
	draw_circle(Vector2(8,-38), 3.0, Color("#17202d"))
	draw_circle(Vector2(-6,-39), 1.2, accent)
	draw_circle(Vector2(9,-39), 1.2, accent)
	draw_line(Vector2(-11,-29), Vector2(0,-26), base.darkened(0.42), 2.0, true)
	draw_line(Vector2(0,-26), Vector2(10,-30), base.darkened(0.42), 2.0, true)
	draw_circle(Vector2(0,-17), 5.5, accent.darkened(0.1))
	draw_circle(Vector2(0,-17), 2.0, Color("#fff3d2"))
	draw_arc(Vector2(0,-17), 14.0, PI, TAU, 24, Color(accent.r,accent.g,accent.b,0.62), 2.0, true)
	for i in range(stability):
		draw_circle(Vector2(-7.0 + float(i) * 14.0, -66), 2.2, accent)
	if dying:
		for spark in range(9):
			var angle := TAU * float(spark) / 9.0 + _clock * 2.2
			var ray := Vector2(cos(angle), sin(angle)) * (23.0 + death_progress * 45.0)
			draw_circle(Vector2(0, -27) + ray, 2.0 * (1.0 - death_progress * 0.4), Color(accent.r, accent.g, accent.b, 0.82 * (1.0 - death_progress * 0.35)))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
