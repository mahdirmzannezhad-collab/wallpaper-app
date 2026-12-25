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

func _ready() -> void:
	collision_layer = 2
	collision_mask = 1
	var body := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(34, 42)
	body.shape = shape
	body.position.y = -21
	add_child(body)

func _physics_process(delta: float) -> void:
	if not active:
		velocity.x = move_toward(velocity.x, 0.0, 900.0 * delta)
		move_and_slide()
		return
	if hit_flash > 0.0:
		hit_flash -= delta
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
	stability -= strength
	hit_flash = 0.16
	if stability <= 0:
		defeated.emit(100)
		queue_free()
	queue_redraw()

func _draw() -> void:
	var base := Color(0.25,0.48,0.48) if phase == 0 else Color(0.43,0.26,0.62)
	if hit_flash > 0.0:
		base = Color(1.0,0.82,0.65)
	draw_colored_polygon(PackedVector2Array([Vector2(-17,-5),Vector2(-14,-34),Vector2(-4,-43),Vector2(13,-35),Vector2(18,-7),Vector2(10,0),Vector2(-12,0)]), base)
	draw_circle(Vector2(0,-31), 12, base.lightened(0.18))
	draw_circle(Vector2(5,-33), 3.2, Color(0.97,0.76,0.37))
	draw_line(Vector2(-12,-13),Vector2(-22,-3),base.darkened(0.3),5)
	draw_line(Vector2(11,-13),Vector2(21,-3),base.darkened(0.3),5)
