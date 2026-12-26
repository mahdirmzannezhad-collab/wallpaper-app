extends CanvasLayer
class_name MehrshekanMainMenu

signal start_pressed

const GAME_BACKDROP: Texture2D = preload("res://assets/backgrounds/azarkuh_hq.jpg")
const GAME_ICON: Texture2D = preload("res://assets/icons/mehrshekan_icon.jpg")

var _root: Control
var _buttons: Array[Button] = []
var _title: Label
var _subtitle: Label
var _info_panel: PanelContainer
var _info_label: Label
var _clock: float = 0.0
var _info_visible: bool = false

func _ready() -> void:
	layer = 40
	_build_menu()

func _process(delta: float) -> void:
	_clock += delta
	if _title:
		var pulse := 1.0 + sin(_clock * 1.25) * 0.005
		_title.scale = Vector2(pulse, pulse)

func _build_menu() -> void:
	var background := TextureRect.new()
	background.texture = GAME_BACKDROP
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	background.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	background.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	background.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(background)

	_root = Control.new()
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_root)

	var shade := ColorRect.new()
	shade.color = Color(0.008, 0.018, 0.035, 0.50)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.add_child(shade)

	var frame := PanelContainer.new()
	frame.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	frame.position = Vector2(-305, -295)
	frame.size = Vector2(610, 590)
	var frame_style := StyleBoxFlat.new()
	frame_style.bg_color = Color(0.022, 0.045, 0.067, 0.76)
	frame_style.border_color = Color(0.70, 0.52, 0.33, 0.72)
	frame_style.set_border_width_all(2)
	frame_style.set_corner_radius_all(18)
	frame_style.content_margin_left = 32
	frame_style.content_margin_right = 32
	frame_style.content_margin_top = 26
	frame_style.content_margin_bottom = 26
	frame.add_theme_stylebox_override("panel", frame_style)
	_root.add_child(frame)

	var stack := VBoxContainer.new()
	stack.alignment = BoxContainer.ALIGNMENT_CENTER
	stack.add_theme_constant_override("separation", 14)
	frame.add_child(stack)

	var emblem_slot := Control.new()
	emblem_slot.custom_minimum_size = Vector2(150, 150)
	emblem_slot.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	stack.add_child(emblem_slot)
	var emblem := TextureRect.new()
	emblem.name = "LauncherEmblem"
	emblem.texture = GAME_ICON
	emblem.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	emblem.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	emblem.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	emblem.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	emblem.mouse_filter = Control.MOUSE_FILTER_IGNORE
	emblem_slot.add_child(emblem)

	_title = Label.new()
	_title.text = "مِهرشکن"
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title.add_theme_font_size_override("font_size", 64)
	_title.add_theme_color_override("font_color", Color("#e6bd7c"))
	stack.add_child(_title)

	_subtitle = Label.new()
	_subtitle.text = "نام‌های گمشده"
	_subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_subtitle.add_theme_font_size_override("font_size", 26)
	_subtitle.add_theme_color_override("font_color", Color("#91d3d0"))
	stack.add_child(_subtitle)

	var chapter := Label.new()
	chapter.text = "فصل یکم  •  روستای خاموش"
	chapter.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	chapter.add_theme_font_size_override("font_size", 16)
	chapter.add_theme_color_override("font_color", Color("#c5bba8"))
	stack.add_child(chapter)

	var separator := ColorRect.new()
	separator.custom_minimum_size = Vector2(390, 2)
	separator.color = Color(0.70, 0.52, 0.33, 0.72)
	separator.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	stack.add_child(separator)

	var start_button := _make_button("شروع ماجراجویی", true)
	start_button.pressed.connect(_on_start)
	stack.add_child(start_button)

	var about_button := _make_button("جهان اَروان و شخصیت‌ها", false)
	about_button.pressed.connect(_toggle_info)
	stack.add_child(about_button)

	var settings_button := _make_button("راهنمای کنترل‌ها", false)
	settings_button.pressed.connect(_show_controls)
	stack.add_child(settings_button)

	var footer := Label.new()
	footer.text = "یک داستان درباره‌ی نام‌ها، خاطره‌ها و انتخاب"
	footer.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	footer.add_theme_font_size_override("font_size", 14)
	footer.add_theme_color_override("font_color", Color("#8199a4"))
	stack.add_child(footer)

	_info_panel = PanelContainer.new()
	_info_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER_RIGHT)
	_info_panel.position = Vector2(-302, -165)
	_info_panel.size = Vector2(285, 330)
	var info_style := StyleBoxFlat.new()
	info_style.bg_color = Color(0.025, 0.055, 0.078, 0.94)
	info_style.border_color = Color("#4ca9a8")
	info_style.set_border_width_all(2)
	info_style.set_corner_radius_all(12)
	info_style.content_margin_left = 18
	info_style.content_margin_right = 18
	info_style.content_margin_top = 18
	info_style.content_margin_bottom = 18
	_info_panel.add_theme_stylebox_override("panel", info_style)
	_root.add_child(_info_panel)
	_info_panel.visible = false
	_info_label = Label.new()
	_info_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_info_label.add_theme_font_size_override("font_size", 17)
	_info_label.add_theme_color_override("font_color", Color("#e9dfca"))
	_info_panel.add_child(_info_label)

	var build_tag := Label.new()
	build_tag.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	build_tag.position = Vector2(36, -42)
	build_tag.text = "MEHRSHEKAN  •  PROTOTYPE 0.13  •  ARVAN ARCHIVE"
	build_tag.add_theme_font_size_override("font_size", 13)
	build_tag.add_theme_color_override("font_color", Color(0.66, 0.74, 0.78, 0.65))
	_root.add_child(build_tag)

func _make_button(caption: String, primary: bool) -> Button:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = Vector2(440, 54)
	button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	button.add_theme_font_size_override("font_size", 21 if primary else 18)
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(0.10, 0.25, 0.31, 0.92) if primary else Color(0.045, 0.085, 0.11, 0.90)
	normal.border_color = Color("#d8ad71") if primary else Color("#557b83")
	normal.set_border_width_all(2 if primary else 1)
	normal.set_corner_radius_all(9)
	normal.content_margin_top = 8
	normal.content_margin_bottom = 8
	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = Color(0.16, 0.37, 0.41, 0.97) if primary else Color(0.08, 0.16, 0.20, 0.96)
	hover.border_color = Color("#f0d19a")
	var pressed := hover.duplicate() as StyleBoxFlat
	pressed.bg_color = Color(0.06, 0.15, 0.21, 1.0)
	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("pressed", pressed)
	button.add_theme_stylebox_override("focus", hover)
	button.add_theme_color_override("font_color", Color("#f1e7d2"))
	button.add_theme_color_override("font_hover_color", Color("#fff2d7"))
	_buttons.append(button)
	return button

func _on_start() -> void:
	for button in _buttons:
		button.disabled = true
	var tween := create_tween()
	tween.tween_property(_root, "modulate:a", 0.0, 0.28)
	tween.tween_callback(func(): start_pressed.emit())

func _toggle_info() -> void:
	_info_visible = not _info_visible
	_info_label.text = "اَروان سرزمینی است که هفت مُهر، خاطره‌های فراموش‌شدگان را پشت جهان سایه نگه داشته‌اند.\n\nآترین به دنبال خواهرش رستا می‌گردد؛ اما همه‌ی نگهبانان حقیقت را نمی‌گویند.\n\nقهرمانان، همراهان و دشمنان هرکدام داستان و دلیل خودشان را دارند."
	_info_panel.visible = _info_visible

func _show_controls() -> void:
	_info_label.text = "کنترل‌های بازی\n\nحرکت: دکمه‌های چپ و راست\nپرش: دکمه پرش\nپالس نور: آرام‌کردن پژواک‌ها\nتغییر جهان: رفت‌وآمد میان روشن و سایه\n\nدر کات‌سین‌ها برای کامل‌شدن متن یا رفتن به دیالوگ بعدی، صفحه را لمس کن."
	_info_panel.visible = true
	_info_visible = true
