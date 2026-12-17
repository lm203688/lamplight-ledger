extends Control
## Merge board renderer and pointer input. All tile art is procedural.

const Data = preload("res://scripts/data.gd")
const LedgerState = preload("res://scripts/ledger_state.gd")
const FONT_BOLD = preload("res://assets/fonts/DejaVuSerif-Bold.ttf")

var state: LedgerState
var high_contrast := false
var reduce_motion := false
var anim_time := 0.0
var hint_cells: Array = []
var pulse_cells: Dictionary = {}
var press_index := -1
var press_pos := Vector2.ZERO
var drag_enabled := true


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	focus_mode = Control.FOCUS_NONE


func _process(delta: float) -> void:
	if not reduce_motion:
		anim_time += delta
		var stale: Array = []
		for k in pulse_cells.keys():
			pulse_cells[k] = float(pulse_cells[k]) + delta
			if float(pulse_cells[k]) > 0.42:
				stale.append(k)
		for k in stale:
			pulse_cells.erase(k)
		if not hint_cells.is_empty() or not pulse_cells.is_empty() or state != null and state.selected >= 0:
			queue_redraw()


func play_pulse(index: int) -> void:
	pulse_cells[index] = 0.0
	queue_redraw()


func set_hint(cells: Array) -> void:
	hint_cells = cells.duplicate()
	queue_redraw()


func _cell_geometry() -> Dictionary:
	var pad := 7.0
	var gap := 3.5
	var cw := (size.x - pad * 2.0 - gap * (Data.COLUMNS - 1)) / float(Data.COLUMNS)
	var ch := (size.y - pad * 2.0 - gap * (Data.ROWS - 1)) / float(Data.ROWS)
	return {"pad": pad, "gap": gap, "cw": cw, "ch": ch}


func _cell_rect(index: int) -> Rect2:
	var g := _cell_geometry()
	var col := index % Data.COLUMNS
	var row := int(floor(float(index) / float(Data.COLUMNS)))
	return Rect2(g["pad"] + col * (g["cw"] + g["gap"]), g["pad"] + row * (g["ch"] + g["gap"]), g["cw"], g["ch"])


func _cell_at(pos: Vector2) -> int:
	for i in range(Data.CELL_COUNT):
		if _cell_rect(i).grow(1.0).has_point(pos):
			return i
	return -1


func _gui_input(event: InputEvent) -> void:
	if state == null:
		return
	if event is InputEventScreenTouch:
		var e := event as InputEventScreenTouch
		if e.pressed:
			press_index = _cell_at(e.position)
			press_pos = e.position
		else:
			if press_index < 0:
				return
			var release_idx := _cell_at(e.position)
			var moved := e.position.distance_to(press_pos) > 12.0
			var p := press_index
			press_index = -1
			if moved and release_idx >= 0 and release_idx != p and drag_enabled:
				drag_merge_requested.emit(p, release_idx)
			elif release_idx == p or not moved:
				tile_pressed.emit(p)
			accept_event()


signal tile_pressed(index: int)
signal drag_merge_requested(from_index: int, to_index: int)


func _draw() -> void:
	if state == null or size.x < 4.0 or size.y < 4.0:
		return
	# Board surface.
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.070, 0.052, 0.038, 0.97)
	sb.border_color = Color(0.42, 0.32, 0.20, 0.95)
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(5)
	sb.shadow_color = Color(0, 0, 0, 0.35)
	sb.shadow_size = 5
	sb.shadow_offset = Vector2(0, 2)
	draw_style_box(sb, Rect2(Vector2.ZERO, size))
	# Empty slots.
	for i in range(Data.CELL_COUNT):
		var r := _cell_rect(i).grow(-1.0)
		var base := Color(0.095, 0.072, 0.052, 0.95) if i % 2 == 0 else Color(0.085, 0.064, 0.047, 0.95)
		var slot := StyleBoxFlat.new()
		slot.bg_color = base
		slot.border_color = Color(0.22, 0.17, 0.11, 0.7)
		slot.set_border_width_all(1)
		slot.set_corner_radius_all(3)
		draw_style_box(slot, r)
	# Hint halo.
	if not hint_cells.is_empty():
		var pulse := 0.5 + 0.5 * sin(anim_time * 5.0)
		for idx in hint_cells:
			if idx >= 0 and idx < Data.CELL_COUNT:
				_draw_ring(_cell_rect(idx), Color(0.98, 0.78, 0.40, 0.55 + 0.35 * pulse), 2.0)
	# Tiles.
	for i in range(Data.CELL_COUNT):
		var it: Variant = state.board[i]
		if it == null:
			continue
		_draw_tile(i, it)
	# Drop target / pressed cell feedback.
	if press_index >= 0 and press_index < Data.CELL_COUNT:
		_draw_ring(_cell_rect(press_index), Color(1.0, 0.86, 0.55, 0.25), 1.5)
	if high_contrast:
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.95, 0.82, 0.55, 0.55), false, 1.5)


func _draw_ring(rect: Rect2, col: Color, width: float) -> void:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0, 0, 0, 0)
	sb.border_color = col
	sb.set_border_width_all(int(max(1.0, round(width))))
	sb.set_corner_radius_all(5)
	draw_style_box(sb, rect)


func _draw_tile(index: int, item: Dictionary) -> void:
	var chain := str(item["chain"])
	var tier := int(item["tier"])
	var g: Dictionary = Data.CHAINS[chain]
	var rect := _cell_rect(index).grow(-1.0)
	var selected := state.selected == index
	var pulse_t := float(pulse_cells.get(index, -1.0))
	var lift := 0.0
	if selected:
		lift = 2.0
	if pulse_t >= 0.0:
		var k := pulse_t / 0.42
		lift = sin(k * PI) * 3.0
	rect.position.y -= lift
	# Tile backdrop tinted by chain.
	var tint: Color = g["color"]
	var top_col := Color(0.15, 0.11, 0.075).lerp(tint, 0.25)
	var bot_col := Color(0.08, 0.06, 0.045).lerp(g["dark"], 0.55)
	var sb := StyleBoxFlat.new()
	sb.bg_color = top_col.lerp(bot_col, 0.55)
	sb.border_color = tint.darkened(0.35) if not selected else Color(1.0, 0.86, 0.52)
	sb.set_border_width_all(2 if selected else 1)
	sb.set_corner_radius_all(4)
	sb.shadow_color = Color(0, 0, 0, 0.38)
	sb.shadow_size = 4 if selected else 2
	sb.shadow_offset = Vector2(0, 2)
	draw_style_box(sb, rect)
	if selected:
		_draw_ring(rect.grow(1.5), Color(1.0, 0.83, 0.47, 0.95), 2.0)
	# Soft glow for high tiers.
	if tier >= 4:
		var glow_a := 0.10 + 0.05 * (tier - 4)
		draw_circle(rect.get_center(), rect.size.x * 0.34, Color(tint.r, tint.g, tint.b, glow_a))
	# Icon art is authored in roughly 36–56 unit space; scale it to fit the cell.
	var icon_s: float = minf(rect.size.x, rect.size.y) / 62.0
	_draw_icon(rect.get_center() + Vector2(0, -3.0), icon_s, chain, tier)
	# Tier pips along bottom.
	var pip_count := tier
	var pip_w := 3.4
	var total_w := pip_count * pip_w + (pip_count - 1) * 1.4
	var start_x := rect.get_center().x - total_w * 0.5 + pip_w * 0.5
	var py := rect.end.y - 5.5
	for p in range(pip_count):
		draw_circle(Vector2(start_x + p * (pip_w + 1.4), py), 1.35, Color(tint.r, tint.g, tint.b, 0.96))
	if pulse_t >= 0.0:
		var k2 := clampf(pulse_t / 0.42, 0.0, 1.0)
		var ring := rect.grow(k2 * 6.0)
		_draw_ring(ring, Color(1.0, 0.86, 0.52, (1.0 - k2) * 0.8), 1.5)


func _draw_icon(center: Vector2, s: float, chain: String, tier: int) -> void:
	match chain:
		"letter":
			_draw_letter_icon(center, s, tier)
		"key":
			_draw_key_icon(center, s, tier)
		"light":
			_draw_light_icon(center, s, tier)


func _poly(center: Vector2, pts: Array, s: float, col: Color) -> void:
	var out := PackedVector2Array()
	for p in pts:
		out.append(center + Vector2(float(p[0]), float(p[1])) * s)
	draw_colored_polygon(out, col)


func _draw_letter_icon(c: Vector2, s: float, tier: int) -> void:
	var paper := Color(0.92, 0.86, 0.72)
	var paper_dark := Color(0.74, 0.65, 0.49)
	var ink := Color(0.30, 0.21, 0.14)
	var seal := Color(0.72, 0.18, 0.15)
	if tier <= 2:
		# Sheet or folded note.
		_poly(c, [[-15, -18], [11, -18], [16, -10], [16, 18], [-15, 18]], s, paper)
		_poly(c, [[11, -18], [16, -10], [7, -10]], s, paper_dark)
		for i in range(3):
			var y := -5.0 + i * 6.5
			draw_line(c + Vector2(-9, y) * s, c + Vector2(8 - (i % 2) * 3, y) * s, Color(ink.r, ink.g, ink.b, 0.75), 1.6 * s, true)
		if tier == 2:
			_poly(c, [[-15, 18], [0, 5], [15, 18]], s, Color(0.82, 0.74, 0.58))
			draw_line(c + Vector2(-14, 17) * s, c + Vector2(0, 4) * s, paper_dark, 1.2 * s, true)
			draw_line(c + Vector2(14, 17) * s, c + Vector2(0, 4) * s, paper_dark, 1.2 * s, true)
	else:
		# Envelope with wax seal, ribbon for higher tiers.
		_poly(c, [[-19, -13], [19, -13], [19, 15], [-19, 15]], s, paper)
		_poly(c, [[-19, -13], [0, 3], [19, -13]], s, Color(0.82, 0.74, 0.59))
		draw_line(c + Vector2(-18, -12) * s, c + Vector2(0, 3) * s, paper_dark, 1.4 * s, true)
		draw_line(c + Vector2(18, -12) * s, c + Vector2(0, 3) * s, paper_dark, 1.4 * s, true)
		draw_line(c + Vector2(-19, 15) * s, c + Vector2(-4, 2) * s, paper_dark, 1.2 * s, true)
		draw_line(c + Vector2(19, 15) * s, c + Vector2(4, 2) * s, paper_dark, 1.2 * s, true)
		draw_circle(c + Vector2(0, 3) * s, 5.2 * s, seal)
		draw_circle(c + Vector2(-1, 2) * s, 2.4 * s, seal.lightened(0.20))
		if tier >= 4:
			draw_line(c + Vector2(0, -13) * s, c + Vector2(0, 15) * s, Color(0.30, 0.48, 0.48, 0.85), 3.0 * s)
		if tier >= 5:
			draw_arc(c + Vector2(0, 1) * s, 22.0 * s, 0, TAU, 20, Color(0.95, 0.76, 0.36, 0.9), 1.5 * s, true)
		if tier >= 6:
			draw_line(c + Vector2(-9, 23) * s, c + Vector2(0, 19) * s, Color(0.95, 0.76, 0.36, 0.9), 1.8 * s, true)
			draw_line(c + Vector2(0, 19) * s, c + Vector2(9, 23) * s, Color(0.95, 0.76, 0.36, 0.9), 1.8 * s, true)


func _draw_key_icon(c: Vector2, s: float, tier: int) -> void:
	var metal := Color(0.78, 0.70, 0.52)
	var metal_hi := Color(0.96, 0.88, 0.64)
	var dark := Color(0.20, 0.17, 0.12)
	if tier == 1:
		# Bent pin.
		draw_line(c + Vector2(-17, 14) * s, c + Vector2(-3, -14) * s, metal_hi, 3.0 * s, true)
		draw_line(c + Vector2(-3, -14) * s, c + Vector2(17, -6) * s, metal, 3.0 * s, true)
		draw_circle(c + Vector2(-17, 14) * s, 2.4 * s, metal_hi)
		return
	# Key ring bow on left, shaft to right, teeth down.
	var bow := Vector2(-13, 0)
	var ring_r := 9.0 if tier <= 3 else 11.0
	draw_arc(c + bow * s, ring_r * s, 0, TAU, 22, metal, 3.4 * s, true)
	draw_circle(c + bow * s, max(2.6, ring_r - 4.0) * s, Color(0, 0, 0, 0.0))
	draw_line(c + Vector2(-5, 0) * s, c + Vector2(19, 0) * s, metal_hi, 3.4 * s, true)
	draw_line(c + Vector2(-4, -1) * s, c + Vector2(17, -1) * s, Color(1, 1, 1, 0.30), 1.0 * s, true)
	# Teeth.
	draw_line(c + Vector2(17, 0) * s, c + Vector2(17, 9) * s, metal, 3.0 * s, true)
	draw_line(c + Vector2(11, 0) * s, c + Vector2(11, 6) * s, metal, 2.6 * s, true)
	if tier >= 4:
		draw_arc(c + bow * s, (ring_r - 4.0) * s, 0, TAU, 16, dark, 1.3 * s, true)
		draw_circle(c + bow * s, 2.4 * s, metal_hi)
	if tier >= 5:
		# Crown / harbor crest on bow.
		_poly(c + bow * s, [[-5, -9], [-3, -14], [0, -11], [3, -14], [5, -9]], s, Color(0.93, 0.77, 0.40))
	if tier >= 6:
		# Lighthouse rays.
		for a in [-0.8, 0.0, 0.8]:
			draw_line(c + Vector2(19, -2) * s, c + Vector2(19 + cos(a) * 5, -2 + sin(a) * 8) * s, Color(1.0, 0.84, 0.48, 0.9), 1.5 * s, true)


func _draw_light_icon(c: Vector2, s: float, tier: int) -> void:
	var flame := Color(1.0, 0.78, 0.36)
	var flame_hi := Color(1.0, 0.93, 0.70)
	var wax := Color(0.86, 0.80, 0.67)
	var brass := Color(0.76, 0.58, 0.28)
	var brass_hi := Color(0.95, 0.79, 0.44)
	var glass := Color(0.65, 0.86, 0.84, 0.80)
	if tier == 1:
		# Candle stub.
		draw_rect(Rect2(c + Vector2(-6, -2) * s, Vector2(12, 19) * s), wax)
		draw_rect(Rect2(c + Vector2(-7, 15) * s, Vector2(15, 4) * s), brass)
		draw_line(c + Vector2(0, -2) * s, c + Vector2(0, -6) * s, Color(0.2, 0.15, 0.1), 1.2 * s)
		_teardrop(c + Vector2(0, -10) * s, 4.8 * s, 8.5 * s, flame, flame_hi)
		return
	if tier == 2:
		# Oil lamp.
		_poly(c, [[-14, 16], [14, 16], [10, 6], [-10, 6]], s, brass)
		draw_rect(Rect2(c + Vector2(-10, 6) * s, Vector2(20, 4) * s), brass_hi)
		draw_arc(c + Vector2(0, 4) * s, 7.0 * s, 0, TAU, 18, glass, 2.0 * s, true)
		_teardrop(c + Vector2(0, -6) * s, 4.4 * s, 8.0 * s, flame, flame_hi)
		draw_circle(c + Vector2(0, -7) * s, 9.0 * s, Color(1.0, 0.78, 0.4, 0.12))
		draw_line(c + Vector2(-15, 16) * s, c + Vector2(15, 16) * s, brass_hi, 3.0 * s, true)
		return
	if tier == 3:
		# Glass prism + bent light ray.
		_poly(c, [[0, -19], [18, 15], [-18, 15]], s, Color(0.68, 0.88, 0.88, 0.75))
		draw_polyline(PackedVector2Array([c + Vector2(-28, -6) * s, c + Vector2(0, 2) * s, c + Vector2(27, 15) * s]), flame, 2.2 * s, true)
		draw_line(c + Vector2(0, 2) * s, c + Vector2(24, 2) * s, Color(0.65, 0.88, 0.86, 0.75), 1.6 * s, true)
		draw_line(c + Vector2(0, 2) * s, c + Vector2(20, -10) * s, Color(0.95, 0.72, 0.85, 0.75), 1.6 * s, true)
		draw_line(c + Vector2(-18, 15) * s, c + Vector2(18, 15) * s, Color(0.93, 0.96, 0.96, 0.9), 2.4 * s, true)
		return
	if tier == 4:
		# Fog lantern.
		draw_circle(c + Vector2(0, 0) * s, 16.0 * s, Color(1.0, 0.70, 0.32, 0.10))
		draw_rect(Rect2(c + Vector2(-9, -12) * s, Vector2(18, 25) * s), Color(0.25, 0.35, 0.36, 0.9))
		draw_rect(Rect2(c + Vector2(-6, -10) * s, Vector2(12, 19) * s), Color(0.95, 0.78, 0.45, 0.82))
		_teardrop(c + Vector2(0, 1) * s, 3.6 * s, 7.5 * s, flame, flame_hi)
		draw_rect(Rect2(c + Vector2(-12, -16) * s, Vector2(24, 4) * s), brass)
		draw_rect(Rect2(c + Vector2(-12, 13) * s, Vector2(24, 4) * s), brass)
		draw_arc(c + Vector2(0, -22) * s, 6.0 * s, PI, TAU, 12, brass_hi, 2.0 * s, true)
		draw_line(c + Vector2(-10, -13) * s, c + Vector2(-10, 14) * s, brass_hi, 1.6 * s, true)
		draw_line(c + Vector2(10, -13) * s, c + Vector2(10, 14) * s, brass_hi, 1.6 * s, true)
		return
	# Beacon / dawn lens: radiant circular lamp.
	draw_circle(c, 24.0 * s, Color(1.0, 0.72, 0.34, 0.08))
	draw_circle(c, 17.0 * s, Color(1.0, 0.78, 0.42, 0.16))
	if tier == 5:
		# Harbor beacon with tower base.
		_poly(c, [[-8, 21], [-5, -2], [5, -2], [8, 21]], s, Color(0.20, 0.26, 0.28))
		draw_rect(Rect2(c + Vector2(-9, 1) * s, Vector2(18, 4) * s), brass_hi)
		draw_circle(c + Vector2(0, -8) * s, 7.0 * s, flame)
		draw_circle(c + Vector2(-1, -9) * s, 3.5 * s, flame_hi)
		for a in [-0.9, 0.0, 0.9]:
			draw_line(c + Vector2(0, -8) * s, c + Vector2(cos(a) * 17, -8 + sin(a) * 9) * s, Color(1.0, 0.86, 0.50, 0.8), 1.8 * s, true)
	else:
		# Dawn lens: golden ring with radiating rays.
		draw_circle(c, 14.0 * s, brass_hi)
		draw_circle(c, 10.0 * s, flame)
		draw_circle(c + Vector2(-3, -3) * s, 4.2 * s, flame_hi)
		draw_arc(c, 14.0 * s, 0, TAU, 24, Color(1.0, 0.94, 0.75, 0.9), 1.8 * s, true)
		for i in range(8):
			var a2 := TAU * i / 8.0
			draw_line(c + Vector2(cos(a2), sin(a2)) * 17.0 * s, c + Vector2(cos(a2), sin(a2)) * 24.0 * s, Color(1.0, 0.82, 0.46, 0.9), 1.8 * s, true)


func _teardrop(center: Vector2, rx: float, ry: float, col: Color, hi: Color) -> void:
	var pts := PackedVector2Array()
	for i in range(16):
		var a := TAU * float(i) / 16.0
		var r := 1.0
		if sin(a) < 0.0:
			r = 1.0 + sin(a) * 0.85
		pts.append(center + Vector2(cos(a) * rx * r, sin(a) * ry * r))
	draw_colored_polygon(pts, col)
	var hi_pts := PackedVector2Array()
	for i in range(12):
		var a2 := TAU * float(i) / 12.0
		hi_pts.append(center + Vector2(cos(a2) * rx * 0.45 - rx * 0.18, sin(a2) * ry * 0.48 + ry * 0.10))
	draw_colored_polygon(hi_pts, Color(hi.r, hi.g, hi.b, 0.85))