extends Node2D
class_name MehrshekanCharacterArt

enum Character { AATRIN, RASTA, MAHDOKHT, VARDAN, TARME }

const AATRIN_ATLAS: Texture2D = preload("res://assets/characters/aatrin_sprite_atlas.jpg")
const AATRIN_RUN_ATLAS: Texture2D = preload("res://assets/characters/aatrin_run_cycle.jpg")
const RASTA_ATLAS: Texture2D = preload("res://assets/characters/rasta_portrait.jpg")
const TARME_ATLAS: Texture2D = preload("res://assets/characters/tarme_sprite_atlas.jpg")
const STORY_NPC_ATLAS: Texture2D = preload("res://assets/characters/story_npc_atlas_magenta.jpg")

var character_id: int = Character.AATRIN
var motion: String = "idle"
var expression: String = "neutral"
var facing: int = 1
var world_phase: int = 0
var speaking: bool = false

var _clock: float = 0.0
var _animated: AnimatedSprite2D
var _base_scale: Vector2 = Vector2.ONE
var _base_offset: Vector2 = Vector2.ZERO

func _ready() -> void:
	_rebuild_visual()
	set_process(true)

func _process(delta: float) -> void:
	_clock += delta
	if not is_instance_valid(_animated):
		return
	var bob := 0.0
	var tilt := 0.0
	if motion == "run":
		bob = absf(sin(_clock * 13.0)) * -3.2
		tilt = sin(_clock * 13.0) * 0.025
	elif motion == "idle" or motion == "talk":
		bob = sin(_clock * 2.6) * 1.8
		tilt = sin(_clock * 1.2) * 0.008
	elif character_id == Character.TARME:
		bob = sin(_clock * 4.2) * 4.0
		tilt = sin(_clock * 3.0) * 0.035
	_animated.position.y = bob
	_animated.offset = Vector2(0.0, -168.0) if character_id == Character.AATRIN and motion == "run" else _base_offset
	_animated.rotation = tilt * float(facing)
	if speaking and motion == "talk":
		_animated.scale = Vector2(_base_scale.x, _base_scale.y * (1.0 + sin(_clock * 15.0) * 0.012))
	else:
		_animated.scale = _base_scale

func set_character(value: int) -> void:
	character_id = clampi(value, Character.AATRIN, Character.TARME)
	if is_node_ready():
		_rebuild_visual()

func set_motion(value: String) -> void:
	if motion == value:
		return
	motion = value
	_refresh_animation()

func set_expression(value: String) -> void:
	expression = value
	if not is_instance_valid(_animated):
		return
	match expression:
		"sad", "worried":
			_animated.modulate = Color(0.88, 0.91, 1.0, 1.0)
		"angry", "determined":
			_animated.modulate = Color(1.0, 0.93, 0.84, 1.0)
		_:
			_animated.modulate = Color.WHITE

func set_facing(value: int) -> void:
	facing = -1 if value < 0 else 1
	if is_instance_valid(_animated):
		_animated.flip_h = facing < 0

func set_phase(value: int) -> void:
	world_phase = clampi(value, 0, 1)
	_refresh_animation()

func set_talking(value: bool) -> void:
	speaking = value
	if speaking and motion == "idle":
		set_motion("talk")
	elif not speaking and motion == "talk":
		set_motion("idle")

func _rebuild_visual() -> void:
	if is_instance_valid(_animated):
		remove_child(_animated)
		_animated.queue_free()
	_animated = AnimatedSprite2D.new()
	_animated.name = "CharacterSprite"
	_animated.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_animated.sprite_frames = _build_frames()
	_animated.centered = true
	_animated.flip_h = facing < 0
	_animated.position = Vector2.ZERO
	_animated.material = _build_key_material(_key_mode())
	match character_id:
		Character.AATRIN:
			_base_scale = Vector2.ONE
			_base_offset = Vector2(0.0, -151.0)
		Character.RASTA:
			_base_scale = Vector2(0.34, 0.34)
			_base_offset = Vector2(0.0, -438.0)
		Character.MAHDOKHT, Character.VARDAN:
			_base_scale = Vector2(0.34, 0.34)
			_base_offset = Vector2(0.0, -420.0)
		Character.TARME:
			_base_scale = Vector2(0.38, 0.38)
			_base_offset = Vector2(0.0, -164.0)
	_animated.scale = _base_scale
	_animated.offset = _base_offset
	add_child(_animated)
	_refresh_animation()
	set_expression(expression)

func _build_frames() -> SpriteFrames:
	var frames := SpriteFrames.new()
	if frames.has_animation("default"):
		frames.remove_animation("default")
	match character_id:
		Character.AATRIN:
			_add_animation(frames, "idle", AATRIN_ATLAS, [_aatrin_region(0), _aatrin_region(1)], 2.0)
			_add_animation(frames, "talk", AATRIN_ATLAS, [_aatrin_region(0), _aatrin_region(1)], 3.0)
			_add_animation(frames, "run", AATRIN_RUN_ATLAS, [_aatrin_run_region(0), _aatrin_run_region(1), _aatrin_run_region(2), _aatrin_run_region(3), _aatrin_run_region(4), _aatrin_run_region(5), _aatrin_run_region(6), _aatrin_run_region(7)], 10.0)
			_add_animation(frames, "jump", AATRIN_ATLAS, [_aatrin_region(3)], 1.0)
			_add_animation(frames, "fall", AATRIN_ATLAS, [_aatrin_region(4)], 1.0)
			_add_animation(frames, "land", AATRIN_ATLAS, [_aatrin_region(5), _aatrin_region(8)], 5.0)
			_add_animation(frames, "cast", AATRIN_ATLAS, [_aatrin_region(6)], 1.0)
			_add_animation(frames, "hurt", AATRIN_ATLAS, [_aatrin_region(7)], 1.0)
			_add_animation(frames, "attack", AATRIN_ATLAS, [_aatrin_region(9)], 1.0)
			_add_animation(frames, "thought", AATRIN_ATLAS, [_aatrin_region(10)], 1.0)
		Character.RASTA:
			var rasta_region := Rect2(0.0, 0.0, 1024.0, 1024.0)
			for anim_name in ["idle", "talk", "run", "jump", "fall", "land", "cast", "hurt", "attack", "thought"]:
				_add_animation(frames, anim_name, RASTA_ATLAS, [rasta_region], 1.0)
		Character.MAHDOKHT, Character.VARDAN:
			var npc_region := Rect2(0.0 if character_id == Character.MAHDOKHT else 512.0, 0.0, 512.0, 1024.0)
			for anim_name in ["idle", "talk", "run", "jump", "fall", "land", "cast", "hurt", "attack", "thought"]:
				_add_animation(frames, anim_name, STORY_NPC_ATLAS, [npc_region], 1.0)
		Character.TARME:
			_add_animation(frames, "idle", TARME_ATLAS, [_tarme_region(0), _tarme_region(1), _tarme_region(2)], 7.0)
			_add_animation(frames, "talk", TARME_ATLAS, [_tarme_region(5), _tarme_region(1)], 5.0)
			_add_animation(frames, "run", TARME_ATLAS, [_tarme_region(3), _tarme_region(0), _tarme_region(3), _tarme_region(1)], 8.0)
			_add_animation(frames, "jump", TARME_ATLAS, [_tarme_region(3)], 1.0)
			_add_animation(frames, "fall", TARME_ATLAS, [_tarme_region(2)], 1.0)
			_add_animation(frames, "land", TARME_ATLAS, [_tarme_region(4)], 1.0)
			_add_animation(frames, "cast", TARME_ATLAS, [_tarme_region(6)], 1.0)
			_add_animation(frames, "hurt", TARME_ATLAS, [_tarme_region(6)], 1.0)
			_add_animation(frames, "attack", TARME_ATLAS, [_tarme_region(2)], 1.0)
			_add_animation(frames, "thought", TARME_ATLAS, [_tarme_region(4)], 1.0)
			_add_animation(frames, "shadow", TARME_ATLAS, [_tarme_region(7)], 1.0)
	return frames

func _add_animation(frames: SpriteFrames, animation_name: String, texture: Texture2D, regions: Array, speed: float) -> void:
	frames.add_animation(animation_name)
	frames.set_animation_speed(animation_name, speed)
	frames.set_animation_loop(animation_name, true)
	for region in regions:
		var atlas_frame := AtlasTexture.new()
		atlas_frame.atlas = texture
		atlas_frame.region = region
		frames.add_frame(animation_name, atlas_frame)

func _aatrin_region(index: int) -> Rect2:
	var cell_h := 1024.0 / 3.0
	return Rect2(float(index % 4) * 256.0, float(int(index / 4)) * cell_h, 256.0, cell_h)

func _aatrin_run_region(index: int) -> Rect2:
	return Rect2(float(index % 4) * 256.0, float(int(index / 4)) * 512.0, 256.0, 512.0)

func _tarme_region(index: int) -> Rect2:
	return Rect2(float(index % 4) * 256.0, float(int(index / 4)) * 512.0, 256.0, 512.0)

func _key_mode() -> int:
	if character_id == Character.TARME:
		return 2
	if character_id == Character.AATRIN:
		return 3
	if character_id == Character.RASTA or character_id == Character.MAHDOKHT or character_id == Character.VARDAN:
		return 1
	return 0

func _build_key_material(mode: int) -> ShaderMaterial:
	var shader := Shader.new()
	shader.code = """
shader_type canvas_item;
uniform int key_mode = 0;
void fragment() {
	vec4 texel = texture(TEXTURE, UV);
	float hi = max(max(texel.r, texel.g), texel.b);
	float lo = min(min(texel.r, texel.g), texel.b);
	float saturation = hi - lo;
	float luminance = dot(texel.rgb, vec3(0.299, 0.587, 0.114));
	if (key_mode == 0 || key_mode == 3) {
		if (saturation < 0.075 && luminance > 0.62) {
			texel.a = 0.0;
		}
	}
	if (key_mode == 1 || key_mode == 3) {
		if (texel.r > 0.56 && texel.b > 0.22 && texel.g < 0.19 && texel.r - texel.g > 0.42 && texel.b - texel.g > 0.22 && texel.r > texel.b * 1.25) {
			texel.a = 0.0;
		}
	} else if (key_mode == 2) {
		if (saturation < 0.19 && luminance > 0.085 && luminance < 0.25 && hi < 0.29) {
			texel.a = 0.0;
		}
	}
	COLOR = texel;
}
"""
	var material := ShaderMaterial.new()
	material.shader = shader
	material.set_shader_parameter("key_mode", mode)
	return material

func _refresh_animation() -> void:
	if not is_instance_valid(_animated):
		return
	var next_animation := motion
	if not _animated.sprite_frames.has_animation(next_animation):
		next_animation = "idle"
	if character_id == Character.TARME and world_phase == 1 and motion == "idle":
		next_animation = "shadow"
	if _animated.animation != next_animation:
		_animated.play(next_animation)
	elif not _animated.is_playing():
		_animated.play(next_animation)
