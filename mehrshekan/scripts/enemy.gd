extends CharacterBody2D
class_name MehrshekanEnemy

signal defeated(points: int)

const GRAVITY := 1500.0
const WRAITH_ATLAS: Texture2D = preload("res://assets/enemies/memory_wraith_atlas.jpg")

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
var _sprite: AnimatedSprite2D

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
	_build_visual()

func _build_visual() -> void:
	_sprite = AnimatedSprite2D.new()
	_sprite.name = "WraithSprite"
	_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_sprite.position = Vector2.ZERO
	_sprite.offset = Vector2(0.0, -166.0)
	_sprite.scale = Vector2(0.16, 0.16)
	_sprite.sprite_frames = SpriteFrames.new()
	_sprite.sprite_frames.remove_animation("default")
	_add_sprite_animation("hover", [0, 1, 2, 1], 8.0)
	_add_sprite_animation("charge", [2, 3, 2], 9.0)
	_add_sprite_animation("dissolve", [4, 5, 6, 7], 11.0)
	_sprite.animation = "hover"
	_sprite.play()
	var shader := Shader.new()
	shader.code = """
shader_type canvas_item;
void fragment() {
	vec4 c = texture(TEXTURE, UV);
	if (c.r > 0.56 && c.b > 0.22 && c.g < 0.19 && c.r - c.g > 0.42 && c.b - c.g > 0.22 && c.r > c.b * 1.25) {
		c.a = 0.0;
	}
	COLOR = c;
}
"""
	var material := ShaderMaterial.new()
	material.shader = shader
	_sprite.material = material
	add_child(_sprite)

func _add_sprite_animation(animation_name: String, indices: Array, speed_value: float) -> void:
	_sprite.sprite_frames.add_animation(animation_name)
	_sprite.sprite_frames.set_animation_speed(animation_name, speed_value)
	_sprite.sprite_frames.set_animation_loop(animation_name, animation_name != "dissolve")
	for index in indices:
		var atlas_frame := AtlasTexture.new()
		atlas_frame.atlas = WRAITH_ATLAS
		var row := floori(float(index) / 4.0)
		atlas_frame.region = Rect2(float(int(index) % 4) * 256.0, float(row) * 512.0, 256.0, 512.0)
		_sprite.sprite_frames.add_frame(animation_name, atlas_frame)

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
	if is_instance_valid(_sprite):
		_sprite.flip_h = direction > 0
		_sprite.modulate = Color("#c6f7f5") if hit_flash > 0.0 else Color.WHITE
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
		if is_instance_valid(_sprite):
			_sprite.animation = "dissolve"
			_sprite.play("dissolve")
		defeated.emit(100)
	queue_redraw()

func _draw() -> void:
	var accent := Color("#87e4df") if phase == 0 else Color("#d3a0ff")
	if hit_flash > 0.0:
		accent = Color.WHITE
	var death_progress := clampf(death_timer / 0.48, 0.0, 1.0) if dying else 0.0
	for ring in range(4, 0, -1):
		var radius := 24.0 + float(ring) * 7.0 + sin(_clock * 2.4 + float(ring)) * 1.4 + death_progress * 24.0
		var ring_alpha := 0.045 + death_progress * 0.11
		draw_arc(Vector2(0, -30), radius, 0.2, TAU - 0.2, 36, Color(accent.r, accent.g, accent.b, ring_alpha), 3.0 + float(ring) * 0.7, true)
	draw_circle(Vector2(0, -30), 35.0, Color(accent.r, accent.g, accent.b, 0.035))
