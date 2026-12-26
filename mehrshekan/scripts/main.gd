extends Node2D

const PlayerSceneScript = preload("res://scripts/player.gd")
const EnemySceneScript = preload("res://scripts/enemy.gd")
const ShardSceneScript = preload("res://scripts/collectible.gd")
const CinematicScript = preload("res://scripts/cinematic_dialogue.gd")
const SealPylonScript = preload("res://scripts/seal_pylon.gd")
const ChapterOneDialogue = preload("res://scripts/dialogue/chapter_one_intro.gd")
const WorldAtmosphere = preload("res://scripts/world_atmosphere.gd")
const MainMenuScript = preload("res://scripts/main_menu.gd")
const CharacterArt = preload("res://scripts/character_art.gd")
const AZARKUH_BACKGROUND: Texture2D = preload("res://assets/backgrounds/azarkuh_hq.jpg")
const PLATFORM_ATLAS: Texture2D = preload("res://assets/tiles/azarkuh_platform_strip.jpg")
const WORLD_PROPS_ATLAS: Texture2D = preload("res://assets/props/azarkuh_world_props.jpg")

const LEVEL_END := 3680.0
const REQUIRED_SHARDS := 3
const SHIFT_COST := 24.0
const SHIFT_REGEN := 16.0

var player: MehrshekanPlayer
var cinematic: MehrshekanCinematicDialogue
var main_menu: MehrshekanMainMenu
var started: bool = false
var mahdokht_npc: Node2D
var vardan_npc: Node2D
var vardan_revealed: bool = false
var interaction_button: Button
var character_switch_button: Button
var flight_down_button: Button
var objective_label: Label
var journal_panel: PanelContainer
var journal_text: Label
var has_met_mahdokht: bool = false
var mahdokht_followup_done: bool = false
var followup_choice: String = "ask_rasta_choice"
var journal_memories: Array[String] = []
var background_scroll_position: Vector2 = Vector2(-315.0, -150.0)
var vardan_confronted: bool = false
var finale_started: bool = false
var finish_after_cinematic: bool = false
var selected_response: String = "seek_rasta"
var mahdokht_clue: String = "ask_hidden_list"
var enemies: Array[MehrshekanEnemy] = []
var shards: Array[MehrshekanMemoryShard] = []
var seal_pylons: Array = []
var pylon_count: int = 0
var background_layer: CanvasLayer
var background_texture_rect: TextureRect
var phase_flash_rect: ColorRect
var phase: int = 0
var phase_energy: float = 100.0
var memory_count: int = 0
var defeated_count: int = 0
var elapsed: float = 0.0
var paused: bool = false
var finished: bool = false
var hud_label: Label
var message_label: Label
var dialogue_panel: PanelContainer
var dialogue_text: Label
var dialogue_button: Button
var result_panel: PanelContainer
var controls_root: Control
var save := ConfigFile.new()
var saved_best: int = 0
var player_start := Vector2(115, 590)

func _ready() -> void:
	_load_save()
	_build_background()
	_build_world_props()
	_build_level()
	_build_player()
	_build_story_npc()
	_build_hud()
	if controls_root:
		controls_root.visible = false
	if player:
		player.set_physics_process(false)
		player.set_process(false)
	for enemy in enemies:
		if is_instance_valid(enemy):
			enemy.set_physics_process(false)
			enemy.set_process(false)
	_show_title_menu()
	queue_redraw()

func _show_title_menu() -> void:
	main_menu = MainMenuScript.new() as MehrshekanMainMenu
	add_child(main_menu)
	main_menu.start_pressed.connect(_on_title_menu_started, CONNECT_ONE_SHOT)

func _on_title_menu_started() -> void:
	started = true
	if main_menu and is_instance_valid(main_menu):
		main_menu.queue_free()
	main_menu = null
	if controls_root:
		controls_root.visible = true
	if player:
		player.set_physics_process(true)
		player.set_process(true)
	for enemy in enemies:
		if is_instance_valid(enemy):
			enemy.set_physics_process(true)
			enemy.set_process(true)
	_show_intro()

func _process(delta: float) -> void:
	if not started or paused or finished:
		return
	elapsed += delta
	if phase == 0:
		phase_energy = minf(100.0, phase_energy + SHIFT_REGEN * delta)
	if player:
		if player.global_position.y > 850.0:
			player.global_position = player_start
			player.velocity = Vector2.ZERO
			player.take_damage(1)
		if player.health <= 0:
			_show_result(false)
			return
		_update_story_interaction()
		if player.global_position.x >= LEVEL_END:
			if not has_met_mahdokht:
				player.global_position.x = LEVEL_END - 90.0
				player.velocity.x = 0.0
				_show_message("پیش از ورود به دروازه، با ماه‌دخت در خرابه‌های آذرکوه صحبت کن.")
			elif memory_count < REQUIRED_SHARDS:
				player.global_position.x = LEVEL_END - 90.0
				player.velocity.x = 0.0
				_show_message("مُهر نام هنوز تاریک است؛ سه پژواک خاطره دیگر لازم داری.")
			elif not mahdokht_followup_done:
				player.global_position.x = LEVEL_END - 90.0
				player.velocity.x = 0.0
				_show_message("پیش از دروازه، نتیجه پژواک‌ها را به ماه‌دخت برسان.")
			elif pylon_count < seal_pylons.size():
				player.global_position.x = LEVEL_END - 90.0
				player.velocity.x = 0.0
				_show_message("سه نشان سنگی را به ترتیب روشن، سایه، روشن با پالس نور فعال کن.")
			elif not vardan_confronted:
				if is_instance_valid(vardan_npc):
					vardan_npc.call("set_talking", true)
					vardan_npc.call("set_expression", "worried")
				vardan_confronted = true
				_save_story_state()
				_play_cinematic(ChapterOneDialogue.get_vardan_lines(mahdokht_clue, followup_choice))
			elif not finale_started:
				finale_started = true
				finish_after_cinematic = true
				_save_story_state()
				_play_cinematic(ChapterOneDialogue.get_seal_reveal_lines(selected_response, mahdokht_clue))
		_update_hud()
		_check_enemy_contact()
	_update_background_scroll(delta)
	queue_redraw()

func _unhandled_input(event: InputEvent) -> void:
	if started and event.is_action_pressed("pause") and not finished:
		_toggle_pause()

func _build_background() -> void:
	background_layer = CanvasLayer.new()
	background_layer.layer = -20
	add_child(background_layer)
	background_texture_rect = _make_background_strip()
	background_texture_rect.position = Vector2(-315.0, _background_vertical_offset())
	background_scroll_position = background_texture_rect.position
	background_layer.add_child(background_texture_rect)
	var background_shade := ColorRect.new()
	background_shade.color = Color(0.012, 0.022, 0.041, 0.12)
	background_shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	background_shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	background_layer.add_child(background_shade)
	var atmosphere := WorldAtmosphere.new()
	atmosphere.z_index = -7
	atmosphere.set_phase(phase)
	add_child(atmosphere)
	_update_background_tint()

func _make_background_strip() -> TextureRect:
	var strip := TextureRect.new()
	strip.texture = AZARKUH_BACKGROUND
	strip.position = Vector2.ZERO
	var viewport_size := get_viewport_rect().size
	var strip_width := viewport_size.x + 630.0
	strip.size = Vector2(strip_width, strip_width * 9.0 / 16.0)
	strip.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	strip.stretch_mode = TextureRect.STRETCH_SCALE
	strip.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	strip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return strip

func _background_vertical_offset() -> float:
	var viewport_size := get_viewport_rect().size
	var image_height := (viewport_size.x + 630.0) * 9.0 / 16.0
	return (viewport_size.y - image_height) * 0.5

func _update_background_scroll(delta: float) -> void:
	if not is_instance_valid(background_texture_rect):
		return
	var world_x := player.global_position.x if is_instance_valid(player) else player_start.x
	var travel := clampf(world_x - player_start.x, 0.0, LEVEL_END - player_start.x)
	var target_x := -315.0 - travel * 0.085
	var player_y := player.global_position.y if is_instance_valid(player) else player_start.y
	var target_y := _background_vertical_offset() - clampf(player_y - player_start.y, -170.0, 170.0) * 0.035
	var blend := 1.0 - exp(-delta * 5.5)
	background_scroll_position = background_scroll_position.lerp(Vector2(target_x, target_y), blend)
	background_texture_rect.position = background_scroll_position

func _update_background_tint() -> void:
	var tint := Color(0.78, 0.75, 0.94, 1.0) if phase == 1 else Color(1.0, 0.96, 0.87, 1.0)
	if is_instance_valid(background_texture_rect):
		background_texture_rect.modulate = tint

func _build_level() -> void:
	# Six ground islands create meaningful gaps and landing choices.
	_add_platform(0, 720, 700, 110, -1, Color.WHITE)
	_add_platform(790, 720, 480, 110, -1, Color.WHITE)
	_add_platform(1365, 720, 445, 110, -1, Color.WHITE)
	_add_platform(1905, 720, 485, 110, -1, Color.WHITE)
	_add_platform(2490, 720, 500, 110, -1, Color.WHITE)
	_add_platform(3090, 720, 840, 110, -1, Color.WHITE)

	# Ledges alternate between the two worlds.
	_add_platform(430, 575, 170, 24, 0, Color.WHITE)
	_add_platform(700, 500, 160, 24, 1, Color.WHITE)
	_add_platform(1010, 565, 175, 24, 0, Color.WHITE)
	_add_platform(1285, 505, 165, 24, 1, Color.WHITE)
	_add_platform(1580, 450, 180, 24, 1, Color.WHITE)
	_add_platform(1835, 555, 175, 24, 0, Color.WHITE)
	_add_platform(2145, 485, 180, 24, 1, Color.WHITE)
	_add_platform(2420, 555, 190, 24, 0, Color.WHITE)
	_add_platform(2715, 455, 180, 24, 1, Color.WHITE)
	_add_platform(2995, 535, 190, 24, 0, Color.WHITE)
	_add_platform(3285, 455, 185, 24, 1, Color.WHITE)
	_add_platform(3550, 555, 180, 24, 0, Color.WHITE)

	_add_enemy(Vector2(525, 610), 0, 445, 625)
	_add_enemy(Vector2(1125, 610), 1, 1030, 1210)
	_add_enemy(Vector2(1730, 610), 0, 1640, 1810)
	_add_enemy(Vector2(2270, 610), 1, 2190, 2350)
	_add_enemy(Vector2(2820, 610), 0, 2740, 2925)
	_add_enemy(Vector2(3420, 610), 1, 3320, 3520)

	_add_shard(Vector2(760, 435), 1)
	_add_shard(Vector2(1640, 385), 1)
	_add_shard(Vector2(2790, 390), 1)
	_add_shard(Vector2(1200, 515), 0)
	_add_shard(Vector2(3370, 500), 0)

	_add_seal_pylon(Vector2(980, 650), 0, 1)
	_add_seal_pylon(Vector2(2200, 650), 1, 2)
	_add_seal_pylon(Vector2(3170, 650), 0, 3)
	_update_phase_objects()

func _add_platform(x: float, y: float, w: float, h: float, required_phase: int, tint: Color) -> void:
	var body := StaticBody2D.new()
	body.position = Vector2(x, y)
	body.add_to_group("phase_platforms")
	body.set_meta("required_phase", required_phase)
	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(w, h)
	collision.shape = shape
	collision.one_way_collision = required_phase != -1
	collision.one_way_collision_margin = 12.0
	body.add_child(collision)

	var platform_atlas := AtlasTexture.new()
	platform_atlas.atlas = PLATFORM_ATLAS
	platform_atlas.region = Rect2(0.0, 310.0, 1024.0, 150.0)
	var surface := TextureRect.new()
	surface.name = "StonePlatformTexture"
	surface.texture = platform_atlas
	surface.position = Vector2(-w * 0.5, -h * 0.5)
	surface.size = Vector2(w, maxf(54.0, h * 2.6))
	surface.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	surface.stretch_mode = TextureRect.STRETCH_SCALE
	surface.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	surface.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if required_phase == 1:
		surface.modulate = Color(0.76, 0.82, 1.0, 1.0)
	elif required_phase == 0:
		surface.modulate = Color(1.0, 0.98, 0.87, 1.0)
	else:
		surface.modulate = Color.WHITE
	body.add_child(surface)
	add_child(body)

func _build_world_props() -> void:
	_add_world_prop(0, Vector2(900.0, 590.0), Vector2(0.52, 0.52), -1)
	_add_world_prop(1, Vector2(1500.0, 365.0), Vector2(0.34, 0.34), -2)
	_add_world_prop(2, Vector2(2050.0, 610.0), Vector2(0.46, 0.46), -1)
	_add_world_prop(3, Vector2(2490.0, 625.0), Vector2(0.34, 0.34), -1)
	_add_world_prop(4, Vector2(2860.0, 628.0), Vector2(0.34, 0.34), -1)
	_add_world_prop(5, Vector2(3410.0, 650.0), Vector2(0.42, 0.42), -1)

func _add_world_prop(index: int, world_position: Vector2, prop_scale: Vector2, depth: int) -> void:
	var regions: Array[Rect2] = [
		Rect2(0.0, 0.0, 420.0, 512.0),
		Rect2(420.0, 0.0, 300.0, 512.0),
		Rect2(720.0, 0.0, 304.0, 512.0),
		Rect2(0.0, 512.0, 341.0, 512.0),
		Rect2(341.0, 512.0, 341.0, 512.0),
		Rect2(682.0, 512.0, 342.0, 512.0)
	]
	var atlas := AtlasTexture.new()
	atlas.atlas = WORLD_PROPS_ATLAS
	atlas.region = regions[clampi(index, 0, regions.size() - 1)]
	var prop := Sprite2D.new()
	prop.name = "AzarkuhProp_%d" % index
	prop.texture = atlas
	prop.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	prop.position = world_position
	prop.scale = prop_scale
	prop.z_index = depth
	var shader := Shader.new()
	shader.code = """
shader_type canvas_item;
void fragment() {
	vec4 c = texture(TEXTURE, UV);
	float hi = max(max(c.r, c.g), c.b);
	float lo = min(min(c.r, c.g), c.b);
	float saturation = hi - lo;
	float luminance = dot(c.rgb, vec3(0.299, 0.587, 0.114));
	if (saturation < 0.13 && luminance > 0.56) {
		c.a = 0.0;
	}
	COLOR = c;
}
"""
	var material := ShaderMaterial.new()
	material.shader = shader
	prop.material = material
	add_child(prop)

func _build_player() -> void:
	player = PlayerSceneScript.new() as MehrshekanPlayer
	player.position = player_start
	player.pulse_requested.connect(_on_player_pulse)
	player.shift_requested.connect(_on_world_shift)
	player.player_hurt.connect(_on_player_hurt)
	player.character_switched.connect(_on_player_character_switched)
	add_child(player)
	for enemy in enemies:
		if is_instance_valid(enemy):
			enemy.target = player

func _on_player_character_switched(character_name: String) -> void:
	if character_switch_button:
		character_switch_button.text = "بازگشت به آترین" if player and player.is_flying_mode else "کنترل ترمه"
	if flight_down_button:
		flight_down_button.visible = player != null and player.is_flying_mode
	_show_message("اکنون کنترل %s را در دست داری." % character_name)
	_update_hud()

func _build_story_npc() -> void:
	mahdokht_npc = CharacterArt.new()
	mahdokht_npc.name = "MahdokhtVisual"
	mahdokht_npc.call("set_character", CharacterArt.Character.MAHDOKHT)
	mahdokht_npc.call("set_motion", "idle")
	mahdokht_npc.call("set_expression", "worried")
	mahdokht_npc.position = Vector2(1450, 665)
	mahdokht_npc.scale = Vector2(0.36, 0.36)
	mahdokht_npc.z_index = 2
	add_child(mahdokht_npc)
	vardan_npc = CharacterArt.new()
	vardan_npc.name = "VardanVisual"
	vardan_npc.call("set_character", CharacterArt.Character.VARDAN)
	vardan_npc.call("set_motion", "idle")
	vardan_npc.call("set_expression", "worried")
	vardan_npc.position = Vector2(3540, 665)
	vardan_npc.scale = Vector2(0.40, 0.40)
	vardan_npc.z_index = 2
	vardan_npc.visible = false
	add_child(vardan_npc)

func _add_enemy(pos: Vector2, enemy_phase: int, patrol_min: float, patrol_max: float) -> void:
	var enemy := EnemySceneScript.new() as MehrshekanEnemy
	enemy.position = pos
	enemy.phase = enemy_phase
	enemy.patrol_left = patrol_min
	enemy.patrol_right = patrol_max
	enemy.target = player if player else null
	enemy.defeated.connect(_on_enemy_defeated)
	add_child(enemy)
	enemies.append(enemy)

func _add_shard(pos: Vector2, shard_phase: int) -> void:
	var shard := ShardSceneScript.new() as MehrshekanMemoryShard
	shard.position = pos
	shard.phase = shard_phase
	shard.collected.connect(_on_shard_collected)
	add_child(shard)
	shards.append(shard)

func _add_seal_pylon(pos: Vector2, needed_phase: int, number: int) -> void:
	var pylon = SealPylonScript.new()
	pylon.position = pos
	pylon.configure(number, needed_phase)
	pylon.activated.connect(_on_seal_pylon_activated)
	add_child(pylon)
	seal_pylons.append(pylon)

func _update_story_interaction() -> void:
	if not started or paused or finished or not is_instance_valid(mahdokht_npc) or not player:
		if interaction_button:
			interaction_button.visible = false
		return
	_update_vardan_presence()
	var close_enough := player.global_position.distance_to(mahdokht_npc.global_position) <= 165.0
	var first_meeting := not has_met_mahdokht
	var return_meeting := has_met_mahdokht and memory_count >= REQUIRED_SHARDS and not mahdokht_followup_done
	var can_talk := close_enough and (first_meeting or return_meeting)
	if interaction_button:
		interaction_button.visible = can_talk
		interaction_button.text = "گفت‌وگو" if first_meeting else "گزارش پژواک‌ها"
	if can_talk and Input.is_action_just_pressed("interact"):
		_on_interact_pressed()

func _update_vardan_presence() -> void:
	if not is_instance_valid(vardan_npc):
		return
	var should_show := has_met_mahdokht and mahdokht_followup_done and memory_count >= REQUIRED_SHARDS and pylon_count >= seal_pylons.size() and not finale_started
	if should_show and not vardan_revealed:
		vardan_revealed = true
		vardan_npc.visible = true
	elif not should_show:
		vardan_npc.visible = false
		vardan_revealed = false
	if should_show:
		vardan_npc.modulate = Color(1, 1, 1, 0.98 if phase == 1 else 0.28)

func _on_interact_pressed() -> void:
	if not is_instance_valid(mahdokht_npc) or not player:
		return
	if player.global_position.distance_to(mahdokht_npc.global_position) > 175.0:
		return
	mahdokht_npc.call("set_motion", "talk")
	mahdokht_npc.call("set_talking", true)
	if not has_met_mahdokht:
		has_met_mahdokht = true
		mahdokht_npc.call("set_expression", "sad")
		_save_story_state()
		_update_objective()
		_play_cinematic(ChapterOneDialogue.get_mahdokht_lines(selected_response))
	elif memory_count >= REQUIRED_SHARDS and not mahdokht_followup_done:
		mahdokht_npc.call("set_expression", "worried")
		_play_cinematic(ChapterOneDialogue.get_mahdokht_followup_lines(mahdokht_clue))

func _on_story_choice_selected(choice_id: String) -> void:
	if choice_id.is_empty():
		return
	if choice_id == "seek_rasta" or choice_id == "inspect_tarme":
		selected_response = choice_id
	elif choice_id == "ask_hidden_list" or choice_id == "ask_guardians":
		mahdokht_clue = choice_id
	elif choice_id == "ask_rasta_choice" or choice_id == "ask_mahdokht_fear":
		followup_choice = choice_id
		mahdokht_followup_done = true
	elif choice_id == "vardan_rasta" or choice_id == "vardan_yara":
		followup_choice = choice_id
	_save_story_state()
	_update_objective()
	_update_vardan_presence()

func _save_story_state() -> void:
	save.set_value("story", "intro_choice", selected_response)
	save.set_value("story", "mahdocht_clue", mahdokht_clue)
	save.set_value("story", "mahdocht_met", has_met_mahdokht)
	save.set_value("story", "mahdokht_followup_done", mahdokht_followup_done)
	save.set_value("story", "followup_choice", followup_choice)
	save.set_value("story", "vardan_confronted", vardan_confronted)
	save.set_value("story", "finale_started", finale_started)
	save.save("user://mehrshekan_save.cfg")

func _update_objective() -> void:
	if not objective_label:
		return
	if not has_met_mahdokht:
		objective_label.text = "هدف: از میان خرابه‌ها عبور کن و ماه‌دخت را پیدا کن."
	elif memory_count < REQUIRED_SHARDS:
		objective_label.text = "هدف: سه پژواک را در سکوهای روشن و سایه پیدا کن."
	elif not mahdokht_followup_done:
		objective_label.text = "هدف: به ماه‌دخت برگرد و نتیجه پژواک‌ها را گزارش کن."
	elif pylon_count < seal_pylons.size():
		objective_label.text = "هدف: سه نشان را به ترتیب روشن، سایه، روشن با پالس فعال کن."
	elif not vardan_confronted:
		objective_label.text = "هدف: از پل شکسته عبور کن و نگهبان دروازه را پیدا کن."
	elif not finale_started:
		objective_label.text = "هدف: مُهر نام را باز کن و نام رستا را بخوان."
	else:
		objective_label.text = "هدف: ردّ نام‌های گمشده را دنبال کن."

func _toggle_journal() -> void:
	if not journal_panel or not started or (cinematic and is_instance_valid(cinematic) and cinematic.visible):
		return
	journal_panel.visible = not journal_panel.visible
	paused = journal_panel.visible
	if journal_text:
		var clue_summary := "ماه‌دخت نشانی دفتر زیر برج شرقی را داد." if mahdokht_clue == "ask_hidden_list" else "ماه‌دخت نشان حلقه شکسته با هفت خط را شرح داد."
		journal_text.text = "دفتر آترین\n\n" + objective_label.text + "\n\nسرنخ‌ها:\n• رستا شش سال پیش ناپدید شد؛ اما ترمه هنوز بخشی از صدای او را نگه داشته است.\n• ماه‌دخت فهرستی از نام‌های حذف‌شده را پنهان کرده است.\n• " + clue_summary + "\n• جهان سایه مسیرها و نوشته‌هایی را آشکار می‌کند که در جهان روشن دیده نمی‌شوند.\n• سه پژواک خاطره، مُهر دفتر نام را روشن می‌کنند.\n• سه نشان سنگی به ترتیب جهان روشن، سایه و روشن پاسخ می‌دهند؛ نزدیکشان پالس نور بفرست.\n\nپاسخ آغازین: " + ("جست‌وجوی رستا" if selected_response == "seek_rasta" else "بررسی حافظه ترمه") + "\nپژواک‌های پیدا شده: %d / %d\nنشان‌های فعال: %d / %d" % [memory_count, REQUIRED_SHARDS, pylon_count, seal_pylons.size()]
	if player:
		player.set_physics_process(not paused)
	for enemy in enemies:
		if is_instance_valid(enemy):
			enemy.set_physics_process(not paused)
	if controls_root:
		controls_root.visible = not paused

func _update_phase_objects() -> void:
	for node in get_tree().get_nodes_in_group("phase_platforms"):
		var needed: int = int(node.get_meta("required_phase", -1))
		var enabled := needed == -1 or needed == phase
		node.set_deferred("collision_layer", 1 if enabled else 0)
		node.set_deferred("collision_mask", 1 if enabled else 0)
		for child in node.get_children():
			if child is CanvasItem:
				child.visible = enabled
	for enemy in enemies:
		if is_instance_valid(enemy):
			enemy.set_phase_active(enemy.phase == phase)
	for shard in shards:
		if is_instance_valid(shard):
			shard.visible = shard.phase == phase
			shard.set_deferred("monitoring", shard.phase == phase)
	for pylon in seal_pylons:
		if is_instance_valid(pylon):
			pylon.set_phase(phase)
	if player:
		player.set_phase(phase)
	for atmosphere_node in get_children():
		if atmosphere_node.has_method("set_phase"):
			atmosphere_node.call("set_phase", phase)
	_update_background_tint()

func _play_phase_transition() -> void:
	if not is_instance_valid(phase_flash_rect):
		return
	phase_flash_rect.color = Color("#b58af4") if phase == 1 else Color("#72dcd5")
	phase_flash_rect.modulate.a = 0.0
	var tween := create_tween()
	tween.tween_property(phase_flash_rect, "modulate:a", 0.30, 0.07)
	tween.tween_property(phase_flash_rect, "modulate:a", 0.0, 0.34)

func _on_world_shift() -> void:
	if paused or finished:
		return
	if phase_energy < SHIFT_COST:
		_show_message("انرژی سایه کافی نیست؛ در جهان روشن کمی مکث کن.")
		return
	phase_energy -= SHIFT_COST
	phase = 1 - phase
	_update_phase_objects()
	_play_phase_transition()
	_show_message("جهان «%s»" % ("سایه" if phase == 1 else "روشن"))

func _on_player_pulse(origin: Vector2, facing: int, pulse_phase: int) -> void:
	for enemy in enemies:
		if not is_instance_valid(enemy) or not enemy.active or enemy.phase != pulse_phase:
			continue
		var offset := enemy.global_position - origin
		var forward_distance := offset.x * float(facing)
		if forward_distance >= -24.0 and forward_distance <= 112.0 and absf(offset.y) < 78.0:
			enemy.absorb_pulse(1)
	_try_activate_seal_pylon(origin, pulse_phase)

func _try_activate_seal_pylon(origin: Vector2, pulse_phase: int) -> bool:
	if not started or paused or finished:
		return false
	for index in range(seal_pylons.size()):
		var pylon = seal_pylons[index]
		if not is_instance_valid(pylon) or pylon.active:
			continue
		if origin.distance_to(pylon.global_position) > 155.0:
			continue
		if index != pylon_count:
			_show_message("این نشان هنوز نوبتش نیست؛ ترتیب سه نشان را به خاطر بسپار.")
			return true
		if pulse_phase != pylon.required_phase:
			_show_message("این سنگ به جهان %s پاسخ می‌دهد." % ("سایه" if pylon.required_phase == 1 else "روشن"))
			return true
		pylon.activate()
		return true
	return false

func _on_seal_pylon_activated(pylon_index: int) -> void:
	if pylon_index != pylon_count + 1:
		return
	pylon_count += 1
	phase_energy = minf(100.0, phase_energy + 12.0)
	_update_hud()
	_update_objective()
	_update_vardan_presence()
	_show_message("نشان سنگی %d از ۳ بیدار شد. مسیر را ادامه بده." % pylon_count)

func _on_enemy_defeated(points: int) -> void:
	defeated_count += 1
	_show_message("پژواک سایه آرام شد · %d امتیاز" % points)

func _on_shard_collected() -> void:
	memory_count += 1
	phase_energy = minf(100.0, phase_energy + 18.0)
	var echo_lines := ChapterOneDialogue.get_memory_echo(memory_count, selected_response, mahdokht_clue)
	if not echo_lines.is_empty():
		journal_memories.append(str(echo_lines[0].get("text", "")))
	_update_hud()
	_show_message("پژواک خاطره %d از %d ثبت شد؛ به مسیر ادامه بده." % [mini(memory_count, REQUIRED_SHARDS), REQUIRED_SHARDS])
	if memory_count == REQUIRED_SHARDS and is_instance_valid(mahdokht_npc):
		mahdokht_npc.position = Vector2(LEVEL_END - 940.0, 665.0)
		mahdokht_npc.visible = true
		_show_message("سه پژواک پیدا شد. ماه‌دخت کنار برج شرقی منتظر توست.")
	_update_objective()

func _check_enemy_contact() -> void:
	for enemy in enemies:
		if is_instance_valid(enemy) and enemy.active and enemy.phase == phase:
			if player.global_position.distance_to(enemy.global_position) < 39.0:
				player.take_damage(1)

func _on_player_hurt() -> void:
	_update_hud()

func _build_hud() -> void:
	var phase_fx_layer := CanvasLayer.new()
	phase_fx_layer.layer = 4
	add_child(phase_fx_layer)
	phase_flash_rect = ColorRect.new()
	phase_flash_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	phase_flash_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	phase_flash_rect.color = Color("#72dcd5")
	phase_flash_rect.modulate.a = 0.0
	phase_fx_layer.add_child(phase_flash_rect)

	var layer := CanvasLayer.new()
	layer.layer = 5
	add_child(layer)
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(root)

	var panel := PanelContainer.new()
	panel.position = Vector2(18, 16)
	panel.size = Vector2(625, 108)
	var hud_style := StyleBoxFlat.new()
	hud_style.bg_color = Color("#101b2a", 0.86)
	hud_style.border_color = Color(0.72, 0.58, 0.39, 0.68)
	hud_style.set_border_width_all(1)
	hud_style.border_width_left = 4
	hud_style.set_corner_radius_all(12)
	hud_style.content_margin_left = 15
	hud_style.content_margin_right = 14
	hud_style.content_margin_top = 8
	hud_style.content_margin_bottom = 7
	hud_style.shadow_color = Color(0.0, 0.0, 0.0, 0.24)
	hud_style.shadow_size = 6
	panel.add_theme_stylebox_override("panel", hud_style)
	root.add_child(panel)
	var stack := VBoxContainer.new()
	panel.add_child(stack)
	hud_label = Label.new()
	hud_label.add_theme_font_size_override("font_size", 19)
	hud_label.add_theme_color_override("font_color", Color("#f2e4cb"))
	stack.add_child(hud_label)
	objective_label = Label.new()
	objective_label.add_theme_font_size_override("font_size", 15)
	objective_label.add_theme_color_override("font_color", Color("#e0c18b"))
	stack.add_child(objective_label)
	message_label = Label.new()
	message_label.add_theme_font_size_override("font_size", 16)
	message_label.add_theme_color_override("font_color", Color(0.70,0.90,0.92))
	stack.add_child(message_label)
	_update_hud()
	_update_objective()

	var pause_button := Button.new()
	pause_button.text = "Ⅱ"
	pause_button.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	pause_button.position = Vector2(-82, 18)
	pause_button.size = Vector2(78, 62)
	pause_button.add_theme_font_size_override("font_size", 26)
	pause_button.pressed.connect(_toggle_pause)
	root.add_child(pause_button)

	var journal_button := Button.new()
	journal_button.text = "دفتر"
	journal_button.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	journal_button.position = Vector2(-215, 18)
	journal_button.size = Vector2(112, 62)
	journal_button.add_theme_font_size_override("font_size", 18)
	journal_button.pressed.connect(_toggle_journal)
	root.add_child(journal_button)

	journal_panel = PanelContainer.new()
	journal_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	journal_panel.position = Vector2(-350, -245)
	journal_panel.size = Vector2(700, 490)
	var journal_style := StyleBoxFlat.new()
	journal_style.bg_color = Color("#111d2a", 0.98)
	journal_style.border_color = Color("#c39a64")
	journal_style.set_border_width_all(2)
	journal_style.set_corner_radius_all(18)
	journal_style.content_margin_left = 24
	journal_style.content_margin_right = 24
	journal_style.content_margin_top = 20
	journal_style.content_margin_bottom = 20
	journal_panel.add_theme_stylebox_override("panel", journal_style)
	root.add_child(journal_panel)
	var journal_box := VBoxContainer.new()
	journal_box.add_theme_constant_override("separation", 15)
	journal_panel.add_child(journal_box)
	var journal_title := Label.new()
	journal_title.text = "دفتر آترین  |  ردّ نام‌های گمشده"
	journal_title.add_theme_font_size_override("font_size", 27)
	journal_title.add_theme_color_override("font_color", Color("#e8c58d"))
	journal_box.add_child(journal_title)
	journal_text = Label.new()
	journal_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	journal_text.size_flags_vertical = Control.SIZE_EXPAND_FILL
	journal_text.add_theme_font_size_override("font_size", 19)
	journal_text.add_theme_color_override("font_color", Color("#e1e8e5"))
	journal_box.add_child(journal_text)
	var close_journal := Button.new()
	close_journal.text = "بازگشت به ماجراجویی"
	close_journal.custom_minimum_size = Vector2(0, 52)
	close_journal.pressed.connect(_toggle_journal)
	journal_box.add_child(close_journal)
	journal_panel.visible = false

	controls_root = HBoxContainer.new()
	controls_root.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	controls_root.offset_left = 18.0
	controls_root.offset_top = -135.0
	controls_root.offset_right = -18.0
	controls_root.offset_bottom = -18.0
	controls_root.custom_minimum_size = Vector2(0.0, 100.0)
	controls_root.add_theme_constant_override("separation", 12)
	root.add_child(controls_root)
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	controls_root.add_child(spacer)
	_add_hold_button(controls_root, "◀", "move_left", 78)
	_add_hold_button(controls_root, "▶", "move_right", 78)
	var spacer2 := Control.new()
	spacer2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	controls_root.add_child(spacer2)
	_add_hold_button(controls_root, "پرش / پرواز", "jump", 116)
	flight_down_button = _add_hold_button(controls_root, "▼", "move_down", 66)
	flight_down_button.visible = false
	_add_tap_button(controls_root, "پالس نور", "pulse", 104)
	_add_tap_button(controls_root, "تغییر جهان", "world_shift", 118)
	character_switch_button = Button.new()
	character_switch_button.text = "کنترل ترمه"
	character_switch_button.custom_minimum_size = Vector2(148, 76)
	character_switch_button.add_theme_font_size_override("font_size", 17)
	character_switch_button.pressed.connect(player.switch_character)
	controls_root.add_child(character_switch_button)
	interaction_button = Button.new()
	interaction_button.text = "گفت‌وگو"
	interaction_button.custom_minimum_size = Vector2(136, 76)
	interaction_button.add_theme_font_size_override("font_size", 18)
	interaction_button.pressed.connect(_on_interact_pressed)
	interaction_button.visible = false
	controls_root.add_child(interaction_button)

	dialogue_panel = PanelContainer.new()
	dialogue_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	dialogue_panel.position = Vector2(-330, -175)
	dialogue_panel.size = Vector2(660, 350)
	root.add_child(dialogue_panel)
	var dialogue_box := VBoxContainer.new()
	dialogue_box.add_theme_constant_override("separation", 18)
	dialogue_panel.add_child(dialogue_box)
	var title := Label.new()
	title.text = "مِهرشکن | نام‌های گمشده"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 30)
	dialogue_box.add_child(title)
	dialogue_text = Label.new()
	dialogue_text.text = "شش سال است هیچ‌کس نام رستا را به یاد نمی‌آورد.\nامشب پرنده مسی او دوباره روشن شده است.\n\n«آترین... اگر صدایم را می‌شنوی، به خاطراتت اعتماد نکن.»\n\nسه پژواک خاطره را پیدا کن، از سایه‌ها بگذر و مُهر نام را بیاب."
	dialogue_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dialogue_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	dialogue_text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	dialogue_text.add_theme_font_size_override("font_size", 21)
	dialogue_box.add_child(dialogue_text)
	dialogue_button = Button.new()
	dialogue_button.text = "شروع ماجراجویی"
	dialogue_button.custom_minimum_size = Vector2(0, 52)
	dialogue_button.pressed.connect(_close_dialogue)
	dialogue_box.add_child(dialogue_button)
	dialogue_panel.visible = false

func _add_hold_button(parent: HBoxContainer, caption: String, action: String, width: float) -> Button:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = Vector2(width, 76)
	button.add_theme_font_size_override("font_size", 24)
	button.button_down.connect(func(): Input.action_press(action))
	button.button_up.connect(func(): Input.action_release(action))
	parent.add_child(button)
	return button

func _add_tap_button(parent: HBoxContainer, caption: String, action: String, width: float) -> Button:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = Vector2(width, 76)
	button.add_theme_font_size_override("font_size", 19)
	button.pressed.connect(_tap_action.bind(action))
	parent.add_child(button)
	return button

func _tap_action(action: String) -> void:
	Input.action_press(action)
	await get_tree().create_timer(0.10).timeout
	Input.action_release(action)

func _update_hud() -> void:
	if not hud_label or not player:
		return
	var hearts := "♥".repeat(player.health) + "♡".repeat(player.max_health - player.health)
	var active_character := "ترمه" if player.is_flying_mode else "آترین"
	hud_label.text = "%s   %s   پژواک %d/%d   نشان %d/3   انرژی %d%%   جهان: %s" % [hearts, active_character, memory_count, REQUIRED_SHARDS, pylon_count, int(phase_energy), "سایه" if phase == 1 else "روشن"]
	_update_objective()

func _show_message(text: String) -> void:
	if message_label:
		message_label.text = text
		message_label.modulate.a = 1.0

func _close_dialogue() -> void:
	_on_cinematic_finished()

func _on_cinematic_finished() -> void:
	if cinematic and is_instance_valid(cinematic):
		cinematic.queue_free()
	cinematic = null
	if is_instance_valid(mahdokht_npc):
		mahdokht_npc.call("set_talking", false)
		mahdokht_npc.call("set_motion", "idle")
	if is_instance_valid(vardan_npc):
		vardan_npc.call("set_talking", false)
		vardan_npc.call("set_motion", "idle")
	if dialogue_panel:
		dialogue_panel.visible = false
	paused = false
	if finish_after_cinematic:
		finish_after_cinematic = false
		_show_result(true)
		return
	if player:
		player.set_physics_process(true)
		player.set_process(true)
	for enemy in enemies:
		if is_instance_valid(enemy):
			enemy.set_physics_process(true)
	if controls_root:
		controls_root.visible = true

func _play_cinematic(lines: Array) -> void:
	paused = true
	if player:
		player.set_physics_process(false)
		player.set_process(false)
	for enemy in enemies:
		if is_instance_valid(enemy):
			enemy.set_physics_process(false)
	if controls_root:
		controls_root.visible = false
	if cinematic and is_instance_valid(cinematic):
		cinematic.queue_free()
	cinematic = CinematicScript.new() as MehrshekanCinematicDialogue
	add_child(cinematic)
	cinematic.sequence_finished.connect(_on_cinematic_finished, CONNECT_ONE_SHOT)
	cinematic.choice_selected.connect(_on_story_choice_selected)
	cinematic.start_sequence(lines)

func _show_intro() -> void:
	_play_cinematic(ChapterOneDialogue.get_intro_lines())

func _toggle_pause() -> void:
	if finished or (cinematic and is_instance_valid(cinematic) and cinematic.visible):
		return
	if journal_panel and journal_panel.visible:
		_toggle_journal()
		return
	paused = not paused
	if player:
		player.set_physics_process(not paused)
		player.set_process(not paused)
	for enemy in enemies:
		if is_instance_valid(enemy):
			enemy.set_physics_process(not paused)
	if paused:
		_show_message("بازی متوقف شد؛ برای ادامه دوباره Ⅱ را بزن.")
	else:
		_show_message("به ماجراجویی ادامه بده.")

func _show_result(won: bool) -> void:
	if finished:
		return
	finished = true
	paused = true
	if player:
		player.set_physics_process(false)
	if controls_root:
		controls_root.visible = false
	var best := maxi(saved_best, memory_count)
	save.set_value("progress", "best_memory_count", best)
	save.set_value("story", "intro_choice", selected_response)
	save.set_value("story", "mahdocht_met", has_met_mahdokht)
	save.set_value("story", "vardan_confronted", vardan_confronted)
	save.set_value("story", "finale_started", finale_started)
	save.set_value("progress", "chapter_one_cleared", won)
	save.save("user://mehrshekan_save.cfg")
	result_panel = PanelContainer.new()
	result_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	result_panel.position = Vector2(-300,-160)
	result_panel.size = Vector2(600,320)
	if controls_root and controls_root.get_parent():
		controls_root.get_parent().add_child(result_panel)
	else:
		add_child(result_panel)
	var box := VBoxContainer.new()
	result_panel.add_child(box)
	var title := Label.new()
	title.text = "فصل اول کامل شد" if won else "این بار نشد؛ دوباره تلاش کن"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 29)
	box.add_child(title)
	var body := Label.new()
	body.text = "آترین نام رستا را در دفتر مُهرشده پیدا کرد؛ اما جای او در آینه‌سرا هنوز ناشناخته است.\n\nفصل دوم: جنگل وارونه" if won else "سلامتی‌ات تمام شد. پژواک‌ها باقی می‌مانند؛ مسیر را دوباره امتحان کن."
	body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.add_theme_font_size_override("font_size", 19)
	box.add_child(body)
	var retry := Button.new()
	retry.text = "شروع دوباره"
	retry.custom_minimum_size = Vector2(0, 54)
	retry.pressed.connect(func(): get_tree().reload_current_scene())
	box.add_child(retry)

func _load_save() -> void:
	if save.load("user://mehrshekan_save.cfg") == OK:
		saved_best = int(save.get_value("progress", "best_memory_count", 0))
		selected_response = str(save.get_value("story", "intro_choice", "seek_rasta"))
		mahdokht_clue = str(save.get_value("story", "mahdocht_clue", "ask_hidden_list"))
		has_met_mahdokht = bool(save.get_value("story", "mahdocht_met", false))
		mahdokht_followup_done = bool(save.get_value("story", "mahdokht_followup_done", false))
		followup_choice = str(save.get_value("story", "followup_choice", "ask_rasta_choice"))
		vardan_confronted = bool(save.get_value("story", "vardan_confronted", false))
		var chapter_cleared := bool(save.get_value("progress", "chapter_one_cleared", false))
		finale_started = chapter_cleared

func _draw() -> void:
	var ground_color := Color(0.10,0.13,0.15) if phase == 0 else Color(0.13,0.085,0.18)
	draw_rect(Rect2(0,665,LEVEL_END+500,100), ground_color)
	var stone_light := Color("#8e725a") if phase == 0 else Color("#755b8e")
	var stone_dark := Color("#392f36") if phase == 0 else Color("#2a203d")
	for i in range(24):
		var x := float(i) * 164.0 + 34.0
		draw_line(Vector2(x, 668), Vector2(x + 38.0, 668), Color(stone_light.r,stone_light.g,stone_light.b,0.35), 2.0)
		draw_line(Vector2(x + 62.0, 686), Vector2(x + 92.0, 686), Color(stone_dark.r,stone_dark.g,stone_dark.b,0.55), 3.0)
	for x in [290.0, 1160.0, 2180.0, 3060.0]:
		draw_rect(Rect2(x, 554, 26, 112), stone_dark)
		draw_rect(Rect2(x - 10, 548, 46, 10), stone_light)
		draw_colored_polygon(PackedVector2Array([Vector2(x - 8,554),Vector2(x + 13,523),Vector2(x + 34,554)]),stone_light.darkened(0.2))
		draw_arc(Vector2(x + 13, 630), 10.0, PI, TAU, 20, Color("#d6a66b",0.7), 2.0)
		var lamp := Color("#73d9d2") if phase == 0 else Color("#bb8cff")
		draw_circle(Vector2(x + 13, 580), 4.0, Color(lamp.r,lamp.g,lamp.b,0.65))
		for groove in range(3):
			draw_line(Vector2(x + 5.0 + float(groove) * 8.0, 565), Vector2(x + 5.0 + float(groove) * 8.0, 650), Color(stone_light.r, stone_light.g, stone_light.b, 0.22), 1.4, true)
		draw_rect(Rect2(x - 5, 650, 36, 7), stone_light.darkened(0.2))
	for arch_x in [760.0, 1510.0, 2290.0, 3000.0]:
		var arch_glow := Color("#78dcd5") if phase == 0 else Color("#b98bf4")
		draw_arc(Vector2(arch_x, 666), 54.0, PI, TAU, 34, Color(arch_glow.r, arch_glow.g, arch_glow.b, 0.24), 3.0, true)
		draw_arc(Vector2(arch_x, 666), 48.0, PI, TAU, 34, Color("#d6b27e", 0.36), 2.0, true)
		for rune in range(5):
			var rune_x: float = arch_x - 32.0 + float(rune) * 16.0
			draw_line(Vector2(rune_x, 661), Vector2(rune_x + 4.0, 650), Color("#d8b781", 0.32), 1.4, true)
	if not has_met_mahdokht:
		draw_arc(Vector2(1450, 655), 48.0, 0.0, TAU, 42, Color("#d8b77c",0.35), 2.0, true)
	for i in range(48):
		var x := float(i)*84.0
		draw_line(Vector2(x,686),Vector2(x+35,686),Color(0.34,0.32,0.25,0.55),2.0)
	var gate_color := Color(0.32,0.88,0.83) if phase == 0 else Color(0.72,0.46,0.98)
	draw_arc(Vector2(LEVEL_END+10,570), 76, PI, TAU, 32, gate_color, 9.0)
	draw_line(Vector2(LEVEL_END-66,665),Vector2(LEVEL_END-66,565),gate_color,5.0)
	draw_line(Vector2(LEVEL_END+86,665),Vector2(LEVEL_END+86,565),gate_color,5.0)
	draw_arc(Vector2(LEVEL_END+10, 570), 58.0, 0.0, TAU, 48, Color(gate_color.r,gate_color.g,gate_color.b,0.45), 2.0, true)
	draw_colored_polygon(PackedVector2Array([Vector2(LEVEL_END+10,520),Vector2(LEVEL_END+25,555),Vector2(LEVEL_END+10,590),Vector2(LEVEL_END-5,555)]), Color(gate_color.r,gate_color.g,gate_color.b,0.55))
	for rune in range(7):
		var angle := TAU * float(rune) / 7.0
		var point := Vector2(LEVEL_END+10,570) + Vector2(cos(angle),sin(angle))*92.0
		draw_circle(point,3.0,Color(gate_color.r,gate_color.g,gate_color.b,0.72))
