extends CanvasLayer
class_name MehrshekanCinematicDialogue

signal sequence_finished
signal choice_selected(choice_id: String)

const CharacterArt = preload("res://scripts/character_art.gd")
const CinematicBackdrop = preload("res://scripts/cinematic_backdrop.gd")

var _root: Control
var _left_art: Node2D
var _right_art: Node2D
var _phone: PanelContainer
var _chat_column: VBoxContainer
var _chat_scroll: ScrollContainer
var _text_label: Label
var _hint_label: Label
var _progress_label: Label
var _speaker_label: Label
var _header_status: Label
var _continue_button: Button
var _choice_buttons: Array[Button] = []

var _lines: Array = []
var _line_index: int = -1
var _reveal_accumulator: float = 0.0
var _revealed: int = 0
var _finished: bool = false
var _waiting_choice: bool = false
var _current_line: Dictionary = {}
var _clock: float = 0.0

func _ready() -> void:
	layer = 30
	_build_interface()

func start_sequence(lines: Array) -> void:
	if _root == null:
		_build_interface()
	_lines = lines.duplicate(true)
	_line_index = -1
	_finished = false
	_waiting_choice = false
	_current_line = {}
	visible = true
	for child in _chat_column.get_children():
		child.queue_free()
	_choice_buttons.clear()
	_continue_button.disabled = false
	_continue_button.text = "ادامه  ›"
	var viewport_size := get_viewport().get_visible_rect().size
	var target_x := maxf(18.0, viewport_size.x - _phone.size.x - 38.0)
	_phone.visible = true
	_phone.position = Vector2(viewport_size.x + 32.0, 18.0)
	_phone.modulate.a = 0.0
	var intro_tween := create_tween()
	intro_tween.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	intro_tween.parallel().tween_property(_phone, "position:x", target_x, 0.58)
	intro_tween.parallel().tween_property(_phone, "modulate:a", 1.0, 0.44)
	_advance_to_next_line()

func _build_interface() -> void:
	var cinematic_backdrop := CinematicBackdrop.new()
	cinematic_backdrop.z_index = -20
	add_child(cinematic_backdrop)

	_root = Control.new()
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_root)

	var dim := ColorRect.new()
	dim.color = Color(0.012, 0.02, 0.035, 0.44)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.add_child(dim)

	var atmosphere := ColorRect.new()
	atmosphere.position = Vector2(0, 0)
	atmosphere.size = Vector2(690, 720)
	atmosphere.color = Color(0.04, 0.12, 0.17, 0.22)
	_root.add_child(atmosphere)

	var chapter_plate := PanelContainer.new()
	chapter_plate.position = Vector2(42, 42)
	chapter_plate.size = Vector2(590, 105)
	var plate_style := StyleBoxFlat.new()
	plate_style.bg_color = Color(0.025, 0.045, 0.065, 0.84)
	plate_style.border_color = Color(0.65, 0.48, 0.29, 0.76)
	plate_style.set_border_width_all(1)
	plate_style.border_width_left = 4
	plate_style.set_corner_radius_all(12)
	plate_style.content_margin_left = 20
	plate_style.content_margin_right = 18
	plate_style.content_margin_top = 12
	plate_style.content_margin_bottom = 10
	chapter_plate.add_theme_stylebox_override("panel", plate_style)
	_root.add_child(chapter_plate)

	var chapter_stack := VBoxContainer.new()
	chapter_stack.add_theme_constant_override("separation", 5)
	chapter_plate.add_child(chapter_stack)
	var chapter_kicker := Label.new()
	chapter_kicker.text = "MEHRSHEKAN  /  THE LOST NAMES"
	chapter_kicker.add_theme_font_size_override("font_size", 12)
	chapter_kicker.add_theme_color_override("font_color", Color("#75c9cb"))
	chapter_stack.add_child(chapter_kicker)
	var chapter_title := Label.new()
	chapter_title.text = "آذرکوه  |  فصل اول: مُهر نام"
	chapter_title.add_theme_font_size_override("font_size", 23)
	chapter_title.add_theme_color_override("font_color", Color("#f0d7ad"))
	chapter_stack.add_child(chapter_title)
	var chapter_subtitle := Label.new()
	chapter_subtitle.text = "کانال حافظه اضطراری · اتصال از طریق ترمه"
	chapter_subtitle.add_theme_font_size_override("font_size", 14)
	chapter_subtitle.add_theme_color_override("font_color", Color("#9ebbc0"))
	chapter_stack.add_child(chapter_subtitle)

	_left_art = CharacterArt.new() as Node2D
	_left_art.position = Vector2(350, 600)
	_left_art.scale = Vector2(1.38, 1.38)
	_left_art.z_index = 4
	_root.add_child(_left_art)

	_right_art = CharacterArt.new() as Node2D
	_right_art.position = Vector2(570, 620)
	_right_art.scale = Vector2(0.58, 0.58)
	_right_art.z_index = 3
	_root.add_child(_right_art)

	var character_glow := ColorRect.new()
	character_glow.position = Vector2(70, 620)
	character_glow.size = Vector2(550, 2)
	character_glow.color = Color(0.34, 0.77, 0.78, 0.32)
	_root.add_child(character_glow)

	_speaker_label = Label.new()
	_speaker_label.position = Vector2(72, 634)
	_speaker_label.size = Vector2(510, 42)
	_speaker_label.text = "آترین"
	_speaker_label.add_theme_font_size_override("font_size", 22)
	_speaker_label.add_theme_color_override("font_color", Color("#f0d5a5"))
	_root.add_child(_speaker_label)

	_progress_label = Label.new()
	_progress_label.position = Vector2(72, 676)
	_progress_label.size = Vector2(510, 22)
	_progress_label.text = "روایت تعاملی"
	_progress_label.add_theme_font_size_override("font_size", 13)
	_progress_label.add_theme_color_override("font_color", Color("#8fb9bd"))
	_root.add_child(_progress_label)

	_build_phone()

func _build_phone() -> void:
	_phone = PanelContainer.new()
	# Use top-left anchoring and an explicit viewport-space position. Mixing a top-right
	# anchor with negative position offsets made the message panel disappear on Android.
	_phone.set_anchors_preset(Control.PRESET_TOP_LEFT)
	_phone.size = Vector2(520, minf(684.0, get_viewport().get_visible_rect().size.y - 36.0))
	_phone.position = Vector2(maxf(18.0, get_viewport().get_visible_rect().size.x - _phone.size.x - 38.0), 18.0)
	_phone.z_index = 20
	_phone.visible = true
	_phone.mouse_filter = Control.MOUSE_FILTER_STOP
	var device_style := StyleBoxFlat.new()
	device_style.bg_color = Color("#111923")
	device_style.border_color = Color("#b58a55")
	device_style.set_border_width_all(3)
	device_style.set_corner_radius_all(42)
	device_style.content_margin_left = 11
	device_style.content_margin_right = 11
	device_style.content_margin_top = 11
	device_style.content_margin_bottom = 11
	_phone.add_theme_stylebox_override("panel", device_style)
	_root.add_child(_phone)

	var inner := PanelContainer.new()
	inner.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	inner.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var screen_style := StyleBoxFlat.new()
	screen_style.bg_color = Color("#101a25")
	screen_style.border_color = Color("#324454")
	screen_style.set_border_width_all(1)
	screen_style.set_corner_radius_all(31)
	screen_style.content_margin_left = 13
	screen_style.content_margin_right = 13
	screen_style.content_margin_top = 10
	screen_style.content_margin_bottom = 12
	inner.add_theme_stylebox_override("panel", screen_style)
	_phone.add_child(inner)

	var phone_margin := MarginContainer.new()
	phone_margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	phone_margin.size_flags_vertical = Control.SIZE_EXPAND_FILL
	phone_margin.add_theme_constant_override("margin_left", 8)
	phone_margin.add_theme_constant_override("margin_right", 8)
	phone_margin.add_theme_constant_override("margin_top", 8)
	phone_margin.add_theme_constant_override("margin_bottom", 5)
	inner.add_child(phone_margin)

	var phone_box := VBoxContainer.new()
	phone_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	phone_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	phone_box.add_theme_constant_override("separation", 7)
	phone_margin.add_child(phone_box)

	var status_row := HBoxContainer.new()
	status_row.custom_minimum_size = Vector2(0, 24)
	phone_box.add_child(status_row)
	var time_label := Label.new()
	time_label.text = "۰۹:۴۱"
	time_label.add_theme_font_size_override("font_size", 14)
	time_label.add_theme_color_override("font_color", Color("#d7e2e7"))
	status_row.add_child(time_label)
	var status_spacer := Control.new()
	status_spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	status_row.add_child(status_spacer)
	var network_label := Label.new()
	network_label.text = "● ● ●   ▰"
	network_label.add_theme_font_size_override("font_size", 13)
	network_label.add_theme_color_override("font_color", Color("#85d6cf"))
	status_row.add_child(network_label)

	var header := PanelContainer.new()
	header.custom_minimum_size = Vector2(0, 72)
	var header_style := StyleBoxFlat.new()
	header_style.bg_color = Color("#182735")
	header_style.border_color = Color("#3c5663")
	header_style.set_border_width_all(1)
	header_style.set_corner_radius_all(15)
	header_style.content_margin_left = 10
	header_style.content_margin_right = 10
	header_style.content_margin_top = 7
	header_style.content_margin_bottom = 7
	header.add_theme_stylebox_override("panel", header_style)
	phone_box.add_child(header)

	var header_row := HBoxContainer.new()
	header_row.add_theme_constant_override("separation", 11)
	header.add_child(header_row)

	var avatar := PanelContainer.new()
	avatar.custom_minimum_size = Vector2(50, 50)
	var avatar_style := StyleBoxFlat.new()
	avatar_style.bg_color = Color("#24505a")
	avatar_style.border_color = Color("#69d0cc")
	avatar_style.set_border_width_all(1)
	avatar_style.set_corner_radius_all(25)
	avatar.add_theme_stylebox_override("panel", avatar_style)
	header_row.add_child(avatar)
	var avatar_letter := Label.new()
	avatar_letter.text = "ت"
	avatar_letter.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	avatar_letter.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	avatar_letter.add_theme_font_size_override("font_size", 27)
	avatar_letter.add_theme_color_override("font_color", Color("#e0f4ef"))
	avatar.add_child(avatar_letter)

	var title_stack := VBoxContainer.new()
	title_stack.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_stack.add_theme_constant_override("separation", 1)
	header_row.add_child(title_stack)
	var contact := Label.new()
	contact.text = "ترمه"
	contact.add_theme_font_size_override("font_size", 21)
	contact.add_theme_color_override("font_color", Color("#f0d8b2"))
	title_stack.add_child(contact)
	_header_status = Label.new()
	_header_status.text = "کانال حافظه رستا"
	_header_status.add_theme_font_size_override("font_size", 12)
	_header_status.add_theme_color_override("font_color", Color("#8cc9c7"))
	title_stack.add_child(_header_status)

	var separator := ColorRect.new()
	separator.custom_minimum_size = Vector2(0, 2)
	separator.color = Color(0.55, 0.69, 0.69, 0.22)
	phone_box.add_child(separator)

	_chat_scroll = ScrollContainer.new()
	_chat_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_chat_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_chat_scroll.custom_minimum_size = Vector2(0, 420)
	_chat_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	phone_box.add_child(_chat_scroll)

	_chat_column = VBoxContainer.new()
	_chat_column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_chat_column.add_theme_constant_override("separation", 11)
	_chat_scroll.add_child(_chat_column)

	var footer := PanelContainer.new()
	footer.custom_minimum_size = Vector2(0, 59)
	var footer_style := StyleBoxFlat.new()
	footer_style.bg_color = Color("#172633")
	footer_style.border_color = Color("#344b58")
	footer_style.set_border_width_all(1)
	footer_style.set_corner_radius_all(16)
	footer_style.content_margin_left = 10
	footer_style.content_margin_right = 8
	footer_style.content_margin_top = 5
	footer_style.content_margin_bottom = 5
	footer.add_theme_stylebox_override("panel", footer_style)
	phone_box.add_child(footer)

	var footer_row := HBoxContainer.new()
	footer_row.add_theme_constant_override("separation", 9)
	footer.add_child(footer_row)
	_hint_label = Label.new()
	_hint_label.text = "پیام‌های رمزگذاری‌شده"
	_hint_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_hint_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_hint_label.add_theme_font_size_override("font_size", 13)
	_hint_label.add_theme_color_override("font_color", Color("#9bb8bc"))
	footer_row.add_child(_hint_label)
	_continue_button = Button.new()
	_continue_button.text = "ادامه  ›"
	_continue_button.custom_minimum_size = Vector2(116, 43)
	_continue_button.add_theme_font_size_override("font_size", 16)
	_continue_button.pressed.connect(_advance)
	footer_row.add_child(_continue_button)

func _process(delta: float) -> void:
	_clock += delta
	if _finished or _current_line.is_empty() or not is_instance_valid(_text_label):
		return
	var full_length := _text_label.text.length()
	if _revealed >= full_length:
		return
	_reveal_accumulator += delta * float(_current_line.get("typing_speed", 34.0))
	var target := mini(full_length, int(_reveal_accumulator))
	if target > _revealed:
		_revealed = target
		_text_label.visible_characters = _revealed
		if _revealed >= full_length:
			_hint_label.text = "برای ادامه لمس کن"
			_header_status.text = "پیام دریافت شد"

func _unhandled_input(event: InputEvent) -> void:
	if _finished or not visible or _waiting_choice:
		return
	var advance := false
	if event is InputEventScreenTouch and event.pressed:
		advance = true
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		advance = true
	elif event is InputEventKey and event.pressed and not event.echo:
		advance = event.keycode == KEY_SPACE or event.keycode == KEY_ENTER or event.keycode == KEY_KP_ENTER
	if advance:
		_advance()
		get_viewport().set_input_as_handled()

func _advance() -> void:
	if _finished or _waiting_choice:
		return
	if not is_instance_valid(_text_label):
		_advance_to_next_line()
		return
	var full_length := _text_label.text.length()
	if _revealed < full_length:
		_revealed = full_length
		_text_label.visible_characters = full_length
		_hint_label.text = "برای ادامه لمس کن"
		_header_status.text = "پیام خوانده شد"
		return
	_advance_to_next_line()

func _advance_to_next_line() -> void:
	_line_index += 1
	if _line_index >= _lines.size():
		_finished = true
		if is_instance_valid(_left_art):
			_left_art.call("set_talking", false)
		if is_instance_valid(_right_art):
			_right_art.call("set_talking", false)
		var exit_tween := create_tween()
		exit_tween.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
		exit_tween.parallel().tween_property(_phone, "position:x", 1320.0, 0.38)
		exit_tween.parallel().tween_property(_phone, "modulate:a", 0.0, 0.3)
		exit_tween.tween_callback(func():
			visible = false
			sequence_finished.emit()
		)
		return
	_present_line(_lines[_line_index])

func _present_line(line: Dictionary) -> void:
	_current_line = line
	_reveal_accumulator = 0.0
	_revealed = 0
	_waiting_choice = false
	_continue_button.disabled = false
	_continue_button.text = "ادامه  ›"
	_update_progress()

	var kind := str(line.get("kind", "dialogue"))
	var speaker := str(line.get("speaker", "aatrin"))
	var mood := str(line.get("expression", "neutral"))
	var speaker_name := str(line.get("name", _display_name(speaker)))
	var declared_left := str(line.get("left_character", "aatrin"))
	var declared_right := str(line.get("right_character", "rasta"))
	var other := declared_right if speaker == declared_left else declared_left

	_left_art.call("set_character", _character_id(speaker))
	_left_art.call("set_motion", "thought" if kind == "thought" else "talk")
	_left_art.call("set_expression", mood)
	_left_art.call("set_talking", kind != "thought")
	_left_art.visible = true
	_left_art.position = Vector2(350, 600)
	_left_art.scale = Vector2(1.38, 1.38)
	_left_art.modulate = Color.WHITE

	_right_art.call("set_character", _character_id(other))
	_right_art.call("set_motion", "idle")
	_right_art.call("set_expression", "neutral")
	_right_art.call("set_talking", false)
	_right_art.visible = kind != "thought"
	_right_art.position = Vector2(570, 620)
	_right_art.scale = Vector2(0.58, 0.58)
	_right_art.modulate = Color(0.72, 0.82, 0.84, 0.92)

	_speaker_label.text = speaker_name if kind != "thought" else "آترین  |  صدای درون"
	_speaker_label.add_theme_color_override("font_color", Color("#8ed7d4") if kind == "thought" else Color("#f0d5a5"))
	_header_status.text = "یادداشت شخصی" if kind == "thought" else "پیام جدید · در حال رمزگشایی"
	var is_player_message := speaker == "aatrin" or kind == "thought"
	_text_label = _add_chat_bubble(speaker, speaker_name, str(line.get("text", "")), kind == "thought", is_player_message)
	_text_label.visible_characters = 0
	_hint_label.text = "در حال دریافت پیام..."
	_animate_entry(kind)

	if line.has("choices"):
		_waiting_choice = true
		_continue_button.disabled = true
		_continue_button.text = "انتخاب پاسخ"
		_hint_label.text = "یکی از پاسخ‌ها را انتخاب کن"
		_add_choices(line.get("choices", []))

func _add_chat_bubble(speaker: String, speaker_name: String, message: String, thought: bool, from_player: bool) -> Label:
	var row := HBoxContainer.new()
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_theme_constant_override("separation", 5)
	_chat_column.add_child(row)

	var bubble := PanelContainer.new()
	bubble.custom_minimum_size = Vector2(385, 0)
	bubble.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	var bubble_style := StyleBoxFlat.new()
	if thought:
		bubble_style.bg_color = Color("#202a42")
		bubble_style.border_color = Color("#8274bd")
	elif from_player:
		bubble_style.bg_color = Color("#193846")
		bubble_style.border_color = Color("#4eb8b3")
	else:
		bubble_style.bg_color = Color("#2d2c36")
		bubble_style.border_color = Color("#ac8758")
	bubble_style.set_border_width_all(1)
	bubble_style.border_width_right = 3 if from_player else 1
	bubble_style.border_width_left = 3 if not from_player else 1
	bubble_style.set_corner_radius_all(17)
	bubble_style.content_margin_left = 13
	bubble_style.content_margin_right = 13
	bubble_style.content_margin_top = 9
	bubble_style.content_margin_bottom = 10
	bubble.add_theme_stylebox_override("panel", bubble_style)

	var body := VBoxContainer.new()
	body.add_theme_constant_override("separation", 4)
	bubble.add_child(body)
	var name_label := Label.new()
	name_label.text = "یادداشت آترین" if thought else speaker_name
	name_label.add_theme_font_size_override("font_size", 13)
	name_label.add_theme_color_override("font_color", Color("#a6d8d2") if from_player else Color("#e1ba83"))
	body.add_child(name_label)

	var message_label := Label.new()
	message_label.text = message
	message_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	message_label.custom_minimum_size = Vector2(0, 46)
	message_label.add_theme_font_size_override("font_size", 17)
	message_label.add_theme_color_override("font_color", Color("#e2edf0") if not thought else Color("#e1dcf5"))
	body.add_child(message_label)

	var stamp := Label.new()
	stamp.text = "اکنون  ·  " + ("یادداشت" if thought else "رمزگذاری‌شده")
	stamp.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	stamp.add_theme_font_size_override("font_size", 10)
	stamp.add_theme_color_override("font_color", Color("#7d9da4"))
	body.add_child(stamp)

	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if from_player:
		row.add_child(spacer)
		row.add_child(bubble)
	else:
		row.add_child(bubble)
		row.add_child(spacer)
	call_deferred("_scroll_chat_to_bottom")
	return message_label

func _add_choices(choices: Array) -> void:
	var choice_panel := PanelContainer.new()
	var choice_style := StyleBoxFlat.new()
	choice_style.bg_color = Color("#172633")
	choice_style.border_color = Color("#8b704f")
	choice_style.set_border_width_all(1)
	choice_style.set_corner_radius_all(15)
	choice_style.content_margin_left = 11
	choice_style.content_margin_right = 11
	choice_style.content_margin_top = 10
	choice_style.content_margin_bottom = 10
	choice_panel.add_theme_stylebox_override("panel", choice_style)
	_chat_column.add_child(choice_panel)
	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation", 8)
	choice_panel.add_child(stack)
	var caption := Label.new()
	caption.text = "انتخاب آترین"
	caption.add_theme_font_size_override("font_size", 14)
	caption.add_theme_color_override("font_color", Color("#e7c28d"))
	stack.add_child(caption)
	_choice_buttons.clear()
	for index in range(choices.size()):
		var option: Dictionary = choices[index]
		var button := Button.new()
		button.text = str(option.get("text", "ادامه"))
		button.custom_minimum_size = Vector2(0, 48)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.add_theme_font_size_override("font_size", 15)
		button.add_theme_color_override("font_color", Color("#e4eff0"))
		var normal := StyleBoxFlat.new()
		normal.bg_color = Color("#213d4b")
		normal.border_color = Color("#4d9696")
		normal.set_border_width_all(1)
		normal.set_corner_radius_all(11)
		normal.content_margin_left = 9
		normal.content_margin_right = 9
		button.add_theme_stylebox_override("normal", normal)
		var hover := normal.duplicate() as StyleBoxFlat
		hover.bg_color = Color("#2a5260")
		button.add_theme_stylebox_override("hover", hover)
		button.pressed.connect(_choose_option.bind(index))
		stack.add_child(button)
		_choice_buttons.append(button)
	call_deferred("_scroll_chat_to_bottom")

func _choose_option(index: int) -> void:
	if not _waiting_choice or index < 0:
		return
	var choices: Array = _current_line.get("choices", [])
	if index >= choices.size():
		return
	var option: Dictionary = choices[index]
	choice_selected.emit(str(option.get("id", "")))
	_waiting_choice = false
	for button in _choice_buttons:
		if is_instance_valid(button):
			button.disabled = true
	_add_chat_bubble("aatrin", "آترین", str(option.get("text", "")), false, true)
	var response: Dictionary = option.get("response", {})
	if not response.is_empty():
		_lines.insert(_line_index + 1, response)
	_advance_to_next_line()

func _scroll_chat_to_bottom() -> void:
	if not is_instance_valid(_chat_scroll):
		return
	await get_tree().process_frame
	if is_instance_valid(_chat_scroll):
		_chat_scroll.scroll_vertical = int(_chat_scroll.get_v_scroll_bar().max_value)

func _animate_entry(kind: String) -> void:
	_left_art.scale = Vector2(1.24, 1.24)
	_left_art.modulate.a = 0.74
	var portrait_tween := create_tween()
	portrait_tween.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	portrait_tween.parallel().tween_property(_left_art, "scale", Vector2(1.38, 1.38), 0.30)
	portrait_tween.parallel().tween_property(_left_art, "modulate:a", 1.0, 0.24)
	if kind == "thought":
		_header_status.text = "یادداشت شخصی · فقط برای آترین"

func _update_progress() -> void:
	if _progress_label:
		_progress_label.text = "پیام  %02d  /  %02d" % [mini(_line_index + 1, _lines.size()), _lines.size()]

func _character_id(key: String) -> int:
	match key:
		"rasta":
			return CharacterArt.Character.RASTA
		"mahdokht":
			return CharacterArt.Character.MAHDOKHT
		"vardan":
			return CharacterArt.Character.VARDAN
		"tarme":
			return CharacterArt.Character.TARME
		_:
			return CharacterArt.Character.AATRIN

func _display_name(key: String) -> String:
	match key:
		"rasta":
			return "رستا"
		"mahdokht":
			return "ماه‌دخت"
		"vardan":
			return "وردان"
		"tarme":
			return "ترمه"
		_:
			return "آترین"
