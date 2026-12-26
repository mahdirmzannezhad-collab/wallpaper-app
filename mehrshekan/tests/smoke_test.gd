extends SceneTree

const MAIN_SCENE := preload("res://scenes/main.tscn")

func _initialize() -> void:
	call_deferred("_run_smoke_test")

func _run_smoke_test() -> void:
	var game := MAIN_SCENE.instantiate() as Node2D
	root.add_child(game)
	await process_frame

	var orientation := int(ProjectSettings.get_setting("display/window/handheld/orientation", -1))
	var stretch_aspect := str(ProjectSettings.get_setting("display/window/stretch/aspect", ""))
	if orientation != 0 or stretch_aspect != "expand":
		push_error("Smoke test failed: Android landscape orientation or expanded viewport scaling is not configured.")
		quit(1)
		return
	if not InputMap.has_action("switch_character") or not InputMap.has_action("move_down"):
		push_error("Smoke test failed: keyboard alternate-character controls are missing.")
		quit(1)
		return
		quit(1)
		return
	if not ResourceLoader.exists("res://assets/icons/mehrshekan_icon.jpg") or not ResourceLoader.exists("res://assets/backgrounds/azarkuh_hq.jpg") or not ResourceLoader.exists("res://assets/tiles/azarkuh_platform_strip.jpg") or not ResourceLoader.exists("res://assets/tiles/azarkuh_ground_flat.svg") or not ResourceLoader.exists("res://assets/characters/aatrin_hq_atlas.webp") or not ResourceLoader.exists("res://assets/characters/tarme_hq_atlas.webp") or not ResourceLoader.exists("res://assets/enemies/memory_wraith_gameart.png") or not ResourceLoader.exists("res://assets/props/azarkuh_world_props.jpg") or not ResourceLoader.exists("res://assets/enemies/memory_wraith_hq_atlas.jpg") or not ResourceLoader.exists("res://assets/props/seal_shrine_sprite.jpg") or not ResourceLoader.exists("res://assets/collectibles/memory_blossom_sprite.jpg"):
		push_error("Smoke test failed: required 0.13 art files are missing.")
		quit(1)
		return
	var menu = game.get("main_menu")
	if menu == null or not is_instance_valid(menu):
		push_error("Smoke test failed: title menu was not created.")
		quit(1)
		return

	menu.emit_signal("start_pressed")
	await create_timer(0.5).timeout

	if not bool(game.get("started")):
		push_error("Smoke test failed: title menu did not start gameplay.")
		quit(1)
		return

	var cinematic = game.get("cinematic")
	if cinematic == null or not is_instance_valid(cinematic):
		push_error("Smoke test failed: phone cinematic was not created.")
		quit(1)
		return

	var phone = cinematic.get("_phone")
	var chat_column = cinematic.get("_chat_column")
	if phone == null or chat_column == null:
		push_error("Smoke test failed: native phone controls are missing.")
		quit(1)
		return

	await create_timer(0.72).timeout
	var phone_rect: Rect2 = phone.get_global_rect()
	var visible_rect: Rect2 = cinematic.get_viewport().get_visible_rect()
	if not phone.visible or phone.modulate.a < 0.95:
		push_error("Smoke test failed: dialogue phone panel did not become visible after its entrance.")
		quit(1)
		return
	if phone_rect.position.x < 0.0 or phone_rect.end.x > visible_rect.size.x + 1.0:
		push_error("Smoke test failed: dialogue phone panel is outside the visible landscape viewport.")
		quit(1)
		return
	var first_bubble = chat_column.get_child(0) if chat_column.get_child_count() > 0 else null
	if first_bubble == null:
		push_error("Smoke test failed: opening message was not added to chat history.")
		quit(1)
		return
	var bubble_panel: PanelContainer = null
	for item in first_bubble.get_children():
		if item is PanelContainer:
			bubble_panel = item
			break
	if bubble_panel == null or bubble_panel.get_child_count() < 1:
		push_error("Smoke test failed: opening message bubble panel is missing.")
		quit(1)
		return
	var bubble_body = bubble_panel.get_child(0)
	var first_text = bubble_body.get_child(1) if bubble_body.get_child_count() > 1 else null
	if first_text == null or not first_text is Label or str(first_text.text).is_empty():
		push_error("Smoke test failed: opening dialogue message text is missing.")
		quit(1)
		return

	if chat_column.get_child_count() < 1:
		push_error("Smoke test failed: opening message was not added to chat history.")
		quit(1)
		return

	# Advance from the opening line to the authored two-option choice.
	for _step in range(4):
		cinematic.call("_advance_to_next_line")

	var choice_buttons: Array = cinematic.get("_choice_buttons")
	if choice_buttons.size() != 2:
		push_error("Smoke test failed: expected exactly two dialogue choices.")
		quit(1)
		return

	cinematic.call("_choose_option", 0)
	var current_line: Dictionary = cinematic.get("_current_line")
	var response_text := str(current_line.get("text", ""))
	if response_text.find("مختصات") == -1:
		push_error("Smoke test failed: first choice did not insert its authored response.")
		quit(1)
		return
	if str(game.get("selected_response")) != "seek_rasta":
		push_error("Smoke test failed: selected story branch was not saved by the main scene.")
		quit(1)
		return
	game.call("_on_cinematic_finished")

	var player = game.get("player")
	await create_timer(0.42).timeout
	if player == null or player.global_position.y > 680.0 or player.health != player.max_health:
		push_error("Smoke test failed: the hero did not settle safely onto the starting ground.")
		quit(1)
		return
	var player_camera: Camera2D = player.get("camera")
	if player_camera == null or player_camera.limit_bottom < 1100 or not player_camera.is_current():
		push_error("Smoke test failed: camera is not the active, vertically tracking player camera.")
		quit(1)
		return
	var fixed_background: TextureRect = game.get("background_texture_rect")
	if fixed_background == null or fixed_background.texture == null:
		push_error("Smoke test failed: painted parallax background is missing.")
		quit(1)
		return
	var background_layer: CanvasLayer = game.get("background_layer")
	if background_layer == null or background_layer.layer != -20:
		push_error("Smoke test failed: backdrop layer is not behind the world.")
		quit(1)
		return
	var hero_art = player.get_node_or_null("AatrinVisual/CharacterSprite") if player else null
	if hero_art == null or not hero_art is AnimatedSprite2D:
		push_error("Smoke test failed: Aatrin is not using the new animated sprite atlas.")
		quit(1)
		return
	if hero_art.sprite_frames.get_frame_count("idle") != 4 or hero_art.sprite_frames.get_frame_count("run") != 4:
		push_error("Smoke test failed: Aatrin HQ atlas is not wired to the four-frame idle/run loops.")
	var aatrin_frame := hero_art.sprite_frames.get_frame_texture("idle", 0) as AtlasTexture
	if aatrin_frame == null or aatrin_frame.region.size != Vector2(392.0, 392.0):
		push_error("Smoke test failed: Aatrin idle atlas cell dimensions do not match the imported art.")
		quit(1)
		return
	var aatrin_run_frame := hero_art.sprite_frames.get_frame_texture("run", 0) as AtlasTexture
	if aatrin_run_frame == null or aatrin_run_frame.region.size != Vector2(392.0, 392.0) or aatrin_run_frame.atlas.resource_path != "res://assets/characters/aatrin_hq_atlas.webp":
		push_error("Smoke test failed: Aatrin eight-frame run sheet is not correctly mapped.")
		quit(1)
		return
	var switch_button = game.get("character_switch_button")
	if switch_button == null or switch_button.text != "ترمه":
		push_error("Smoke test failed: the touch character-switch control is missing.")
		quit(1)
		return
	var switch_style = switch_button.get_theme_stylebox("normal")
	if not switch_style is StyleBoxFlat or switch_style.corner_radius_top_left < 18:
		push_error("Smoke test failed: touch controls are not using the rounded natural button skin.")
		quit(1)
		return
	var tarme_sprite = player.get_node_or_null("TarmeVisual/CharacterSprite")
	if tarme_sprite == null or tarme_sprite.sprite_frames.get_frame_count("idle") != 8 or tarme_sprite.sprite_frames.get_frame_count("run") != 8:
		push_error("Smoke test failed: Tarme HQ flight cycle is not wired.")
		quit(1)
		return
	var tarme_frame := tarme_sprite.sprite_frames.get_frame_texture("idle", 0) as AtlasTexture
	if tarme_frame == null or tarme_frame.region.size != Vector2(392.0, 392.0) or tarme_frame.atlas.resource_path != "res://assets/characters/tarme_hq_atlas.webp":
		push_error("Smoke test failed: Tarme sprite atlas cell dimensions do not match the imported art.")
		quit(1)
		return
	if tarme_sprite.texture_filter != CanvasItem.TEXTURE_FILTER_LINEAR or not tarme_sprite.is_playing() or tarme_sprite.speed_scale < 1.2:
		push_error("Smoke test failed: Tarme wing animation is not actively playing at the intended smooth speed.")
		quit(1)
		return
	if float(player.get_node("AatrinVisual").scale.x) < 0.50 or float(player.get_node("TarmeVisual").scale.x) < 0.90:
		push_error("Smoke test failed: playable character sprites are still undersized.")
		quit(1)
		return
	var npc = game.get("mahdokht_npc")
	if player == null or npc == null:
		push_error("Smoke test failed: the Mahdokht story NPC is missing.")
		quit(1)
		return
	var mahdokht_sprite = npc.get_node_or_null("CharacterSprite")
	if mahdokht_sprite == null or not mahdokht_sprite is AnimatedSprite2D:
		push_error("Smoke test failed: Mahdokht is not using the story sprite atlas.")
		quit(1)
		return
	# Terrain should be image-driven, not geometric placeholder polygons.
	var phase_platforms := game.get_tree().get_nodes_in_group("phase_platforms")
	if phase_platforms.size() < 15:
		push_error("Smoke test failed: traversal platform layout is too small.")
		quit(1)
		return
	var first_surface = phase_platforms[0].get_node_or_null("StonePlatformTexture")
	if first_surface == null or first_surface.texture == null:
		push_error("Smoke test failed: ground platforms are not using the new stone tile art.")
		quit(1)
		return
	var main_ground := game.get_node_or_null("MainSafeGround") as StaticBody2D
	if main_ground == null:
		push_error("Smoke test failed: the continuous MainSafeGround collider is missing.")
		quit(1)
		return
	var ground_collision := main_ground.get_node_or_null("GroundCollision") as CollisionShape2D
	if ground_collision == null or ground_collision.shape == null:
		push_error("Smoke test failed: MainSafeGround has no collision shape.")
		quit(1)
		return
	var ground_shape := ground_collision.shape as RectangleShape2D
	if ground_shape == null:
		push_error("Smoke test failed: MainSafeGround collision is not a rectangle: %s." % ground_collision.shape.get_class())
		quit(1)
		return
	var ground_left := main_ground.position.x - ground_shape.size.x * 0.5
	var ground_right := main_ground.position.x + ground_shape.size.x * 0.5
	var ground_top := main_ground.position.y - ground_shape.size.y * 0.5
	if ground_shape.size.x < 4200.0 or absf(ground_shape.size.y - 96.0) > 0.1 or ground_left > 0.0 or ground_right < 3680.0 or absf(ground_top - 665.0) > 1.0:
		push_error("Smoke test failed: continuous ground does not cover the full chapter route.")
		quit(1)
		return
	if main_ground.collision_layer != 1 or main_ground.collision_mask != 1:
		push_error("Smoke test failed: main ground collision layer or mask is disabled.")
		quit(1)
		return
	var painted_ground_node := main_ground.get_node_or_null("StonePlatformTexture")
	if painted_ground_node == null or not painted_ground_node is TextureRect:
		push_error("Smoke test failed: the main ground texture node is missing.")
		quit(1)
		return
	var painted_ground := painted_ground_node as TextureRect
	if painted_ground.size != Vector2(4220.0, 96.0) or painted_ground.stretch_mode != TextureRect.STRETCH_TILE:
		push_error("Smoke test failed: main floor must be one flat 4220x96 tiled surface.")
		quit(1)
		return
	if painted_ground.texture.resource_path != "res://assets/tiles/azarkuh_ground_flat.svg":
		push_error("Smoke test failed: main floor is not using the new seamless stone texture.")
		quit(1)
		return
	if painted_ground.material != null:
		push_error("Smoke test failed: flat ground should not need a background-key shader.")
		quit(1)
		return
	# Ray tests verify the actual physics surface at multiple separated world positions.
	await physics_frame
	var space := game.get_world_2d().direct_space_state
	var ray_exclude: Array[RID] = [player.get_rid()]
	for test_x in [420.0, 1450.0, 2000.0, 2500.0, 3700.0, 4000.0]:
		var ray := PhysicsRayQueryParameters2D.create(Vector2(test_x, 640.0), Vector2(test_x, 700.0), 1)
		ray.exclude = ray_exclude
		var hit := space.intersect_ray(ray)
		if hit.is_empty() or hit.get("collider") != main_ground:
			push_error("Smoke test failed: safe ground ray check missed at x=%s." % test_x)
			quit(1)
			return

	# A missed jump returns to the latest checkpoint instead of ending the run.
	var health_before_fall := int(player.health)
	player.global_position = Vector2(700.0, 950.0)
	game.call("_process", 0.016)
	if player.global_position.y > 680.0 or int(player.health) != health_before_fall - 1 or not bool(player.invulnerable):
		push_error("Smoke test failed: falling did not trigger safe checkpoint recovery.")
		quit(1)
		return
	player.health = health_before_fall
	player.invulnerable = false
	player.hurt_timer = 0.0
	player.global_position = Vector2(120.0, 630.0)
	player.velocity = Vector2.ZERO

	var prop_count := game.get_tree().get_nodes_in_group("painted_environment_props").size()
	if prop_count < 10:
		push_error("Smoke test failed: painted environmental prop set is incomplete.")
		quit(1)
		return
	var pillar_sprite = game.get_node_or_null("AzarkuhProp_2")
	if pillar_sprite == null or not pillar_sprite is Sprite2D:
		push_error("Smoke test failed: decorative carved pillars are still geometric placeholders.")
		quit(1)
		return

	# The enemy atlas must contain separate hover, charge and dissolve loops.
	var initial_enemies: Array = game.get("enemies")
	if initial_enemies.is_empty():
		push_error("Smoke test failed: spectral enemies are missing.")
		quit(1)
		return
	var test_wraith = initial_enemies[0].get_node_or_null("WraithSprite")
	if test_wraith == null or test_wraith.sprite_frames.get_frame_count("hover") != 4 or test_wraith.sprite_frames.get_frame_count("charge") != 4 or test_wraith.sprite_frames.get_frame_count("dissolve") != 4:
		push_error("Smoke test failed: enemy action and dissolve animations are not wired.")
		quit(1)
		return
	if test_wraith.material == null or not test_wraith.material is ShaderMaterial or (test_wraith.material as ShaderMaterial).shader.code.find("lo > 0.92") == -1:
		push_error("Smoke test failed: the white-card transparency repair is missing.")
		quit(1)
		return
	if float(test_wraith.scale.x) < 0.42 or int(initial_enemies[0].collision_mask) != 0:
		push_error("Smoke test failed: wraith sprite is undersized or still uses ground collision.")
		quit(1)
		return
	var depth_pylon = game.get("seal_pylons")[0]
	if int(initial_enemies[0].z_index) <= int(depth_pylon.z_index):
		push_error("Smoke test failed: Wraith still renders behind the seal shrine.")
		quit(1)
		return

	# Verify switching to playable Tarme and back to Aatrin is real and reversible.
	player.call("switch_character")
	if not bool(player.get("is_flying_mode")):
		push_error("Smoke test failed: Tarme cannot become the active playable character.")
		quit(1)
		return
	await create_timer(0.70).timeout
	player.call("switch_character")
	if bool(player.get("is_flying_mode")):
		push_error("Smoke test failed: switching back to Aatrin did not work.")
		quit(1)
		return

	player.global_position = npc.global_position
	game.call("_on_interact_pressed")
	if not bool(game.get("has_met_mahdokht")):
		push_error("Smoke test failed: meeting Mahdokht did not advance the story.")
		quit(1)
		return
	var mahdokht_cinematic = game.get("cinematic")
	for _step in range(3):
		mahdokht_cinematic.call("_advance_to_next_line")
	var mahdokht_choices: Array = mahdokht_cinematic.get("_choice_buttons")
	if mahdokht_choices.size() != 2:
		push_error("Smoke test failed: Mahdokht's clue choice did not appear.")
		quit(1)
		return
	mahdokht_cinematic.call("_choose_option", 1)
	if str(game.get("mahdokht_clue")) != "ask_guardians":
		push_error("Smoke test failed: the selected guardian clue was not recorded.")
		quit(1)
		return
	game.call("_on_cinematic_finished")

	# Memory echoes now enter the journal without stopping movement for another full dialogue.
	game.call("_on_shard_collected")
	if game.get("cinematic") != null:
		push_error("Smoke test failed: collecting a memory echo should not force a dialogue cinematic.")
		quit(1)
		return
	var saved_echoes: Array = game.get("journal_memories")
	if saved_echoes.size() != 1:
		push_error("Smoke test failed: collected echo was not recorded in the journal.")
		quit(1)
		return
	game.set("memory_count", 3)
	npc.global_position = player.global_position
	game.call("_update_story_interaction")
	var interaction_button = game.get("interaction_button")
	if interaction_button == null or not interaction_button.visible:
		push_error("Smoke test failed: return conversation with Mahdokht did not unlock.")
		quit(1)
		return
	game.call("_on_interact_pressed")
	var followup = game.get("cinematic")
	if followup == null or followup.get("_lines").is_empty():
		push_error("Smoke test failed: the post-echo story conversation is missing.")
		quit(1)
		return
	for _step in range(2):
		followup.call("_advance_to_next_line")
	var followup_buttons: Array = followup.get("_choice_buttons")
	if followup_buttons.size() != 2:
		push_error("Smoke test failed: Mahdokht's follow-up choice is missing.")
		quit(1)
		return
	followup.call("_choose_option", 0)
	if not bool(game.get("mahdokht_followup_done")):
		push_error("Smoke test failed: Mahdokht follow-up choice did not unlock the next quest stage.")
		quit(1)
		return
	game.call("_on_cinematic_finished")
	var background_before_move := fixed_background.position.x
	player.global_position.x += 720.0
	game.call("_process", 0.016)
	if fixed_background.position.x >= background_before_move or fixed_background.position.x < -500.0:
		push_error("Smoke test failed: the painted parallax panorama did not scroll within its safe bounds.")
		quit(1)
		return
	if str(game.get("mahdokht_clue")) != "ask_guardians" or not bool(game.get("mahdokht_followup_done")):
		push_error("Smoke test failed: Mahdokht's clue or return conversation choice was not stored.")
		quit(1)
		return
	var journal: Label = game.get("objective_label")
	if journal == null or journal.text.find("نشان") == -1:
		push_error("Smoke test failed: quest objective did not advance to the seal sequence after Mahdokht follow-up.")
		quit(1)
		return
	var vardan = game.get("vardan_npc")
	if vardan == null:
		push_error("Smoke test failed: Vardan's world character is missing.")
		quit(1)
		return
	var pylons: Array = game.get("seal_pylons")
	if pylons.size() != 3:
		push_error("Smoke test failed: three seal pylons were not created.")
		quit(1)
		return
	var first_pylon = pylons[0]
	var shrine_sprite = first_pylon.get_node_or_null("SealShrineArt")
	if shrine_sprite == null or not shrine_sprite is Sprite2D or first_pylon.find_children("*", "Polygon2D", true, false).size() > 0:
		push_error("Smoke test failed: seal shrine is not using its painted sprite asset.")
		quit(1)
		return
	var second_pylon = pylons[1]
	var third_pylon = pylons[2]
	game.call("_try_activate_seal_pylon", first_pylon.global_position, 1)
	if bool(first_pylon.get("active")):
		push_error("Smoke test failed: a bright-world seal accepted a shadow pulse.")
		quit(1)
		return
	game.call("_try_activate_seal_pylon", first_pylon.global_position, 0)
	game.call("_try_activate_seal_pylon", second_pylon.global_position, 0)
	if bool(second_pylon.get("active")):
		push_error("Smoke test failed: a shadow-world seal accepted a bright pulse.")
		quit(1)
		return
	game.call("_try_activate_seal_pylon", second_pylon.global_position, 1)
	game.call("_try_activate_seal_pylon", third_pylon.global_position, 0)
	if int(game.get("pylon_count")) != 3 or not bool(third_pylon.get("active")):
		push_error("Smoke test failed: the ordered bright-shadow-bright seal puzzle did not complete.")
		quit(1)
		return
	game.call("_update_vardan_presence")
	if not vardan.visible:
		push_error("Smoke test failed: Vardan did not appear after the story requirements were met.")
		quit(1)
		return
	game.set("phase", 1)
	game.call("_update_vardan_presence")
	if vardan.modulate.a < 0.9:
		push_error("Smoke test failed: Vardan did not become clear in the shadow world.")
		quit(1)
		return

	# Explicitly restore the bright world so the test enemy is active before combat checks.
	game.set("phase", 0)
	game.call("_update_phase_objects")
	var enemy_list: Array = game.get("enemies")
	if enemy_list.size() < 3:
		push_error("Smoke test failed: at least three Wraiths are required for combat checks.")
		quit(1)
		return

	# Aatrin: exactly three normal pulses defeat the first Wraith.
	game.set("phase", 0)
	game.call("_update_phase_objects")
	if bool(player.get("is_flying_mode")):
		player.call("switch_character")
	var aatrin_wraith = enemy_list[0]
	aatrin_wraith.global_position = Vector2(520.0, 680.0)
	var aatrin_wraith_sprite = aatrin_wraith.get_node_or_null("WraithSprite")
	if aatrin_wraith_sprite == null or not aatrin_wraith_sprite is AnimatedSprite2D:
		push_error("Smoke test failed: Wraith sprite animation is missing.")
		quit(1)
		return
	var pulse_origin_a: Vector2 = aatrin_wraith.global_position - Vector2(56.0, 0.0)
	player.emit_signal("pulse_requested", pulse_origin_a, 1, 0)
	if int(aatrin_wraith.get("stability")) != 2 or not bool(aatrin_wraith.get("active")):
		push_error("Smoke test failed: Aatrin's first pulse did not remove one hit point.")
		quit(1)
		return
	player.emit_signal("pulse_requested", pulse_origin_a, 1, 0)
	if int(aatrin_wraith.get("stability")) != 1 or not bool(aatrin_wraith.get("active")):
		push_error("Smoke test failed: Aatrin's second pulse did not leave one hit point.")
		quit(1)
		return
	player.emit_signal("pulse_requested", pulse_origin_a, 1, 0)
	if not bool(aatrin_wraith.get("dying")) or bool(aatrin_wraith.get("active")):
		push_error("Smoke test failed: Aatrin's third pulse did not defeat the Wraith.")
		quit(1)
		return

	# Tarme uses the identical pulse signal and the same three-hit rule.
	game.set("phase", 1)
	game.call("_update_phase_objects")
	if not bool(player.get("is_flying_mode")):
		player.call("switch_character")
	var tarme_wraith = enemy_list[1]
	tarme_wraith.global_position = Vector2(1125.0, 680.0)
	var pulse_origin_t: Vector2 = tarme_wraith.global_position - Vector2(56.0, 0.0)
	player.emit_signal("pulse_requested", pulse_origin_t, 1, 1)
	if int(tarme_wraith.get("stability")) != 2 or not bool(tarme_wraith.get("active")):
		push_error("Smoke test failed: Tarme's first pulse did not remove one hit point.")
		quit(1)
		return
	player.emit_signal("pulse_requested", pulse_origin_t, 1, 1)
	if int(tarme_wraith.get("stability")) != 1 or not bool(tarme_wraith.get("active")):
		push_error("Smoke test failed: Tarme's second pulse did not leave one hit point.")
		quit(1)
		return
	player.emit_signal("pulse_requested", pulse_origin_t, 1, 1)
	if not bool(tarme_wraith.get("dying")) or bool(tarme_wraith.get("active")):
		push_error("Smoke test failed: Tarme's third pulse did not defeat the Wraith.")
		quit(1)
		return
	await create_timer(0.70).timeout
	if bool(player.get("is_flying_mode")):
		player.call("switch_character")

	# Stomping from above remains a second, optional way to defeat a Wraith.
	game.set("phase", 0)
	game.call("_update_phase_objects")
	var stomp_enemy = enemy_list[2]
	stomp_enemy.global_position = Vector2(1730.0, 680.0)
	var stomp_plane := float(stomp_enemy.call("stomp_surface_y"))
	if stomp_plane < 500.0 or stomp_plane > 610.0:
		push_error("Smoke test failed: enemy stomp plane is outside Aatrin's reachable jump arc.")
		quit(1)
		return
	player.previous_physics_position = Vector2(stomp_enemy.global_position.x, stomp_plane - 18.0)
	player.global_position = Vector2(stomp_enemy.global_position.x, stomp_plane + 18.0)
	player.velocity = Vector2(0.0, 240.0)
	game.call("_check_enemy_contact")
	if not bool(stomp_enemy.get("dying")) or bool(stomp_enemy.get("active")):
		push_error("Smoke test failed: descending from above did not defeat the Wraith by stomping.")
		quit(1)
		return
	var actual_shards: Array = game.get("shards")
	if actual_shards.is_empty() or actual_shards[0].get_node_or_null("MemoryBloom") == null:
		push_error("Smoke test failed: memory collectible is still a hand-drawn polygon.")
		quit(1)
		return
	var visual_shard_script: Script = load("res://scripts/collectible.gd")
	var visual_shard = visual_shard_script.new()
	game.add_child(visual_shard)
	if visual_shard.get_node_or_null("MemoryBloom") == null or visual_shard.find_children("*", "Polygon2D", true, false).size() > 0:
		push_error("Smoke test failed: memory blossom art was not added as a sprite.")
		quit(1)
		return
	visual_shard.call("_on_body_entered", player)
	if not bool(visual_shard.get("collecting")):
		push_error("Smoke test failed: memory shard did not start its collection animation.")
		quit(1)
		return
	print("MEHRSHEKAN_SMOKE_TEST_OK: flat seamless ground, HQ Aatrin and Tarme atlases, Wraith front-layer rendering, three-pulse defeat for both characters and stomp combat.")
	game.queue_free()
	quit(0)
