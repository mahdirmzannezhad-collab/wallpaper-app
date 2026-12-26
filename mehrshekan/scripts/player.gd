extends CharacterBody2D
class_name MehrshekanPlayer

signal pulse_requested(origin: Vector2, facing: int, phase: int)
signal shift_requested
signal player_hurt

const CharacterArt = preload("res://scripts/character_art.gd")
const SPEED := 310.0
const JUMP_VELOCITY := -690.0
const GRAVITY := 1500.0

var facing: int = 1
var world_phase: int = 0
var pulse_timer: float = 0.0
var pulse_visual_timer: float = 0.0
var hurt_timer: float = 0.0
var is_pulsing: bool = false
var health: int = 5
var max_health: int = 5
var invulnerable: bool = false
var visual: Node2D
var companion: Node2D
var camera: Camera2D
var landing_timer: float = 0.0
var camera_trauma: float = 0.0
var camera_clock: float = 0.0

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

	# The in-game hero and cinematic portrait share one code-drawn character rig.
	visual = CharacterArt.new()
	visual.name = "AatrinVisual"
	visual.set_script(CharacterArt)
	visual.call("set_character", CharacterArt.Character.AATRIN)
	visual.scale = Vector2(0.39, 0.39)
	visual.position = Vector2(0, 1)
	add_child(visual)

	# Tarme is a live animated companion, not a decorative image.
	companion = CharacterArt.new()
	companion.name = "TarmeVisual"
	companion.call("set_character", CharacterArt.Character.TARME)
	companion.scale = Vector2(0.38, 0.38)
	companion.position = Vector2(-facing * 45.0, -76.0)
	companion.z_index = 3
	add_child(companion)

	camera = Camera2D.new()
	camera.position = Vector2(0, -90)
	camera.position_smoothing_enabled = true
	camera.position_smoothing_speed = 8.5
	camera.limit_left = 0
	camera.limit_top = 0
	camera.limit_right = 3900
	camera.limit_bottom = 720
	add_child(camera)
	_update_visual()

func _process(delta: float) -> void:
	camera_clock += delta
	if camera_trauma > 0.0:
		camera_trauma = maxf(0.0, camera_trauma - delta * 2.2)
		if is_instance_valid(camera):
			var strength := camera_trauma * 5.5
			camera.offset = Vector2(sin(camera_clock * 47.0) * strength, cos(camera_clock * 59.0) * strength * 0.62)
	elif is_instance_valid(camera):
		camera.offset = Vector2.ZERO

func _physics_process(delta: float) -> void:
	if landing_timer > 0.0:
		landing_timer = maxf(0.0, landing_timer - delta)
	if pulse_timer > 0.0:
		pulse_timer -= delta
	if pulse_visual_timer > 0.0:
		pulse_visual_timer = maxf(0.0, pulse_visual_timer - delta)
		queue_redraw()
	if hurt_timer > 0.0:
		hurt_timer -= delta
		if hurt_timer <= 0.0:
			invulnerable = false

	var was_on_floor := is_on_floor()
	if not is_on_floor():
		velocity.y += GRAVITY * delta
	elif velocity.y > 0.0:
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
	if not was_on_floor and is_on_floor() and velocity.y >= 0.0:
		landing_timer = 0.20
		camera_trauma = maxf(camera_trauma, 0.12)
	_update_visual()

func _update_visual() -> void:
	if not visual:
		return
	visual.call("set_facing", facing)
	visual.call("set_phase", world_phase)
	if companion:
		companion.call("set_phase", world_phase)
		companion.position = Vector2(-facing * 47.0, -78.0 + sin(Time.get_ticks_msec() / 310.0) * 3.4)
	if invulnerable:
		visual.call("set_motion", "hurt")
	elif landing_timer > 0.0:
		visual.call("set_motion", "land")
	elif is_pulsing:
		visual.call("set_motion", "cast")
	elif not is_on_floor():
		visual.call("set_motion", "jump" if velocity.y < 0.0 else "fall")
	elif absf(velocity.x) > 28.0:
		visual.call("set_motion", "run")
	else:
		visual.call("set_motion", "idle")

func _emit_pulse() -> void:
	if pulse_timer > 0.0:
		return
	pulse_timer = 0.42
	pulse_visual_timer = 0.34
	camera_trauma = maxf(camera_trauma, 0.10)
	is_pulsing = true
	if visual:
		visual.call("set_motion", "cast")
	pulse_requested.emit(global_position, facing, world_phase)
	await get_tree().create_timer(0.22).timeout
	if is_instance_valid(self):
		is_pulsing = false
		_update_visual()

func set_phase(value: int) -> void:
	world_phase = value
	if visual:
		visual.call("set_phase", value)

func take_damage(amount: int = 1) -> void:
	if invulnerable:
		return
	health = maxi(0, health - amount)
	invulnerable = true
	camera_trauma = 0.72
	hurt_timer = 1.0
	velocity.y = -250.0
	velocity.x = -facing * 180.0
	player_hurt.emit()
	_update_visual()

func heal(amount: int = 1) -> void:
	health = mini(max_health, health + amount)

func _draw() -> void:
	if pulse_visual_timer <= 0.0:
		return
	var progress := 1.0 - pulse_visual_timer / 0.34
	var tint := Color("#70e0d9") if world_phase == 0 else Color("#c29aff")
	var center := Vector2(float(facing) * 42.0, -72.0)
	for wave in range(3):
		var radius := 20.0 + progress * 78.0 + float(wave) * 11.0
		var alpha := (1.0 - progress) * (0.42 - float(wave) * 0.09)
		draw_arc(center, radius, -PI * 0.48, PI * 0.48, 32, Color(tint.r,tint.g,tint.b,alpha), 3.2 - float(wave) * 0.6, true)
	for rune in range(5):
		var angle := -PI * 0.42 + float(rune) * PI * 0.21
		var point := center + Vector2(cos(angle),sin(angle)) * (32.0 + progress * 72.0)
		draw_colored_polygon(PackedVector2Array([
			point + Vector2(0,-4), point + Vector2(3,0),
			point + Vector2(0,4), point + Vector2(-3,0)
		]), Color(tint.r,tint.g,tint.b,0.7 * (1.0-progress)))

