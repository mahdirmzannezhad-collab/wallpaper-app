extends CharacterBody2D
class_name MehrshekanPlayer

signal pulse_requested(origin: Vector2, facing: int, phase: int)
signal shift_requested
signal player_hurt

const SPEED := 310.0
const JUMP_VELOCITY := -690.0
const GRAVITY := 1500.0

var facing: int = 1
var world_phase: int = 0
var pulse_timer: float = 0.0
var hurt_timer: float = 0.0
var is_pulsing: bool = false
var health: int = 5
var max_health: int = 5
var invulnerable: bool = false

func _ready() -> void:
	collision_layer = 1
	collision_mask = 1
	var shape := CollisionShape2D.new()
	var capsule := CapsuleShape2D.new()
	capsule.radius = 17.0
	capsule.height = 54.0
	shape.shape = capsule
	shape.position.y = -27.0
	add_child(shape)
	var camera := Camera2D.new()
	camera.position = Vector2(0, -90)
	camera.position_smoothing_enabled = true
	camera.position_smoothing_speed = 6.0
	camera.limit_left = 0
	camera.limit_top = 0
	camera.limit_right = 3900
	camera.limit_bottom = 720
	add_child(camera)

func _physics_process(delta: float) -> void:
	if pulse_timer > 0.0:
		pulse_timer -= delta
	if hurt_timer > 0.0:
		hurt_timer -= delta
		if hurt_timer <= 0.0:
			invulnerable = false

	if not is_on_floor():
		velocity.y += GRAVITY * delta
	else:
		if velocity.y > 0.0:
			velocity.y = 0.0

	var axis := Input.get_axis("move_left", "move_right")
	if axis != 0.0:
		facing = 1 if axis > 0.0 else -1
	velocity.x = move_toward(velocity.x, axis * SPEED, 1800.0 * delta)

	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY
	if Input.is_action_just_pressed("pulse"):
		_emit_pulse()
	if Input.is_action_just_pressed("world_shift"):
		shift_requested.emit()

	move_and_slide()
	queue_redraw()

func _emit_pulse() -> void:
	if pulse_timer > 0.0:
		return
	pulse_timer = 0.42
	is_pulsing = true
	pulse_requested.emit(global_position, facing, world_phase)
	await get_tree().create_timer(0.18).timeout
	if is_instance_valid(self):
		is_pulsing = false

func set_phase(value: int) -> void:
	world_phase = value
	queue_redraw()

func take_damage(amount: int = 1) -> void:
	if invulnerable:
		return
	health = maxi(0, health - amount)
	invulnerable = true
	hurt_timer = 1.0
	velocity.y = -250.0
	velocity.x = -facing * 180.0
	player_hurt.emit()
	queue_redraw()

func heal(amount: int = 1) -> void:
	health = mini(max_health, health + amount)
	queue_redraw()

func _draw() -> void:
	var alpha := 0.45 if invulnerable and int(Time.get_ticks_msec() / 90) % 2 == 0 else 1.0
	var cloak := Color(0.055, 0.14, 0.20, alpha) if world_phase == 0 else Color(0.16, 0.10, 0.28, alpha)
	var gold := Color(0.86, 0.61, 0.25, alpha)
	draw_colored_polygon(PackedVector2Array([Vector2(-15,-43),Vector2(12,-45),Vector2(20,-4),Vector2(2,2),Vector2(-19,-8)]), cloak)
	draw_rect(Rect2(-11,-49,22,27), Color(0.72,0.48,0.29,alpha))
	draw_circle(Vector2(0,-60), 13, Color(0.72,0.48,0.34,alpha))
	draw_arc(Vector2(0,-61), 13, PI, TAU, 16, Color(0.075,0.055,0.06,alpha), 7.0)
	draw_line(Vector2(-8,-45), Vector2(9,-45), gold, 4.0)
	draw_rect(Rect2(-15,-7,12,7), Color(0.12,0.08,0.06,alpha))
	draw_rect(Rect2(4,-7,12,7), Color(0.12,0.08,0.06,alpha))
	var palm := Vector2(facing * 15.0, -31.0)
	draw_circle(palm, 5.0, Color(0.30,0.86,0.91,alpha))
	draw_arc(palm + Vector2(facing*15.0, -1.0), 15.0 if is_pulsing else 7.0, -1.2, 1.2, 18, Color(0.42,0.92,0.93,alpha), 3.0)
	if is_pulsing:
		draw_arc(Vector2(facing*31,-35), 36, -1.0 if facing > 0 else 2.2, 1.0 if facing > 0 else 4.2, 18, Color(0.35,0.88,0.92,0.8), 5.0)
