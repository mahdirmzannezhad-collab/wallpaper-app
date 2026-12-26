extends CharacterBody2D
class_name MehrshekanPlayer

signal pulse_requested(origin: Vector2, facing: int, phase: int)
signal shift_requested
signal player_hurt
signal character_switched(character_name: String)

const CharacterArt = preload("res://scripts/character_art.gd")
const WALK_SPEED := 278.0
const FLIGHT_SPEED := 278.0
const JUMP_VELOCITY := -710.0
const GRAVITY := 1480.0
const MAX_FALL_SPEED := 780.0
const COYOTE_WINDOW := 0.18
const JUMP_BUFFER_WINDOW := 0.20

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
var coyote_timer: float = 0.0
var jump_buffer_timer: float = 0.0
var switch_cooldown: float = 0.0
var is_flying_mode: bool = false
var body_shape: CollisionShape2D
var capsule: CapsuleShape2D
var previous_physics_position: Vector2 = Vector2.ZERO

func _ready() -> void:
	previous_physics_position = global_position
	z_index = 4
	collision_layer = 1
	collision_mask = 1
	floor_snap_length = 14.0
	floor_max_angle = deg_to_rad(52.0)
	floor_stop_on_slope = true
	body_shape = CollisionShape2D.new()
	capsule = CapsuleShape2D.new()
	capsule.radius = 17.0
	capsule.height = 54.0
	body_shape.shape = capsule
	body_shape.position.y = -27.0
	add_child(body_shape)

	visual = CharacterArt.new()
	visual.name = "AatrinVisual"
	visual.call("set_character", CharacterArt.Character.AATRIN)
	visual.scale = Vector2(0.56, 0.56)
	visual.position = Vector2(0.0, 1.0)
	add_child(visual)

	companion = CharacterArt.new()
	companion.name = "TarmeVisual"
	companion.call("set_character", CharacterArt.Character.TARME)
	companion.scale = Vector2(0.96, 0.96)
	companion.position = Vector2(-facing * 45.0, -76.0)
	companion.z_index = 3
	add_child(companion)

	camera = Camera2D.new()
	camera.position = Vector2(0.0, -58.0)
	camera.position_smoothing_enabled = true
	camera.position_smoothing_speed = 7.5
	camera.limit_left = -80
	camera.limit_top = -140
	camera.limit_right = 4380
	# The former 720px bottom limit pinned the camera to the bottom of the screen.
	# The camera now follows the hero vertically, keeping the ground above touch controls.
	camera.limit_bottom = 1240
	add_child(camera)
	camera.make_current()
	_update_visual()

func _process(delta: float) -> void:
	camera_clock += delta
	switch_cooldown = maxf(0.0, switch_cooldown - delta)
	var target_offset := Vector2(float(facing) * 58.0, -55.0 + clampf(velocity.y * 0.075, -30.0, 34.0))
	if camera_trauma > 0.0:
		camera_trauma = maxf(0.0, camera_trauma - delta * 2.4)
		var strength := camera_trauma * 5.0
		target_offset += Vector2(sin(camera_clock * 43.0) * strength, cos(camera_clock * 57.0) * strength * 0.6)
	if is_instance_valid(camera):
		camera.offset = camera.offset.lerp(target_offset, 1.0 - exp(-delta * 8.0))

func _physics_process(delta: float) -> void:
	previous_physics_position = global_position
	landing_timer = maxf(0.0, landing_timer - delta)
	pulse_timer = maxf(0.0, pulse_timer - delta)
	pulse_visual_timer = maxf(0.0, pulse_visual_timer - delta)
	hurt_timer = maxf(0.0, hurt_timer - delta)
	if hurt_timer <= 0.0:
		invulnerable = false
	if pulse_visual_timer > 0.0:
		queue_redraw()

	if Input.is_action_just_pressed("switch_character"):
		switch_character()
	if Input.is_action_just_pressed("pulse"):
		_emit_pulse()
	if Input.is_action_just_pressed("world_shift"):
		shift_requested.emit()

	var axis := Input.get_axis("move_left", "move_right")
	if absf(axis) > 0.08:
		facing = 1 if axis > 0.0 else -1
	var on_floor_before_move := is_on_floor()
	var horizontal_speed := FLIGHT_SPEED if is_flying_mode else WALK_SPEED
	var acceleration := 1550.0 if is_flying_mode else (1880.0 if on_floor_before_move else 980.0)
	var deceleration := 2250.0 if on_floor_before_move else 950.0
	var target_x := axis * horizontal_speed
	velocity.x = move_toward(velocity.x, target_x, (acceleration if absf(axis) > 0.08 else deceleration) * delta)

	if is_flying_mode:
		# Tarme is an actual alternate traversal character: hold jump to climb,
		# release to glide, or hold down to descend through open air.
		var vertical_target := 0.0
		if Input.is_action_pressed("jump"):
			vertical_target = -270.0
		elif Input.is_action_pressed("move_down"):
			vertical_target = 260.0
		velocity.y = move_toward(velocity.y, vertical_target, 1020.0 * delta)
		velocity.y = clampf(velocity.y, -340.0, 340.0)
	else:
		if on_floor_before_move:
			coyote_timer = COYOTE_WINDOW
		else:
			coyote_timer = maxf(0.0, coyote_timer - delta)
		if Input.is_action_just_pressed("jump"):
			jump_buffer_timer = JUMP_BUFFER_WINDOW
		else:
			jump_buffer_timer = maxf(0.0, jump_buffer_timer - delta)

		if not on_floor_before_move:
			var gravity_scale := 0.72 if velocity.y < 0.0 and Input.is_action_pressed("jump") else 1.0
			velocity.y = minf(MAX_FALL_SPEED, velocity.y + GRAVITY * gravity_scale * delta)
		elif velocity.y > 0.0:
			velocity.y = 0.0

		if jump_buffer_timer > 0.0 and coyote_timer > 0.0:
			velocity.y = JUMP_VELOCITY
			jump_buffer_timer = 0.0
			coyote_timer = 0.0
		if Input.is_action_just_released("jump") and velocity.y < -160.0:
			velocity.y *= 0.55

	move_and_slide()
	var on_floor_after_move := is_on_floor()
	if not on_floor_before_move and on_floor_after_move and velocity.y >= 0.0:
		landing_timer = 0.16
		camera_trauma = maxf(camera_trauma, 0.11)
	if on_floor_after_move:
		coyote_timer = COYOTE_WINDOW
	_update_visual()

func switch_character() -> void:
	if switch_cooldown > 0.0 or invulnerable:
		return
	switch_cooldown = 0.62
	is_flying_mode = not is_flying_mode
	if is_flying_mode:
		visual.call("set_character", CharacterArt.Character.TARME)
		visual.scale = Vector2(0.96, 0.96)
		visual.position = Vector2(0.0, -6.0)
		companion.visible = false
		capsule.radius = 14.0
		capsule.height = 30.0
		body_shape.position.y = -15.0
		coyote_timer = 0.0
		jump_buffer_timer = 0.0
		velocity.y = -140.0
		character_switched.emit("ترمه")
	else:
		visual.call("set_character", CharacterArt.Character.AATRIN)
		visual.scale = Vector2(0.56, 0.56)
		visual.position = Vector2(0.0, 1.0)
		companion.visible = true
		capsule.radius = 17.0
		capsule.height = 54.0
		body_shape.position.y = -27.0
		velocity.y = clampf(velocity.y, -250.0, 250.0)
		character_switched.emit("آترین")
	_update_visual()

func _update_visual() -> void:
	if not is_instance_valid(visual):
		return
	visual.call("set_facing", facing)
	visual.call("set_phase", world_phase)
	if is_instance_valid(companion):
		companion.call("set_phase", world_phase)
		companion.position = Vector2(-facing * 47.0, -78.0 + sin(Time.get_ticks_msec() / 310.0) * 3.4)

	if invulnerable:
		visual.call("set_motion", "hurt")
	elif landing_timer > 0.0:
		visual.call("set_motion", "land")
	elif is_pulsing:
		visual.call("set_motion", "cast")
	elif is_flying_mode:
		visual.call("set_motion", "run" if absf(velocity.x) > 18.0 or absf(velocity.y) > 36.0 else "idle")
	elif not is_on_floor():
		visual.call("set_motion", "jump" if velocity.y < 0.0 else "fall")
	elif absf(velocity.x) > 24.0:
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
	if is_instance_valid(visual):
		visual.call("set_motion", "cast")
	pulse_requested.emit(global_position, facing, world_phase)
	await get_tree().create_timer(0.22).timeout
	if is_instance_valid(self):
		is_pulsing = false
		_update_visual()

func set_phase(value: int) -> void:
	world_phase = clampi(value, 0, 1)
	if is_instance_valid(visual):
		visual.call("set_phase", world_phase)
	if is_instance_valid(companion):
		companion.call("set_phase", world_phase)

func take_damage(amount: int = 1) -> void:
	if invulnerable:
		return
	health = maxi(0, health - amount)
	invulnerable = true
	camera_trauma = 0.72
	hurt_timer = 1.0
	velocity.y = -260.0
	velocity.x = -facing * 210.0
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
		draw_arc(center, radius, -PI * 0.48, PI * 0.48, 32, Color(tint.r, tint.g, tint.b, alpha), 3.2 - float(wave) * 0.6, true)
	for mote in range(9):
		var angle := -PI * 0.48 + float(mote) * PI * 0.12
		var distance := 30.0 + progress * 76.0
		var point := center + Vector2(cos(angle), sin(angle)) * distance
		var mote_alpha := 0.68 * (1.0 - progress)
		draw_circle(point, 1.8 + float(mote % 3) * 0.45,
			Color(tint.r, tint.g, tint.b, mote_alpha))
