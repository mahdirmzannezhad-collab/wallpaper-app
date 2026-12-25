extends Node2D

const PlayerSceneScript = preload("res://scripts/player.gd")
const EnemySceneScript = preload("res://scripts/enemy.gd")
const ShardSceneScript = preload("res://scripts/collectible.gd")
const CinematicScript = preload("res://scripts/cinematic_dialogue.gd")
const ChapterOneDialogue = preload("res://scripts/dialogue/chapter_one_intro.gd")
const WorldAtmosphere = preload("res://scripts/world_atmosphere.gd")
const MainMenuScript = preload("res://scripts/main_menu.gd")
const AZARKUH_BACKGROUND: Texture2D = preload("res://assets/backgrounds/azarkuh_ruins_panorama.svg")

const LEVEL_END := 3680.0
const REQUIRED_SHARDS := 3
const SHIFT_COST := 24.0
const SHIFT_REGEN := 16.0

var player: MehrshekanPlayer
var cinematic: MehrshekanCinematicDialogue
var main_menu: MehrshekanMainMenu
var started: bool = false
var enemies: Array[MehrshekanEnemy] = []
var shards: Array[MehrshekanMemoryShard] = []
var background_sprites: Array[Sprite2D] = []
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
	_build_level()
	_build_player()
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
	_update_background_parallax()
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
		if player.global_position.x >= LEVEL_END:
			if memory_count >= REQUIRED_SHARDS:
				_show_result(true)
			else:
				player.global_position.x = LEVEL_END - 60.0
				_show_message("برای بازکردن راه، سه پژواک خاطره را پیدا کن.")
		_update_hud()
		_check_enemy_contact()
	queue_redraw()

func _unhandled_input(event: InputEvent) -> void:
	if started and event.is_action_pressed("pause") and not finished:
		_toggle_pause()

func _build_background() -> void:
	for index in range(3):
		var background := Sprite2D.new()
		background.texture = AZARKUH_BACKGROUND
		background.position = Vector2(640.0 + 1280.0 * float(index), 575.0)
		background.scale = Vector2(1.0, 0.78)
		background.flip_h = index % 2 == 1
		background.z_index = -10
		add_child(background)
		background_sprites.append(background)
	var atmosphere := WorldAtmosphere.new()
	atmosphere.z_index = -7
	atmosphere.set_phase(phase)
	add_child(atmosphere)
	_update_background_tint()


func _update_background_parallax() -> void:
	if not player:
		return
	var drift := player.global_position.x * 0.78
	for index in range(background_sprites.size()):
		var background := background_sprites[index]
		if is_instance_valid(background):
			background.position.x = 640.0 + 1280.0 * float(index) + drift

func _update_background_tint() -> void:
	var tint := Color(0.60, 0.53, 0.78, 1.0) if phase == 1 else Color(1.0, 1.0, 1.0, 1.0)
	for background in background_sprites:
		if is_instance_valid(background):
			background.modulate = tint

func _build_level() -> void:
	_add_platform(0, 720, 780, 110, -1, Color(0.18,0.22,0.25))
	_add_platform(840, 720, 680, 110, -1, Color(0.18,0.22,0.25))
	_add_platform(1580, 720, 660, 110, -1, Color(0.18,0.22,0.25))
	_add_platform(2300, 720, 680, 110, -1, Color(0.18,0.22,0.25))
	_add_platform(3030, 720, 1360, 110, -1, Color(0.18,0.22,0.25))
	_add_platform(380, 545, 160, 24, 0, Color(0.35,0.57,0.56))
	_add_platform(1050, 535, 155, 24, 0, Color(0.35,0.57,0.56))
	_add_platform(1780, 535, 170, 24, 0, Color(0.35,0.57,0.56))
	_add_platform(2640, 535, 185, 24, 0, Color(0.35,0.57,0.56))
	_add_platform(620, 470, 140, 22, 1, Color(0.50,0.30,0.70))
	_add_platform(1300, 440, 150, 22, 1, Color(0.50,0.30,0.70))
	_add_platform(2110, 465, 170, 22, 1, Color(0.50,0.30,0.70))
	_add_platform(2850, 445, 170, 22, 1, Color(0.50,0.30,0.70))
	_add_enemy(Vector2(520, 610), 0, 430, 650)
	_add_enemy(Vector2(930, 610), 1, 850, 1120)
	_add_enemy(Vector2(1700, 610), 0, 1600, 1930)
	_add_enemy(Vector2(2460, 610), 1, 2340, 2640)
	_add_enemy(Vector2(3260, 610), 0, 3100, 3450)
	_add_shard(Vector2(455, 500), 0)
	_add_shard(Vector2(1375, 395), 1)
	_add_shard(Vector2(2195, 420), 1)
	_add_shard(Vector2(2780, 475), 0)
	_add_shard(Vector2(3440, 590), 0)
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
	collision.one_way_collision_margin = 14.0
	body.add_child(collision)
	var polygon := Polygon2D.new()
	polygon.polygon = PackedVector2Array([Vector2(-w/2,-h/2),Vector2(w/2,-h/2),Vector2(w/2,h/2),Vector2(-w/2,h/2)])
	polygon.color = tint
	body.add_child(polygon)
	var edge := Line2D.new()
	edge.points = PackedVector2Array([Vector2(-w/2,-h/2),Vector2(w/2,-h/2)])
	edge.width = 4.0
	edge.default_color = tint.lightened(0.42)
	body.add_child(edge)
	add_child(body)

func _build_player() -> void:
	player = PlayerSceneScript.new() as MehrshekanPlayer
	player.position = player_start
	player.pulse_requested.connect(_on_player_pulse)
	player.shift_requested.connect(_on_world_shift)
	player.player_hurt.connect(_on_player_hurt)
	add_child(player)
	for enemy in enemies:
		if is_instance_valid(enemy):
			enemy.target = player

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
	if player:
		player.set_phase(phase)
	for atmosphere_node in get_children():
		if atmosphere_node.has_method("set_phase"):
			atmosphere_node.call("set_phase", phase)
	_update_background_tint()

func _on_world_shift() -> void:
	if paused or finished:
		return
	if phase_energy < SHIFT_COST:
		_show_message("انرژی سایه کافی نیست؛ در جهان روشن کمی مکث کن.")
		return
	phase_energy -= SHIFT_COST
	phase = 1 - phase
	_update_phase_objects()
	_show_message("جهان «%s»" % ("سایه" if phase == 1 else "روشن"))

func _on_player_pulse(origin: Vector2, facing: int, pulse_phase: int) -> void:
	for enemy in enemies:
		if not is_instance_valid(enemy) or not enemy.active or enemy.phase != pulse_phase:
			continue
		var offset := enemy.global_position - origin
		var forward_distance := offset.x * float(facing)
		if forward_distance >= -24.0 and forward_distance <= 112.0 and absf(offset.y) < 78.0:
			enemy.absorb_pulse(1)

func _on_enemy_defeated(points: int) -> void:
	defeated_count += 1
	_show_message("پژواک سایه آرام شد · %d امتیاز" % points)

func _on_shard_collected() -> void:
	memory_count += 1
	phase_energy = minf(100.0, phase_energy + 18.0)
	_update_hud()
	_play_cinematic(ChapterOneDialogue.get_memory_echo(memory_count))

func _check_enemy_contact() -> void:
	for enemy in enemies:
		if is_instance_valid(enemy) and enemy.active and enemy.phase == phase:
			if player.global_position.distance_to(enemy.global_position) < 39.0:
				player.take_damage(1)

func _on_player_hurt() -> void:
	_update_hud()

func _build_hud() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 5
	add_child(layer)
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(root)

	var panel := PanelContainer.new()
	panel.position = Vector2(18, 16)
	panel.size = Vector2(490, 78)
	root.add_child(panel)
	var stack := VBoxContainer.new()
	panel.add_child(stack)
	hud_label = Label.new()
	hud_label.add_theme_font_size_override("font_size", 21)
	stack.add_child(hud_label)
	message_label = Label.new()
	message_label.add_theme_font_size_override("font_size", 16)
	message_label.add_theme_color_override("font_color", Color(0.70,0.90,0.92))
	stack.add_child(message_label)
	_update_hud()

	var pause_button := Button.new()
	pause_button.text = "Ⅱ"
	pause_button.position = Vector2(1180, 18)
	pause_button.size = Vector2(78, 62)
	pause_button.add_theme_font_size_override("font_size", 26)
	pause_button.pressed.connect(_toggle_pause)
	root.add_child(pause_button)

	controls_root = HBoxContainer.new()
	controls_root.position = Vector2(18, 585)
	controls_root.size = Vector2(1240, 112)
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
	_add_hold_button(controls_root, "پرش", "jump", 104)
	_add_tap_button(controls_root, "پالس نور", "pulse", 104)
	_add_tap_button(controls_root, "تغییر جهان", "world_shift", 128)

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

func _add_hold_button(parent: HBoxContainer, caption: String, action: String, width: float) -> void:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = Vector2(width, 76)
	button.add_theme_font_size_override("font_size", 24)
	button.button_down.connect(func(): Input.action_press(action))
	button.button_up.connect(func(): Input.action_release(action))
	parent.add_child(button)

func _add_tap_button(parent: HBoxContainer, caption: String, action: String, width: float) -> void:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = Vector2(width, 76)
	button.add_theme_font_size_override("font_size", 20)
	button.pressed.connect(_tap_action.bind(action))
	parent.add_child(button)

func _tap_action(action: String) -> void:
	Input.action_press(action)
	await get_tree().create_timer(0.10).timeout
	Input.action_release(action)

func _update_hud() -> void:
	if not hud_label or not player:
		return
	var hearts := "♥".repeat(player.health) + "♡".repeat(player.max_health - player.health)
	hud_label.text = "%s   پژواک %d/%d   انرژی %d%%   جهان: %s" % [hearts, memory_count, REQUIRED_SHARDS, int(phase_energy), "سایه" if phase == 1 else "روشن"]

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
	if dialogue_panel:
		dialogue_panel.visible = false
	paused = false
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
	cinematic.start_sequence(lines)

func _show_intro() -> void:
	_play_cinematic(ChapterOneDialogue.get_intro_lines())

func _toggle_pause() -> void:
	if finished or (cinematic and is_instance_valid(cinematic) and cinematic.visible):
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
	body.text = "آترین نخستین مُهر را پیدا کرد؛ اما نام رستا هنوز در سکوت مانده است.\n\nبه‌زودی: جنگل وارونه" if won else "سلامتی‌ات تمام شد. پژواک‌ها باقی می‌مانند؛ مسیر را دوباره امتحان کن."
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

func _draw() -> void:
	var ground_color := Color(0.10,0.13,0.15) if phase == 0 else Color(0.13,0.085,0.18)
	draw_rect(Rect2(0,665,LEVEL_END+500,100), ground_color)
	for i in range(48):
		var x := float(i)*84.0
		draw_line(Vector2(x,686),Vector2(x+35,686),Color(0.34,0.32,0.25,0.55),2.0)
	var gate_color := Color(0.32,0.88,0.83) if phase == 0 else Color(0.72,0.46,0.98)
	draw_arc(Vector2(LEVEL_END+10,570), 76, PI, TAU, 32, gate_color, 9.0)
	draw_line(Vector2(LEVEL_END-66,665),Vector2(LEVEL_END-66,565),gate_color,5.0)
	draw_line(Vector2(LEVEL_END+86,665),Vector2(LEVEL_END+86,565),gate_color,5.0)
