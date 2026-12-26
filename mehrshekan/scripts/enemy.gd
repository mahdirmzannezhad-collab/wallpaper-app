extends CharacterBody2D
class_name MehrshekanEnemy

signal defeated(points: int)

const GRAVITY := 1540.0
const WRAITH_ATLAS: Texture2D = preload("res://assets/enemies/memory_wraith_gameart.png")

var stability: int = 3
var phase: int = 0
var patrol_left: float = 0.0
var patrol_right: float = 0.0
var direction: int = -1
var speed: float = 92.0
var target: Node2D
var active: bool = true
var hit_flash: float = 0.0
var dying: bool = false
var death_timer: float = 0.0
var charge_timer: float = 0.0
var dash_timer: float = 0.0
var stagger_timer: float = 0.0
var attack_cooldown: float = 0.0
var _clock: float = 0.0
var _sprite: AnimatedSprite2D
var _animation_state: String = ""
var _home_y: float = 550.0

func _ready() -> void:
	z_index = 3
	collision_layer = 2
	collision_mask = 0
	var body := CollisionShape2D.new()
	var shape := CapsuleShape2D.new()
	shape.radius = 16.0
	shape.height = 56.0
	body.shape = shape
	body.position.y = -28.0
	add_child(body)
	_home_y = position.y
	_build_visual()

func _build_visual() -> void:
	_sprite = AnimatedSprite2D.new()
	_sprite.name = "WraithSprite"
	_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_sprite.centered = true
	_sprite.position = Vector2.ZERO
	_sprite.offset = Vector2(0.0, -158.0)
	_sprite.scale = Vector2(0.44, 0.44)
	_sprite.sprite_frames = SpriteFrames.new()
	_sprite.sprite_frames.remove_animation("default")
	_add_sprite_animation("hover", [0, 1, 2, 1], 10.0, true)
	_add_sprite_animation("charge", [1, 2, 3, 2], 13.0, true)
	_add_sprite_animation("dissolve", [4, 5, 6, 7], 13.0, false)
	_sprite.animation = "hover"
	_sprite.play()
	_animation_state = "hover"

	var shader := Shader.new()
	shader.code = """
shader_type canvas_item;
void fragment() {
	vec4 c = texture(TEXTURE, UV);
	float hi = max(max(c.r, c.g), c.b);
	float lo = min(min(c.r, c.g), c.b);
	float saturation = hi - lo;
	float luminance = dot(c.rgb, vec3(0.299, 0.587, 0.114));
	// Remove neutral atlas-card pixels including pure white and near-white edges.
	// Saturated violet/teal creature pixels are left intact.
	if (lo > 0.92 && saturation < 0.09) {
		c.a = 0.0;
	}
	COLOR = c;
}
"""
	var material := ShaderMaterial.new()
	material.shader = shader
	_sprite.material = material
	add_child(_sprite)

func _add_sprite_animation(animation_name: String, indices: Array, speed_value: float, loop: bool) -> void:
	_sprite.sprite_frames.add_animation(animation_name)
	_sprite.sprite_frames.set_animation_speed(animation_name, speed_value)
	_sprite.sprite_frames.set_animation_loop(animation_name, loop)
	for index in indices:
		var atlas_frame := AtlasTexture.new()
		atlas_frame.atlas = WRAITH_ATLAS
		var row := floori(float(index) / 4.0)
		atlas_frame.region = Rect2(float(int(index) % 4) * 256.0, float(row) * 512.0, 256.0, 512.0)
		_sprite.sprite_frames.add_frame(animation_name, atlas_frame)

func _set_animation(value: String) -> void:
	if not is_instance_valid(_sprite) or _animation_state == value:
		return
	if not _sprite.sprite_frames.has_animation(value):
		return
	_animation_state = value
	_sprite.play(value)

func _physics_process(delta: float) -> void:
	_clock += delta
	if dying:
		death_timer = minf(0.50, death_timer + delta)
		var progress := death_timer / 0.50
		velocity.x = move_toward(velocity.x, 0.0, 600.0 * delta)
		velocity.y = -135.0 + progress * 82.0
		move_and_slide()
		modulate.a = 1.0 - progress
		rotation = sin(_clock * 18.0) * progress * 0.18
		if death_timer >= 0.50:
			queue_free()
		return
	if not active:
		velocity.x = move_toward(velocity.x, 0.0, 900.0 * delta)
		move_and_slide()
		return

	hit_flash = maxf(0.0, hit_flash - delta)
	attack_cooldown = maxf(0.0, attack_cooldown - delta)
	var target_distance := INF
	var target_dx := 0.0
	if is_instance_valid(target):
		target_dx = target.global_position.x - global_position.x
		target_distance = global_position.distance_to(target.global_position)

	if stagger_timer > 0.0:
		stagger_timer = maxf(0.0, stagger_timer - delta)
		velocity.x = move_toward(velocity.x, 0.0, 720.0 * delta)
		_set_animation("hover")
	elif dash_timer > 0.0:
		dash_timer = maxf(0.0, dash_timer - delta)
		velocity.x = float(direction) * speed * 2.35
		_set_animation("charge")
		if dash_timer <= 0.0:
			attack_cooldown = 1.15
			_set_animation("hover")
	elif charge_timer > 0.0:
		charge_timer = maxf(0.0, charge_timer - delta)
		velocity.x = move_toward(velocity.x, 0.0, 900.0 * delta)
		_set_animation("charge")
		if charge_timer <= 0.0:
			dash_timer = 0.28
	elif target_distance < 230.0 and attack_cooldown <= 0.0:
		if absf(target_dx) > 2.0:
			direction = 1 if target_dx > 0.0 else -1
		charge_timer = 0.34
		velocity.x = move_toward(velocity.x, 0.0, 1000.0 * delta)
		_set_animation("charge")
	else:
		if target_distance > 280.0:
			charge_timer = 0.0
		if global_position.x < patrol_left:
			direction = 1
		elif global_position.x > patrol_right:
			direction = -1
		velocity.x = float(direction) * speed
		_set_animation("hover")

	# Wraiths hover over the route instead of standing on the platform.
	var hover_target := _home_y + sin(_clock * 2.8 + float(int(global_position.x)) * 0.006) * 13.0
	if dash_timer > 0.0 and is_instance_valid(target):
		hover_target = lerpf(hover_target, target.global_position.y - 48.0, 0.40)
	velocity.y = move_toward(velocity.y, clampf((hover_target - global_position.y) * 4.8, -150.0, 150.0), 620.0 * delta)
	move_and_slide()
	if is_instance_valid(_sprite):
		_sprite.flip_h = direction > 0
		_sprite.modulate = Color.WHITE if hit_flash <= 0.0 else Color("#f4ffff")

func set_phase_active(value: bool) -> void:
	active = value
	visible = value
	set_deferred("collision_layer", 2 if value else 0)
	if not value:
		velocity = Vector2.ZERO

func stomp_surface_y() -> float:
	# Reachable top-contact plane for Aatrin's standard jump.
	return global_position.y - 120.0

func defeat_by_stomp() -> bool:
	if not active or dying:
		return false
	stability = 0
	dying = true
	active = false
	set_deferred("collision_layer", 0)
	set_deferred("collision_mask", 0)
	_set_animation("dissolve")
	defeated.emit(150)
	return true

func absorb_pulse(strength: int = 1) -> void:
	# Both playable characters share this three-hit pulse rule.
	if not active or dying:
		return
	stability = maxi(0, stability - maxi(1, strength))
	hit_flash = 0.24
	charge_timer = 0.0
	dash_timer = 0.0
	stagger_timer = 0.16
	velocity.x = -float(direction) * 48.0
	attack_cooldown = maxf(attack_cooldown, 0.55)
	if stability <= 0:
		dying = true
		active = false
		set_deferred("collision_layer", 0)
		set_deferred("collision_mask", 0)
		stagger_timer = 0.0
		_set_animation("dissolve")
		defeated.emit(100)
	else:
		_set_animation("hover")
