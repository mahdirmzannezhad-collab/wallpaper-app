extends SceneTree

const MAIN_SCENE := preload("res://scenes/main.tscn")

func _initialize() -> void:
	call_deferred("_run_smoke_test")

func _run_smoke_test() -> void:
	var game := MAIN_SCENE.instantiate() as Node2D
	root.add_child(game)
	await process_frame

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

	if chat_column.get_child_count() < 1:
		push_error("Smoke test failed: opening message was not added to chat history.")
		quit(1)
		return

	# Advance from the opening line to the authored two-option choice.
	for _step in range(6):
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

	print("MEHRSHEKAN_SMOKE_TEST_OK: menu, phone interface, chat and branching response.")
	game.queue_free()
	quit(0)
