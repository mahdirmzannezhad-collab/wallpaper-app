extends CanvasLayer
class_name MehrshekanCinematicDialogue

signal sequence_finished

const CharacterArt = preload("res://scripts/character_art.gd")
const CinematicBackdrop = preload("res://scripts/cinematic_backdrop.gd")

var _root: Control
var _left_art: MehrshekanCharacterArt
var _right_art: MehrshekanCharacterArt
var _dialogue_panel: PanelContainer
var _name_label: Label
var _text_label: Label
var _hint_label: Label
var _chapter_label: Label
var _progress_label: Label
var _lines: Array = []
var _line_index: int = -1
var _reveal_accumulator: float = 0.0
var _revealed: int = 0
var _finished: bool = false
var _current_line: Dictionary = {}

func _ready() -> void:
	layer = 30
	_build_interface()

func start_sequence(lines: Array) -> void:
	if _root == null:
		_build_interface()
	_lines = lines.duplicate(true)
	_line_index = -1
	_finished = false
	visible = true
	_advance_to_next_line()

func _build_interface() -> void:
	var cinematic_backdrop := CinematicBackdrop.new()
	cinematic_backdrop.z_index = -20
	add_child(cinematic_backdrop)
	_root = Control.new()
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_root)

	var backdrop := ColorRect.new()
	backdrop.color = Color(0.018, 0.027, 0.052, 0.46)
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.add_child(backdrop)

	var glow := ColorRect.new()
	glow.position = Vector2(0, 0)
	glow.size = Vector2(1280, 465)
	glow.color = Color(0.08, 0.18, 0.25, 0.28)
	_root.add_child(glow)

	var top_rule := ColorRect.new()
	top_rule.position = Vector2(34, 28)
	top_rule.size = Vector2(1212, 2)
	top_rule.color = Color(0.72, 0.52, 0.30, 0.72)
	_root.add_child(top_rule)

	_chapter_label = Label.new()
	_chapter_label.position = Vector2(40, 43)
	_chapter_label.size = Vector2(750, 34)
	_chapter_label.text = "اَروان  /  آذرکوه  /  فصل اول"
	_chapter_label.add_theme_font_size_override("font_size", 18)
	_chapter_label.add_theme_color_override("font_color", Color("#d9bd8b"))
	_root.add_child(_chapter_label)

	_progress_label = Label.new()
	_progress_label.position = Vector2(990, 43)
	_progress_label.size = Vector2(250, 34)
	_progress_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_progress_label.add_theme_font_size_override("font_size", 16)
	_progress_label.add_theme_color_override("font_color", Color("#92b7bc"))
	_root.add_child(_progress_label)

	var stage_rule := ColorRect.new()
	stage_rule.position = Vector2(40, 464)
	stage_rule.size = Vector2(1200, 1)
	stage_rule.color = Color(0.48, 0.62, 0.67, 0.25)
	_root.add_child(stage_rule)

	_left_art = CharacterArt.new() as MehrshekanCharacterArt
	_left_art.character_id = CharacterArt.Character.AATRIN
	_left_art.position = Vector2(355, 532)
	_left_art.scale = Vector2(1.42, 1.42)
	_left_art.z_index = 4
	_root.add_child(_left_art)

	_right_art = CharacterArt.new() as MehrshekanCharacterArt
	_right_art.character_id = CharacterArt.Character.RASTA
	_right_art.position = Vector2(940, 532)
	_right_art.scale = Vector2(1.35, 1.35)
	_right_art.z_index = 4
	_root.add_child(_right_art)

	_dialogue_panel = PanelContainer.new()
	_dialogue_panel.position = Vector2(30, 492)
	_dialogue_panel.size = Vector2(1220, 198)
	_dialogue_panel.z_index = 10
	_dialogue_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color(0.035, 0.055, 0.078, 0.97)
	panel_style.border_color = Color(0.63, 0.48, 0.31, 0.92)
	panel_style.set_border_width_all(2)
	panel_style.border_width_left = 6
	panel_style.set_corner_radius_all(12)
	panel_style.content_margin_left = 28
	panel_style.content_margin_right = 28
	panel_style.content_margin_top = 16
	panel_style.content_margin_bottom = 14
	_dialogue_panel.add_theme_stylebox_override("panel", panel_style)
	_root.add_child(_dialogue_panel)

	var dialogue_stack := VBoxContainer.new()
	dialogue_stack.add_theme_constant_override("separation", 8)
	_dialogue_panel.add_child(dialogue_stack)

	_name_label = Label.new()
	_name_label.text = "آترین"
	_name_label.add_theme_font_size_override("font_size", 19)
	_name_label.add_theme_color_override("font_color", Color("#e4b96e"))
	dialogue_stack.add_child(_name_label)

	_text_label = Label.new()
	_text_label.text = ""
	_text_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_text_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_text_label.add_theme_font_size_override("font_size", 25)
	_text_label.add_theme_color_override("font_color", Color("#f0e8d9"))
	dialogue_stack.add_child(_text_label)

	var footer := HBoxContainer.new()
	footer.alignment = BoxContainer.ALIGNMENT_END
	dialogue_stack.add_child(footer)

	_hint_label = Label.new()
	_hint_label.text = "برای ادامه لمس کن  ›"
	_hint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_hint_label.add_theme_font_size_override("font_size", 15)
	_hint_label.add_theme_color_override("font_color", Color("#8ebfc1"))
	footer.add_child(_hint_label)

	_update_progress()

func _process(delta: float) -> void:
	if _finished or _current_line.is_empty():
		return
	var full_length := _text_label.text.length()
	if _revealed >= full_length:
		return
	_reveal_accumulator += delta * float(_current_line.get("typing_speed", 39.0))
	var target := mini(full_length, int(_reveal_accumulator))
	if target > _revealed:
		_revealed = target
		_text_label.visible_characters = _revealed
		if _revealed >= full_length:
			_hint_label.text = "برای ادامه لمس کن  ›"

func _unhandled_input(event: InputEvent) -> void:
	if _finished or not visible:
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
	if _current_line.is_empty():
		_advance_to_next_line()
		return
	var full_length := _text_label.text.length()
	if _revealed < full_length:
		_revealed = full_length
		_text_label.visible_characters = full_length
		_hint_label.text = "برای ادامه لمس کن  ›"
		return
	_advance_to_next_line()

func _advance_to_next_line() -> void:
	_line_index += 1
	if _line_index >= _lines.size():
		_finished = true
		_left_art.set_talking(false)
		_right_art.set_talking(false)
		visible = false
		sequence_finished.emit()
		return
	_present_line(_lines[_line_index])

func _present_line(line: Dictionary) -> void:
	_current_line = line
	_reveal_accumulator = 0.0
	_revealed = 0
	_update_progress()

	var kind := str(line.get("kind", "dialogue"))
	var speaker := str(line.get("speaker", "aatrin"))
	var left_key := str(line.get("left_character", "aatrin"))
	var right_key := str(line.get("right_character", "rasta"))
	var mood := str(line.get("expression", "neutral"))
	var speaker_name := str(line.get("name", _display_name(speaker)))

	_left_art.set_character(_character_id(left_key))
	_right_art.set_character(_character_id(right_key))
	_left_art.visible = true
	_right_art.visible = kind != "thought"

	if kind == "thought":
		_left_art.position = Vector2(570, 538)
		_left_art.scale = Vector2(1.62, 1.62)
		_left_art.modulate = Color.WHITE
		_left_art.set_motion("thought")
		_left_art.set_expression(mood)
		_left_art.set_talking(false)
		_right_art.visible = false
		_name_label.text = str(line.get("thought_label", "در ذهن آترین"))
		_name_label.add_theme_color_override("font_color", Color("#88d5df"))
		_text_label.add_theme_color_override("font_color", Color("#d9eff0"))
	else:
		var speaker_is_left := speaker == left_key
		if speaker_is_left:
			_left_art.position = Vector2(390, 532)
			_left_art.scale = Vector2(1.58, 1.58)
			_right_art.position = Vector2(1015, 532)
			_right_art.scale = Vector2(1.18, 1.18)
		else:
			_left_art.position = Vector2(265, 532)
			_left_art.scale = Vector2(1.18, 1.18)
			_right_art.position = Vector2(890, 532)
			_right_art.scale = Vector2(1.58, 1.58)
		_left_art.modulate = Color.WHITE if speaker_is_left else Color(0.62, 0.69, 0.73, 0.84)
		_right_art.modulate = Color.WHITE if not speaker_is_left else Color(0.62, 0.69, 0.73, 0.84)
		_left_art.set_motion("talk" if speaker_is_left else "idle")
		_right_art.set_motion("talk" if not speaker_is_left else "idle")
		_left_art.set_talking(speaker_is_left)
		_right_art.set_talking(not speaker_is_left)
		if speaker_is_left:
			_left_art.set_expression(mood)
		else:
			_right_art.set_expression(mood)
		_name_label.text = speaker_name
		_name_label.add_theme_color_override("font_color", Color("#e4b96e"))
		_text_label.add_theme_color_override("font_color", Color("#f0e8d9"))

	_text_label.text = str(line.get("text", ""))
	_text_label.visible_characters = 0
	_hint_label.text = "در حال گفت‌وگو..."
	_animate_entry(kind, speaker == left_key)

func _animate_entry(kind: String, speaker_is_left: bool) -> void:
	if kind == "thought":
		_left_art.scale = Vector2(1.48, 1.48)
		var thought_tween := create_tween()
		thought_tween.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		thought_tween.tween_property(_left_art, "scale", Vector2(1.62, 1.62), 0.26)
		return
	var active_art := _left_art if speaker_is_left else _right_art
	var target_scale := Vector2(1.58, 1.58)
	var start_scale := Vector2(1.38, 1.38)
	if str(_current_line.get("right_character", "")) == "tarme" and not speaker_is_left:
		target_scale = Vector2(2.35, 2.35)
		active_art.position.y = 485.0
	active_art.scale = start_scale
	var tween := create_tween()
	tween.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(active_art, "scale", target_scale, 0.24)

func _update_progress() -> void:
	if _progress_label:
		_progress_label.text = "روایت  %02d / %02d" % [mini(_line_index + 1, _lines.size()), _lines.size()]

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
