extends Node2D
## Hidden Ones: The Lamplight Ledger — scene shell, story flow, overlays,
## audio and touch/keyboard-free pointer UI.

const Data = preload("res://scripts/data.gd")
const LedgerState = preload("res://scripts/ledger_state.gd")
const MetaState = preload("res://scripts/meta_state.gd")
const BackdropView = preload("res://scripts/backdrop_view.gd")
const SceneView = preload("res://scripts/scene_view.gd")
const BoardView = preload("res://scripts/board_view.gd")
const CrestView = preload("res://scripts/crest_view.gd")

const FONT_SERIF = preload("res://assets/fonts/DejaVuSerif.ttf")
const FONT_BOLD = preload("res://assets/fonts/DejaVuSerif-Bold.ttf")
const FONT_ITALIC = preload("res://assets/fonts/DejaVuSerif-Italic.ttf")

const COL_TEXT := Color(0.94, 0.89, 0.79)
const COL_DIM := Color(0.67, 0.61, 0.51)
const COL_FAINT := Color(0.47, 0.42, 0.36)
const COL_ACCENT := Color(0.95, 0.74, 0.42)
const COL_TEAL := Color(0.45, 0.80, 0.75)
const COL_CARD := Color(0.068, 0.075, 0.082, 0.985)
const COL_BORDER := Color(0.45, 0.35, 0.23, 0.95)
const COL_RED := Color(0.78, 0.28, 0.24)

var state: LedgerState
var meta: MetaState
var backdrop: Control
var scene_view: Control
var board_view: Control

var ui_layer: CanvasLayer
var ui_root: Control
var overlay_layer: CanvasLayer
var overlay_root: Control
var overlay_kind := ""
var sub_return := "title"
var screen := "title"
var capture_mode := false
var test_mode := false

var chapter_label: Label
var insight_label: Label
var chapter_title_label: Label
var hint_btn: Button
var menu_btn: Button
var dialogue_tap_btn: Button
var dialogue_panel: Panel
var speaker_label: Label
var dialogue_label: Label
var dialogue_hint_label: Label
var order_panel: Panel
var order_step_label: Label
var order_title_label: Label
var order_prompt_label: Label
var order_req_label: Label
var deliver_btn: Button
var source_buttons: Dictionary = {}
var info_label: Label
var footer_label: Label

var dialogue_active := false
var dialogue_lines: Array = []
var dialogue_index := 0
var dialogue_callback := ""
var info_text := ""

var ambient_player: AudioStreamPlayer
var sfx_player: AudioStreamPlayer
var sfx_cache: Dictionary = {}
var last_sfx := ""
var last_result := ""


func _ready() -> void:
	capture_mode = OS.get_environment("LAMPLIGHT_CAPTURE") == "1"
	test_mode = OS.get_environment("LAMPLIGHT_TEST") == "1"
	var save_path := MetaState.DEFAULT_SAVE_PATH
	if capture_mode:
		save_path = "user://lamplight_capture_save.json"
	elif test_mode:
		save_path = "user://lamplight_test_save.json"
	meta = MetaState.new(save_path)
	if not (capture_mode or test_mode):
		meta.load_save()
	state = LedgerState.new()
	if meta.has_progress():
		state.load_dict(meta.load_progress())
	_build_scene()
	_build_ui()
	_build_audio()
	_layout_ui()
	get_viewport().size_changed.connect(_on_view_resized)
	_apply_settings()
	show_title()


func _build_scene() -> void:
	backdrop = BackdropView.new()
	backdrop.name = "Backdrop"
	backdrop.size = get_viewport_rect().size
	add_child(backdrop)
	scene_view = SceneView.new()
	scene_view.name = "SceneView"
	add_child(scene_view)
	board_view = BoardView.new()
	board_view.name = "BoardView"
	board_view.state = state
	add_child(board_view)
	board_view.tile_pressed.connect(_on_tile_pressed)
	board_view.drag_merge_requested.connect(_on_board_drag)
	overlay_layer = CanvasLayer.new()
	overlay_layer.layer = 5
	add_child(overlay_layer)


func _build_ui() -> void:
	ui_layer = CanvasLayer.new()
	ui_layer.layer = 2
	add_child(ui_layer)
	ui_root = Control.new()
	ui_root.name = "GameUI"
	ui_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui_layer.add_child(ui_root)

	# Order card background.
	order_panel = Panel.new()
	order_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	order_panel.add_theme_stylebox_override("panel", _stylebox(Color(0.055, 0.068, 0.078, 0.96), COL_BORDER, 1, 5, 8, 4))
	ui_root.add_child(order_panel)

	dialogue_panel = Panel.new()
	dialogue_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dialogue_panel.add_theme_stylebox_override("panel", _stylebox(Color(0.035, 0.045, 0.055, 0.95), Color(0.52, 0.42, 0.27, 0.95), 1, 4, 8, 4))
	ui_root.add_child(dialogue_panel)

	chapter_label = _make_label("CHAPTER I", 8, COL_ACCENT, FONT_BOLD)
	ui_root.add_child(chapter_label)
	insight_label = _make_label("INSIGHT 0", 8, COL_DIM, FONT_SERIF)
	insight_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	ui_root.add_child(insight_label)
	chapter_title_label = _make_label("The Unmailed Letter", 15, COL_TEXT, FONT_SERIF)
	ui_root.add_child(chapter_title_label)

	hint_btn = Button.new()
	hint_btn.text = "HINT"
	hint_btn.focus_mode = Control.FOCUS_NONE
	hint_btn.pressed.connect(_on_hint_pressed)
	ui_root.add_child(hint_btn)

	menu_btn = Button.new()
	menu_btn.text = "MENU"
	menu_btn.focus_mode = Control.FOCUS_NONE
	menu_btn.pressed.connect(_on_menu_pressed)
	ui_root.add_child(menu_btn)

	speaker_label = _make_label("", 8, COL_ACCENT, FONT_BOLD)
	ui_root.add_child(speaker_label)
	dialogue_label = _make_label("", 9, COL_TEXT, FONT_SERIF)
	dialogue_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dialogue_label.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	ui_root.add_child(dialogue_label)
	dialogue_hint_label = _make_label("TAP TO CONTINUE ▸", 6, COL_FAINT, FONT_SERIF)
	dialogue_hint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	ui_root.add_child(dialogue_hint_label)

	dialogue_tap_btn = Button.new()
	dialogue_tap_btn.text = ""
	dialogue_tap_btn.flat = true
	dialogue_tap_btn.focus_mode = Control.FOCUS_NONE
	dialogue_tap_btn.mouse_filter = Control.MOUSE_FILTER_STOP
	for st_name in ["normal", "hover", "pressed", "focus", "disabled"]:
		dialogue_tap_btn.add_theme_stylebox_override(st_name, _stylebox(Color(0, 0, 0, 0), Color(0, 0, 0, 0), 0, 0, 0, 0))
	dialogue_tap_btn.pressed.connect(_on_dialogue_pressed)
	ui_root.add_child(dialogue_tap_btn)

	order_step_label = _make_label("ORDER 1 OF 4 · LEDGER ASKS", 7, COL_ACCENT, FONT_BOLD)
	ui_root.add_child(order_step_label)
	order_title_label = _make_label("", 10, COL_TEXT, FONT_BOLD)
	order_title_label.clip_text = true
	ui_root.add_child(order_title_label)
	order_prompt_label = _make_label("", 7, COL_DIM, FONT_SERIF)
	order_prompt_label.clip_text = true
	ui_root.add_child(order_prompt_label)
	order_req_label = _make_label("", 8, COL_TEAL, FONT_BOLD)
	order_req_label.clip_text = true
	ui_root.add_child(order_req_label)

	deliver_btn = Button.new()
	deliver_btn.text = "DELIVER"
	deliver_btn.focus_mode = Control.FOCUS_NONE
	deliver_btn.pressed.connect(_on_deliver_pressed)
	ui_root.add_child(deliver_btn)

	for chain in Data.CHAIN_ORDER:
		var sb := Button.new()
		sb.focus_mode = Control.FOCUS_NONE
		sb.text = "SOURCE"
		sb.pressed.connect(_on_source_pressed.bind(chain))
		ui_root.add_child(sb)
		source_buttons[chain] = sb

	info_label = _make_label("Tap a source to add a piece.", 8, COL_DIM, FONT_SERIF)
	info_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	info_label.clip_text = true
	ui_root.add_child(info_label)
	footer_label = _make_label("Nothing is timed · No ads · No in-app purchases", 7, COL_FAINT, FONT_SERIF)
	footer_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ui_root.add_child(footer_label)


func _make_label(text: String, fs: int, color: Color, font: Font) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_override("font", font)
	l.add_theme_font_size_override("font_size", fs)
	l.add_theme_color_override("font_color", color)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


func _fs(base: int) -> int:
	return base + (2 if meta != null and meta.get_setting("large_text") else 0)


func _build_audio() -> void:
	ambient_player = _make_audio("harbor_drone.wav", true)
	sfx_player = _make_audio("paper.wav", false)
	for n in ["paper", "merge", "stamp", "turn", "click", "chime", "seal"]:
		var path := "res://assets/audio/%s.wav" % n
		if ResourceLoader.exists(path):
			sfx_cache[n] = load(path)


func _make_audio(file_name: String, loop: bool) -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new()
	add_child(p)
	var path := "res://assets/audio/" + file_name
	if ResourceLoader.exists(path):
		var st = load(path)
		if loop and st is AudioStreamWAV:
			st.loop_mode = AudioStreamWAV.LOOP_FORWARD
			st.loop_begin = 0
			st.loop_end = int(st.get_length() * st.mix_rate)
		p.stream = st
	return p


func _sfx(name: String) -> void:
	last_sfx = name
	if meta == null or not meta.get_setting("sound_on"):
		return
	if sfx_cache.has(name) and sfx_player != null:
		sfx_player.stream = sfx_cache[name]
		sfx_player.play()


func _apply_settings() -> void:
	var rm := meta.get_setting("reduce_motion")
	var hc := meta.get_setting("high_contrast")
	if backdrop != null:
		backdrop.reduce_motion = rm
		backdrop.high_contrast = hc
	if scene_view != null:
		scene_view.reduce_motion = rm
		scene_view.high_contrast = hc
	if board_view != null:
		board_view.reduce_motion = rm
		board_view.high_contrast = hc
	if ambient_player != null:
		ambient_player.volume_db = -18.0 if meta.get_setting("sound_on") else -80.0
		if ambient_player.stream != null and not ambient_player.playing and meta.get_setting("sound_on"):
			ambient_player.play()
	_layout_ui()
	if overlay_kind != "":
		_open_overlay(overlay_kind)
	if screen == "game":
		_refresh_game_ui()


func _on_view_resized() -> void:
	_layout_ui()
	if overlay_kind != "":
		_open_overlay(overlay_kind)


func _stylebox(bg: Color, border: Color, bw: int = 1, radius: int = 4, pad_h: int = 10, pad_v: int = 6) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(bw)
	sb.set_corner_radius_all(radius)
	sb.content_margin_left = pad_h
	sb.content_margin_right = pad_h
	sb.content_margin_top = pad_v
	sb.content_margin_bottom = pad_v
	return sb


func _style_button(btn: Button, primary: bool = false, font_size: int = 10, accent: Color = COL_ACCENT) -> void:
	var normal_bg := Color(0.095, 0.12, 0.135, 0.96)
	var hover_bg := Color(0.14, 0.18, 0.20, 0.98)
	var pressed_bg := Color(0.06, 0.08, 0.095, 1.0)
	var font_col := COL_TEXT
	if primary:
		normal_bg = Color(accent.r * 0.28, accent.g * 0.22, accent.b * 0.14, 0.97)
		hover_bg = Color(accent.r * 0.40, accent.g * 0.32, accent.b * 0.20, 0.99)
		pressed_bg = Color(accent.r * 0.20, accent.g * 0.16, accent.b * 0.10, 0.98)
		font_col = Color(1.0, 0.94, 0.82)
	btn.add_theme_stylebox_override("normal", _stylebox(normal_bg, accent.darkened(0.25), 1, 4, 8, 4))
	btn.add_theme_stylebox_override("hover", _stylebox(hover_bg, accent, 1, 4, 8, 4))
	btn.add_theme_stylebox_override("pressed", _stylebox(pressed_bg, accent, 1, 4, 8, 4))
	btn.add_theme_stylebox_override("focus", _stylebox(Color(0, 0, 0, 0), Color(0, 0, 0, 0), 0, 4, 8, 4))
	btn.add_theme_stylebox_override("disabled", _stylebox(Color(0.055, 0.068, 0.075, 0.72), Color(0.22, 0.24, 0.25, 0.55), 1, 4, 8, 4))
	btn.add_theme_color_override("font_color", font_col)
	btn.add_theme_color_override("font_hover_color", Color(1.0, 0.96, 0.86))
	btn.add_theme_color_override("font_pressed_color", Color(0.94, 0.88, 0.75))
	btn.add_theme_color_override("font_disabled_color", Color(0.40, 0.40, 0.38, 0.85))
	btn.add_theme_font_override("font", FONT_BOLD if primary else FONT_SERIF)
	btn.add_theme_font_size_override("font_size", font_size)


func _layout_ui() -> void:
	var vp := get_viewport_rect().size
	var vw := vp.x
	var vh := vp.y
	if backdrop != null:
		backdrop.position = Vector2.ZERO
		backdrop.size = vp
	var cw := minf(vw, 452.0)
	var x0 := (vw - cw) * 0.5
	if ui_root != null:
		ui_root.position = Vector2.ZERO
		ui_root.size = vp
	var scene_rect := Rect2(x0 + 8.0, 48.0, cw - 16.0, 132.0)
	if scene_view != null:
		scene_view.position = scene_rect.position
		scene_view.size = scene_rect.size
	if board_view != null:
		var by := 240.0
		var bh := minf(296.0, vh - by - 102.0)
		bh = maxf(bh, 220.0)
		board_view.position = Vector2(x0 + 8.0, by)
		board_view.size = Vector2(cw - 16.0, bh)
	var legend_h := 14.0
	var board_bottom := (board_view.position.y + board_view.size.y) if board_view != null else 536.0
	var info_y := board_bottom + 2.0
	var sources_y := info_y + legend_h + 2.0
	var sources_h := 56.0
	# Header.
	chapter_label.position = Vector2(x0 + 10.0, 7.0)
	chapter_label.size = Vector2(cw - 130.0, 13.0)
	insight_label.position = Vector2(x0 + cw - 118.0, 7.0)
	insight_label.size = Vector2(108.0, 13.0)
	chapter_title_label.position = Vector2(x0 + 10.0, 20.0)
	chapter_title_label.size = Vector2(cw - 124.0, 24.0)
	hint_btn.position = Vector2(x0 + cw - 108.0, 19.0)
	hint_btn.size = Vector2(46.0, 24.0)
	menu_btn.position = Vector2(x0 + cw - 58.0, 19.0)
	menu_btn.size = Vector2(50.0, 24.0)
	# Dialogue inside the scene panel.
	var dp := Rect2(scene_rect.position.x + 6.0, scene_rect.position.y + scene_rect.size.y - 62.0, scene_rect.size.x - 12.0, 58.0)
	dialogue_panel.position = dp.position
	dialogue_panel.size = dp.size
	speaker_label.position = dp.position + Vector2(8.0, 3.0)
	speaker_label.size = Vector2(dp.size.x - 16.0, 12.0)
	dialogue_label.position = dp.position + Vector2(8.0, 15.0)
	dialogue_label.size = Vector2(dp.size.x - 16.0, 34.0)
	dialogue_hint_label.position = dp.position + Vector2(dp.size.x - 118.0, dp.size.y - 12.0)
	dialogue_hint_label.size = Vector2(110.0, 10.0)
	dialogue_tap_btn.position = scene_rect.position
	dialogue_tap_btn.size = scene_rect.size
	# Order card.
	var order_rect := Rect2(x0 + 8.0, 184.0, cw - 16.0, 52.0)
	order_panel.position = order_rect.position
	order_panel.size = order_rect.size
	order_step_label.position = order_rect.position + Vector2(9.0, 4.0)
	order_step_label.size = Vector2(order_rect.size.x - 84.0, 10.0)
	order_title_label.position = order_rect.position + Vector2(9.0, 13.0)
	order_title_label.size = Vector2(order_rect.size.x - 86.0, 15.0)
	order_prompt_label.position = order_rect.position + Vector2(9.0, 27.0)
	order_prompt_label.size = Vector2(order_rect.size.x - 86.0, 11.0)
	order_req_label.position = order_rect.position + Vector2(9.0, 38.0)
	order_req_label.size = Vector2(order_rect.size.x - 86.0, 12.0)
	deliver_btn.position = order_rect.position + Vector2(order_rect.size.x - 74.0, 9.0)
	deliver_btn.size = Vector2(66.0, 34.0)
	# Sources.
	var gap := 5.0
	var sw := (cw - 16.0 - gap * 2.0) / 3.0
	var sx := x0 + 8.0
	for chain in Data.CHAIN_ORDER:
		var btn: Button = source_buttons[chain]
		btn.position = Vector2(sx, sources_y)
		btn.size = Vector2(sw, sources_h)
		sx += sw + gap
	info_label.position = Vector2(x0 + 8.0, info_y)
	info_label.size = Vector2(cw - 16.0, legend_h)
	footer_label.position = Vector2(x0 + 8.0, vh - 18.0)
	footer_label.size = Vector2(cw - 16.0, 12.0)
	_style_chrome()
	if overlay_root != null:
		overlay_root.position = Vector2.ZERO
		overlay_root.size = vp


func _style_chrome() -> void:
	_style_button(hint_btn, false, _fs(8), COL_DIM)
	_style_button(menu_btn, false, _fs(8), COL_DIM)
	_style_button(deliver_btn, true, _fs(9), COL_ACCENT)
	for chain in Data.CHAIN_ORDER:
		var ch: Dictionary = Data.CHAINS[chain]
		var btn: Button = source_buttons[chain]
		_style_button(btn, false, _fs(7), ch["color"])
		btn.add_theme_stylebox_override("normal", _stylebox(Color(0.085, 0.10, 0.115, 0.96), ch["color"].darkened(0.30), 1, 4, 4, 3))
		btn.add_theme_stylebox_override("hover", _stylebox(Color(0.13, 0.16, 0.18, 0.98), ch["color"], 1, 4, 4, 3))
	chapter_label.add_theme_font_size_override("font_size", _fs(8))
	insight_label.add_theme_font_size_override("font_size", _fs(8))
	chapter_title_label.add_theme_font_size_override("font_size", _fs(15))
	speaker_label.add_theme_font_size_override("font_size", _fs(8))
	dialogue_label.add_theme_font_size_override("font_size", _fs(9))
	dialogue_hint_label.add_theme_font_size_override("font_size", _fs(6))
	order_step_label.add_theme_font_size_override("font_size", _fs(7))
	order_title_label.add_theme_font_size_override("font_size", _fs(10))
	order_prompt_label.add_theme_font_size_override("font_size", _fs(7))
	order_req_label.add_theme_font_size_override("font_size", _fs(8))
	info_label.add_theme_font_size_override("font_size", _fs(8))
	footer_label.add_theme_font_size_override("font_size", _fs(7))


func _set_gameplay_visible(v: bool) -> void:
	for node in [chapter_label, insight_label, chapter_title_label, hint_btn, menu_btn, order_panel,
			order_step_label, order_title_label, order_prompt_label, order_req_label, deliver_btn,
			info_label, footer_label]:
		node.visible = v
	for chain in Data.CHAIN_ORDER:
		source_buttons[chain].visible = v
	scene_view.visible = v
	board_view.visible = v
	if not v:
		dialogue_panel.visible = false
		dialogue_tap_btn.visible = false


# ------------------------------------------------------------------ title / overlays

func show_title() -> void:
	screen = "title"
	_clear_overlay()
	_set_gameplay_visible(false)
	_open_overlay("title")


func _clear_overlay() -> void:
	if overlay_root != null:
		overlay_root.queue_free()
		overlay_root = null
	overlay_card = null
	overlay_vbox = null


var overlay_card: PanelContainer = null
var overlay_vbox: VBoxContainer = null


func _start_overlay(kind: String, card_width: float = 326.0, dim_alpha: float = 0.80) -> VBoxContainer:
	overlay_kind = kind
	_clear_overlay()
	var vp := get_viewport_rect().size
	overlay_root = Control.new()
	overlay_root.name = "Overlay_" + kind
	overlay_root.position = Vector2.ZERO
	overlay_root.size = vp
	overlay_root.mouse_filter = Control.MOUSE_FILTER_STOP
	overlay_layer.add_child(overlay_root)
	var dim := ColorRect.new()
	dim.color = Color(0.018, 0.028, 0.038, dim_alpha)
	dim.position = Vector2.ZERO
	dim.size = vp
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	overlay_root.add_child(dim)
	var center := CenterContainer.new()
	center.position = Vector2.ZERO
	center.size = vp
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay_root.add_child(center)
	var card := PanelContainer.new()
	var sb := _stylebox(COL_CARD, COL_BORDER, 1, 7, 16, 15)
	sb.shadow_color = Color(0, 0, 0, 0.55)
	sb.shadow_size = 14
	sb.shadow_offset = Vector2(0, 4)
	card.add_theme_stylebox_override("panel", sb)
	card.custom_minimum_size = Vector2(minf(card_width, vp.x - 24.0), 0.0)
	card.mouse_filter = Control.MOUSE_FILTER_STOP
	center.add_child(card)
	overlay_card = card
	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 7)
	vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.add_child(vbox)
	overlay_vbox = vbox
	return vbox


func _ov_label(vbox: VBoxContainer, text: String, fs: int, color: Color, font: Font, align: int = HORIZONTAL_ALIGNMENT_CENTER, spacing: int = 0) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_override("font", font)
	l.add_theme_font_size_override("font_size", fs)
	l.add_theme_color_override("font_color", color)
	l.horizontal_alignment = align
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if spacing > 0:
		l.add_theme_constant_override("line_spacing", spacing)
	vbox.add_child(l)
	return l


func _ov_button(vbox: VBoxContainer, text: String, action: Callable, primary: bool = false, fs: int = 10, accent: Color = COL_ACCENT) -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(0, 38)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.pressed.connect(action)
	_style_button(b, primary, fs, accent)
	vbox.add_child(b)
	return b


func _ov_spacer(vbox: VBoxContainer, h: float) -> void:
	var c := Control.new()
	c.custom_minimum_size = Vector2(0, h)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(c)


func _ov_divider(vbox: VBoxContainer) -> void:
	_ov_label(vbox, "·  ✦  ·", 10, COL_FAINT, FONT_SERIF)


func _open_overlay(kind: String) -> void:
	match kind:
		"title":
			_open_title()
		"howto":
			_open_howto()
		"settings":
			_open_settings()
		"menu":
			_open_menu()
		"characters":
			_open_characters()
		"chapter_complete":
			_open_chapter_complete()
		"ending_choice":
			_open_ending_choice()
		"ending":
			_open_ending()
		_:
			_open_title()


func _title_cta_text() -> String:
	if state == null:
		return "BEGIN THE LEDGER"
	if state.ending != "":
		return "READ AGAIN"
	if meta.has_progress() and (state.chapter_index > 0 or state.order_index > 0 or state.total_merges > 0 or state.total_delivered > 0):
		var ch: Dictionary = state.current_chapter()
		var total := Data.orders_in_chapter(state.chapter_index)
		return "CONTINUE · CH %s · %d/%d" % [str(ch["numeral"]), state.order_index + 1, total]
	return "BEGIN THE LEDGER"


func _open_title() -> void:
	screen = "title"
	_set_gameplay_visible(false)
	var v := _start_overlay("title", 326.0, 0.24)
	_ov_label(v, "HIDDEN ONES  ·  A MERGE MYSTERY", _fs(8), COL_ACCENT, FONT_BOLD)
	_ov_label(v, "THE LAMPLIGHT\nLEDGER", _fs(25), COL_TEXT, FONT_BOLD, HORIZONTAL_ALIGNMENT_CENTER, 2)
	var crest_wrap := CenterContainer.new()
	crest_wrap.custom_minimum_size = Vector2(0, 112)
	crest_wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(crest_wrap)
	var crest := CrestView.new()
	crest.custom_minimum_size = Vector2(112, 112)
	crest.reduce_motion = meta.get_setting("reduce_motion")
	crest_wrap.add_child(crest)
	_ov_label(v, "A merge mystery in six chapters", _fs(11), COL_ACCENT, FONT_ITALIC)
	_ov_label(v, "Six chapters. Four lives. One ledger that remembers what the harbor tried to erase.", _fs(9), COL_DIM, FONT_SERIF)
	_ov_divider(v)
	_ov_button(v, _title_cta_text(), _on_title_primary, true, _fs(11))
	_ov_button(v, "HOW TO PLAY", func(): _open_sub("howto", "title"), false, _fs(9))
	_ov_button(v, "CHARACTERS", func(): _open_sub("characters", "title"), false, _fs(9))
	_ov_button(v, "SETTINGS", func(): _open_sub("settings", "title"), false, _fs(9))
	_ov_spacer(v, 2)
	_ov_label(v, "No ads · No in-app purchases · Plays offline", _fs(7), COL_FAINT, FONT_SERIF)


func _open_sub(kind: String, return_to: String) -> void:
	sub_return = return_to
	_open_overlay(kind)


func _on_sub_back() -> void:
	_open_overlay(sub_return)


func _open_howto() -> void:
	var v := _start_overlay("howto")
	_ov_label(v, "HOW TO KEEP A LEDGER", _fs(15), COL_TEXT, FONT_BOLD)
	_ov_label(v, "A quiet merge mystery. Nothing is timed; nothing can be lost.", _fs(9), COL_DIM, FONT_ITALIC)
	_ov_divider(v)
	var steps := [
		"1.  Tap MAIL BAG, KEY TIN or LAMP CRATE to place a piece on the desk.",
		"2.  Tap two identical pieces — or drag one onto the other — to merge them into the next tier.",
		"3.  Every third tap from the same source places a tier-2 piece instead of a tier-1.",
		"4.  Match the requirement in the order card above the board, then press DELIVER.",
		"5.  Each chapter holds four orders. Finish all six to reach the final choice.",
	]
	for s in steps:
		_ov_label(v, str(s), _fs(9), COL_TEXT, FONT_SERIF, HORIZONTAL_ALIGNMENT_LEFT)
	_ov_spacer(v, 2)
	_ov_label(v, "Stuck? HINT glows a legal merge for free. Progress saves after every action, and you can close the app at any time.", _fs(8), COL_DIM, FONT_SERIF, HORIZONTAL_ALIGNMENT_LEFT)
	_ov_spacer(v, 2)
	_ov_button(v, "GOT IT", _on_sub_back, true, _fs(10))


func _open_settings() -> void:
	var v := _start_overlay("settings")
	_ov_label(v, "SETTINGS", _fs(16), COL_TEXT, FONT_BOLD)
	_ov_label(v, "Accessibility and sound are stored on this device only.", _fs(8), COL_DIM, FONT_SERIF)
	_ov_divider(v)
	var items := [
		["reduce_motion", "REDUCE MOTION"],
		["high_contrast", "HIGH CONTRAST"],
		["large_text", "LARGE TEXT"],
		["sound_on", "SOUND"],
	]
	for it in items:
		var key := str(it[0])
		var state_txt := "ON" if meta.get_setting(key) else "OFF"
		_ov_button(v, "%s  ·  %s" % [str(it[1]), state_txt], _on_toggle_setting.bind(key), false, _fs(10))
	_ov_spacer(v, 2)
	_ov_button(v, "BACK", _on_sub_back, true, _fs(10))


func _on_toggle_setting(key: String) -> void:
	meta.set_setting(key, not meta.get_setting(key))
	_sfx("click")
	_apply_settings()


func _open_menu() -> void:
	var v := _start_overlay("menu")
	_ov_label(v, "LEDGER PAUSED", _fs(16), COL_TEXT, FONT_BOLD)
	if state != null:
		var ch: Dictionary = state.current_chapter()
		_ov_label(v, "Chapter %s · %s" % [str(ch["numeral"]), str(ch["title"])], _fs(9), COL_ACCENT, FONT_ITALIC)
	_ov_spacer(v, 2)
	_ov_button(v, "RESUME", _on_resume, true, _fs(11))
	_ov_button(v, "CHARACTERS", func(): _open_sub("characters", "menu"), false, _fs(9))
	_ov_button(v, "HOW TO PLAY", func(): _open_sub("howto", "menu"), false, _fs(9))
	_ov_button(v, "SETTINGS", func(): _open_sub("settings", "menu"), false, _fs(9))
	_ov_button(v, "RETURN TO TITLE", _on_return_to_title, false, _fs(9), COL_DIM)


func _on_resume() -> void:
	_clear_overlay()
	overlay_kind = ""
	if state.chapter_complete:
		_resume_after_chapter()
	else:
		_refresh_game_ui()


func _on_return_to_title() -> void:
	_sfx("click")
	if state != null:
		meta.save_progress(state)
	show_title()


func _open_characters() -> void:
	var v := _start_overlay("characters", 330.0)
	_ov_label(v, "DRAMATIS PERSONAE", _fs(15), COL_TEXT, FONT_BOLD)
	_ov_label(v, "The people who kept, bent or buried the ledger.", _fs(8), COL_DIM, FONT_ITALIC)
	_ov_divider(v)
	for cid in ["wren", "sable", "toby", "silas"]:
		var c: Dictionary = Data.CHARACTERS[cid]
		var met: bool = meta.seen_characters.has(cid) or str(cid) == "wren"
		if met:
			_ov_label(v, "%s  ·  %s" % [str(c["name"]), str(c["role"])], _fs(10), c["color"].lightened(0.25), FONT_BOLD, HORIZONTAL_ALIGNMENT_LEFT)
			_ov_label(v, str(c["note"]), _fs(8), COL_DIM, FONT_SERIF, HORIZONTAL_ALIGNMENT_LEFT)
		else:
			_ov_label(v, "? ? ?  ·  Not yet met", _fs(10), COL_FAINT, FONT_BOLD, HORIZONTAL_ALIGNMENT_LEFT)
			_ov_label(v, "Continue the ledger to meet them.", _fs(8), COL_FAINT, FONT_ITALIC, HORIZONTAL_ALIGNMENT_LEFT)
		_ov_spacer(v, 1)
	_ov_spacer(v, 2)
	_ov_button(v, "BACK", _on_sub_back, true, _fs(10))


func _open_chapter_complete() -> void:
	var v := _start_overlay("chapter_complete", 316.0)
	var ch: Dictionary = state.current_chapter()
	_ov_label(v, "CHAPTER %s COMPLETE" % str(ch["numeral"]), _fs(9), COL_ACCENT, FONT_BOLD)
	var wrap := CenterContainer.new()
	wrap.custom_minimum_size = Vector2(0, 78)
	wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(wrap)
	var crest := CrestView.new()
	crest.custom_minimum_size = Vector2(78, 78)
	crest.reduce_motion = meta.get_setting("reduce_motion")
	wrap.add_child(crest)
	_ov_label(v, str(ch["title"]), _fs(18), COL_TEXT, FONT_BOLD)
	_ov_label(v, "The ledger turns to the next page.", _fs(9), COL_ACCENT, FONT_ITALIC)
	_ov_divider(v)
	var next_ch: Dictionary = Data.chapter(state.chapter_index + 1)
	_ov_label(v, "NEXT · CHAPTER %s" % str(next_ch["numeral"]), _fs(8), COL_DIM, FONT_BOLD)
	_ov_label(v, str(next_ch["title"]), _fs(12), COL_TEXT, FONT_SERIF)
	_ov_spacer(v, 2)
	_ov_button(v, "TURN TO CHAPTER %s ›" % str(next_ch["numeral"]), _on_chapter_complete_continue, true, _fs(10))
	_ov_button(v, "RETURN TO TITLE", _on_return_to_title, false, _fs(9), COL_DIM)


func _on_chapter_complete_continue() -> void:
	_sfx("turn")
	if state.next_chapter():
		meta.save_progress(state)
		_clear_overlay()
		overlay_kind = ""
		screen = "game"
		_set_gameplay_visible(true)
		_start_chapter_dialogue()


func _open_ending_choice() -> void:
	var v := _start_overlay("ending_choice", 322.0, 0.86)
	_ov_label(v, "THE LAST PAGE", _fs(9), COL_ACCENT, FONT_BOLD)
	_ov_label(v, "THE LEDGER IS FINISHED", _fs(17), COL_TEXT, FONT_BOLD)
	_ov_divider(v)
	_ov_label(v, "Every name is restored. Every signature is accounted for. Dawn is breaking over Brackwater — and the cover of the ledger is still blank.", _fs(9), COL_TEXT, FONT_SERIF)
	_ov_label(v, "What will Wren do with the truth?", _fs(10), COL_ACCENT, FONT_ITALIC)
	_ov_spacer(v, 2)
	_ov_button(v, "PUBLISH THE LEDGER", _on_ending_chosen.bind("publish"), true, _fs(10), COL_ACCENT)
	_ov_button(v, "SEAL THE LEDGER", _on_ending_chosen.bind("seal"), false, _fs(10), COL_TEAL)
	_ov_spacer(v, 2)
	_ov_label(v, "This choice is recorded in your save.", _fs(7), COL_FAINT, FONT_SERIF)


func _on_ending_chosen(value: String) -> void:
	if not state.set_ending(value):
		return
	last_result = "ending_" + value
	meta.mark_ending(value)
	meta.save_progress(state)
	_sfx("seal" if value == "seal" else "chime")
	_open_overlay("ending")


func _open_ending() -> void:
	var v := _start_overlay("ending", 330.0, 0.88)
	var end_data: Dictionary = Data.ENDINGS[state.ending]
	_ov_label(v, "ENDING", _fs(9), COL_ACCENT, FONT_BOLD)
	_ov_label(v, str(end_data["title"]), _fs(18), COL_TEXT, FONT_BOLD)
	_ov_label(v, str(end_data["subtitle"]), _fs(10), COL_ACCENT, FONT_ITALIC)
	_ov_divider(v)
	for p in end_data["paragraphs"]:
		_ov_label(v, str(p), _fs(9), COL_TEXT, FONT_SERIF, HORIZONTAL_ALIGNMENT_LEFT)
	_ov_spacer(v, 2)
	_ov_label(v, "Insight %d  ·  Merges %d  ·  Orders delivered %d" % [state.insight, state.total_merges, state.total_delivered], _fs(8), COL_DIM, FONT_SERIF)
	_ov_label(v, "Endings found  ·  %d of 2" % meta.endings_seen.size(), _fs(8), COL_TEAL, FONT_SERIF)
	_ov_spacer(v, 2)
	_ov_button(v, "RETURN TO TITLE", _on_return_to_title, true, _fs(10))
	_ov_button(v, "READ AGAIN", _on_read_again, false, _fs(9))


func _on_read_again() -> void:
	_sfx("turn")
	start_new_game()


# ------------------------------------------------------------------ game flow

func _on_title_primary() -> void:
	_sfx("click")
	if state.ending != "":
		start_new_game()
		return
	if meta.has_progress() and (state.chapter_index > 0 or state.order_index > 0 or state.chapter_complete or state.total_merges > 0 or state.total_delivered > 0 or state.insight > 0):
		resume_game()
	else:
		start_new_game()


func start_new_game() -> void:
	state.start_new_game()
	meta.save_progress(state)
	last_result = "new_game"
	_clear_overlay()
	overlay_kind = ""
	screen = "game"
	_set_gameplay_visible(true)
	_start_chapter_dialogue()


func resume_game() -> void:
	_clear_overlay()
	overlay_kind = ""
	screen = "game"
	_set_gameplay_visible(true)
	if state.chapter_complete:
		_resume_after_chapter()
	elif state.ending != "":
		_open_overlay("ending")
	else:
		# Drop back into the current order without replaying the opening scene.
		dialogue_active = false
		_configure_scene_for_speaker("")
		_refresh_game_ui()


func _resume_after_chapter() -> void:
	if state.is_last_chapter():
		if state.ending == "":
			_open_overlay("ending_choice")
		else:
			_open_overlay("ending")
	else:
		_open_overlay("chapter_complete")


func _start_chapter_dialogue() -> void:
	var ch: Dictionary = state.current_chapter()
	chapter_label.text = "CHAPTER %s · %s" % [str(ch["numeral"]), str(ch["title"]).to_upper()]
	chapter_title_label.text = str(ch["title"])
	scene_view.backdrop_kind = str(ch.get("backdrop", "office"))
	_configure_scene_for_speaker("")
	var lines: Array = ch["start_lines"].duplicate()
	_start_dialogue(lines, "start")
	_refresh_game_ui()
	meta.save_progress(state)


func _start_dialogue(lines: Array, callback: String) -> void:
	dialogue_lines = lines.duplicate()
	dialogue_index = 0
	dialogue_callback = callback
	dialogue_active = not dialogue_lines.is_empty()
	if dialogue_active:
		_show_dialogue_line()
	else:
		_set_dialogue_visible(false)


func _show_dialogue_line() -> void:
	if not dialogue_active or dialogue_index < 0 or dialogue_index >= dialogue_lines.size():
		return
	_render_dialogue_line()


func _render_dialogue_line() -> void:
	if not dialogue_active or dialogue_index < 0 or dialogue_index >= dialogue_lines.size():
		return
	var line: Dictionary = dialogue_lines[dialogue_index]
	var sp := str(line.get("speaker", "wren"))
	_configure_scene_for_speaker(sp)
	var c: Dictionary = Data.CHARACTERS.get(sp, Data.CHARACTERS["wren"])
	speaker_label.text = str(c["name"]).to_upper()
	speaker_label.add_theme_color_override("font_color", c["color"].lightened(0.30))
	dialogue_label.text = str(line.get("text", ""))
	_set_dialogue_visible(true)
	dialogue_hint_label.text = "TAP TO CONTINUE ▸" if dialogue_index + 1 < dialogue_lines.size() else "TAP TO CLOSE ▸"
	scene_view.queue_redraw()


func _set_dialogue_visible(v: bool) -> void:
	dialogue_panel.visible = v
	dialogue_tap_btn.visible = v
	speaker_label.visible = v
	dialogue_label.visible = v
	dialogue_hint_label.visible = v


func _configure_scene_for_speaker(speaker: String) -> void:
	var ch: Dictionary = state.current_chapter()
	var cast_left := str(ch.get("left", "wren"))
	var cast_right := str(ch.get("right", "sable"))
	if speaker == "":
		scene_view.left_id = cast_left
		scene_view.right_id = cast_right
		scene_view.left_mood = str(ch.get("left_mood", "neutral"))
		scene_view.right_mood = str(ch.get("right_mood", "guarded"))
		scene_view.active_speaker = ""
		return
	scene_view.left_id = "wren"
	var left_mood := "neutral"
	if cast_left == "wren":
		left_mood = str(ch.get("left_mood", "neutral"))
	elif cast_right == "wren":
		left_mood = str(ch.get("right_mood", "neutral"))
	scene_view.left_mood = left_mood
	if speaker == "wren":
		var other := cast_right if cast_right != "wren" else str(ch.get("left", "sable"))
		if other == "wren":
			other = "sable"
		scene_view.right_id = other
		var om := "neutral"
		if cast_left == other:
			om = str(ch.get("left_mood", "neutral"))
		elif cast_right == other:
			om = str(ch.get("right_mood", "neutral"))
		scene_view.right_mood = om
		scene_view.active_speaker = "wren"
	else:
		scene_view.right_id = speaker
		var rm := "neutral"
		if cast_left == speaker:
			rm = str(ch.get("left_mood", "neutral"))
		elif cast_right == speaker:
			rm = str(ch.get("right_mood", "neutral"))
		scene_view.right_mood = rm
		scene_view.active_speaker = speaker


func _on_dialogue_pressed() -> void:
	if not dialogue_active:
		return
	dialogue_index += 1
	if dialogue_index >= dialogue_lines.size():
		dialogue_active = false
		_set_dialogue_visible(false)
		last_result = "dialogue_end_" + dialogue_callback
		_finish_dialogue_callback(dialogue_callback)
	else:
		_sfx("click")
		_show_dialogue_line()


func _finish_dialogue_callback(callback: String) -> void:
	match callback:
		"start", "order":
			dialogue_active = false
			_configure_scene_for_speaker("")
			_refresh_game_ui()
		"chapter_end":
			if state.is_last_chapter():
				_open_overlay("ending_choice")
			else:
				_sfx("chime")
				_open_overlay("chapter_complete")
		_:
			_refresh_game_ui()


func _skip_dialogue_now() -> void:
	# Test/capture helper: advance through all queued lines immediately.
	var guard := 0
	while dialogue_active and guard < 32:
		_on_dialogue_pressed()
		guard += 1


func _on_source_pressed(chain: String) -> void:
	if screen != "game" or dialogue_active or overlay_kind != "":
		return
	board_view.set_hint([])
	var res := state.tap_source(chain)
	last_result = res
	if res == "spawned":
		_sfx("paper")
		var next_taps := int(state.source_taps.get(chain, 0))
		if next_taps % Data.BONUS_EVERY == 0:
			_set_info("Steady hands! A tier-2 %s joins the desk." % Data.item_name(chain, 2))
		else:
			_set_info("Added %s." % Data.item_name(chain, 1))
	elif res == "board_full":
		_sfx("click")
		_set_info("The desk is full — merge two matching pieces to make room.")
	_refresh_game_ui()


func _on_tile_pressed(index: int) -> void:
	if screen != "game" or dialogue_active or overlay_kind != "":
		return
	board_view.set_hint([])
	var was_selected := state.selected
	var res := state.tap_cell(index)
	last_result = res
	if res == "merged":
		_sfx("merge")
		board_view.play_pulse(index)
		var item: Variant = state.board[index]
		if item != null:
			_set_info("Merged into %s. Insight +%d." % [Data.item_name(str(item["chain"]), int(item["tier"])), int(item["tier"]) * 2])
	elif res == "selected":
		_sfx("click")
		var it: Variant = state.board[index]
		if it != null:
			_set_info("Selected %s. Tap a matching piece to merge." % Data.item_name(str(it["chain"]), int(it["tier"])))
	elif res == "reselected":
		_sfx("click")
		var it2: Variant = state.board[index]
		if it2 != null:
			_set_info("Selected %s. Tap a matching piece to merge." % Data.item_name(str(it2["chain"]), int(it2["tier"])))
	elif res == "max":
		_set_info("That piece is already at its highest tier.")
	elif res == "deselected":
		_set_info("")
	elif res == "empty":
		_set_info("")
	elif res == "chapter_complete":
		_set_info("The chapter is complete. Continue to the next page.")
	_refresh_game_ui()


func _on_board_drag(from_index: int, to_index: int) -> void:
	if screen != "game" or dialogue_active or overlay_kind != "":
		return
	board_view.set_hint([])
	if state.drag_merge(from_index, to_index):
		_sfx("merge")
		board_view.play_pulse(to_index)
		var item: Variant = state.board[to_index]
		if item != null:
			_set_info("Merged into %s. Insight +%d." % [Data.item_name(str(item["chain"]), int(item["tier"])), int(item["tier"]) * 2])
	else:
		_set_info("Those pieces do not match.")
	_refresh_game_ui()


func _on_hint_pressed() -> void:
	if screen != "game" or dialogue_active or overlay_kind != "":
		return
	var pair := state.find_hint()
	if pair.is_empty():
		_set_info("No pair to merge yet. Tap a source for a piece, or match what the order asks.")
	else:
		board_view.set_hint(pair)
		_set_info("Hint: tap the two glowing pieces to merge.")
	_sfx("click")


func _on_deliver_pressed() -> void:
	if screen != "game" or dialogue_active or overlay_kind != "":
		return
	if not state.is_order_ready():
		_set_info("The order is not complete yet.")
		_sfx("click")
		_refresh_game_ui()
		return
	var completed_order_index := state.order_index
	var chapter_before := state.chapter_index
	var completed := state.deliver_order()
	if not completed:
		return
	last_result = "delivered"
	_sfx("stamp")
	board_view.set_hint([])
	var order: Dictionary = Data.order(chapter_before, completed_order_index)
	var lines: Array = order.get("after", []).duplicate()
	var callback := "order"
	if state.chapter_complete:
		lines.append_array(Data.chapter(chapter_before).get("end_lines", []))
		callback = "chapter_end"
	_set_info("Delivered: %s. Insight +%d." % [str(order["title"]), int(order.get("reward", 0))])
	meta.save_progress(state)
	_refresh_game_ui()
	if lines.is_empty():
		_finish_dialogue_callback(callback)
	else:
		_start_dialogue(lines, callback)
		_refresh_game_ui()


func _on_menu_pressed() -> void:
	if screen != "game":
		return
	_sfx("click")
	if state != null:
		meta.save_progress(state)
	_open_overlay("menu")
	_refresh_game_ui()


func _set_info(text: String) -> void:
	info_text = text
	if info_label != null:
		info_label.text = text if text != "" else "Tap a source to add a piece."
		info_label.add_theme_color_override("font_color", COL_ACCENT if text != "" else COL_DIM)


func _refresh_game_ui() -> void:
	if state == null or info_label == null:
		return
	var ch: Dictionary = state.current_chapter()
	chapter_label.text = "CHAPTER %s · %s" % [str(ch["numeral"]), str(ch["title"]).to_upper()]
	chapter_title_label.text = str(ch["title"])
	insight_label.text = "INSIGHT %d" % state.insight
	scene_view.backdrop_kind = str(ch.get("backdrop", "office"))
	var interactive := screen == "game" and not dialogue_active and overlay_kind == ""
	board_view.drag_enabled = interactive
	board_view.mouse_filter = Control.MOUSE_FILTER_STOP if interactive else Control.MOUSE_FILTER_IGNORE
	# Order card.
	var order := state.current_order()
	var count := Data.orders_in_chapter(state.chapter_index)
	order_step_label.text = "ORDER %d OF %d · LEDGER ASKS" % [min(state.order_index + 1, count), count]
	if state.chapter_complete:
		order_step_label.text = "CHAPTER %s COMPLETE" % str(ch["numeral"])
	order_title_label.text = str(order.get("title", ""))
	order_prompt_label.text = str(order.get("prompt", ""))
	var parts: Array = []
	for row in state.order_progress():
		var nm := Data.item_name(str(row["chain"]), int(row["tier"]))
		var txt := "%s %d/%d" % [nm, int(row["have"]), int(row["need"])]
		if int(row["have"]) >= int(row["need"]):
			txt = "✓ " + txt
		parts.append(txt)
	order_req_label.text = "   ".join(parts)
	order_req_label.add_theme_color_override("font_color", COL_TEAL if state.is_order_ready() else COL_DIM)
	deliver_btn.disabled = not (interactive and state.is_order_ready())
	deliver_btn.text = "DELIVER" if not state.is_order_ready() else "DELIVER ↵"
	# Dialogue visibility.
	_set_dialogue_visible(dialogue_active)
	if dialogue_active:
		_render_dialogue_line()
	# Sources.
	for chain in Data.CHAIN_ORDER:
		var btn: Button = source_buttons[chain]
		var c: Dictionary = Data.CHAINS[chain]
		var remaining := Data.BONUS_EVERY - (int(state.source_taps.get(chain, 0)) % Data.BONUS_EVERY)
		var next_tier := 1 if remaining > 1 else 2
		btn.text = "%s\n%s\nTier %d in %d" % [str(c["source"]), str(c["items"][0]), next_tier, remaining]
		btn.disabled = not interactive
	hint_btn.disabled = not interactive
	menu_btn.disabled = screen != "game"
	# Info default.
	if info_text != "":
		info_label.text = info_text
	else:
		info_label.text = "Tap a source, then tap two matching pieces to merge."
	info_label.add_theme_color_override("font_color", COL_DIM)
	if info_text != "":
		info_label.add_theme_color_override("font_color", COL_ACCENT)
	board_view.queue_redraw()


func debug_refresh() -> void:
	_refresh_game_ui()


func debug_start_chapter(index: int, skip_dialogue: bool = true) -> void:
	state.start_chapter(index)
	_clear_overlay()
	overlay_kind = ""
	screen = "game"
	_set_gameplay_visible(true)
	_start_chapter_dialogue()
	if skip_dialogue:
		_skip_dialogue_now()


func debug_open_overlay(kind: String) -> void:
	_open_overlay(kind)


func debug_set_info(text: String) -> void:
	_set_info(text)