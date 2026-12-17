extends Control
## Procedural story stage: chapter backdrop + paper-cut character portraits.

const Data = preload("res://scripts/data.gd")

var left_id := "wren"
var right_id := "sable"
var left_mood := "neutral"
var right_mood := "guarded"
var active_speaker := ""
var backdrop_kind := "office"
var anim_time := 0.0
var reduce_motion := false
var high_contrast := false


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	clip_contents = true


func _process(delta: float) -> void:
	if reduce_motion:
		return
	anim_time += delta
	queue_redraw()


func _draw() -> void:
	var w := size.x
	var h := size.y
	if w < 2.0 or h < 2.0:
		return
	# Rounded dark panel.
	draw_rect(Rect2(0, 0, w, h), Color(0.048, 0.066, 0.078, 0.97))
	_mini_harbor(Rect2(0, 0, w, h), backdrop_kind)
	# Vignette edges.
	draw_rect(Rect2(0, 0, w, h * 0.16), Color(0.015, 0.025, 0.035, 0.55))
	draw_rect(Rect2(0, h * 0.62, w, h * 0.38), Color(0.015, 0.025, 0.035, 0.45))
	# Portrait spots.
	var cy := h * 0.36
	var scale_factor := clampf(h / 140.0, 0.86, 1.15)
	var lc := Vector2(w * 0.20, cy)
	var rc := Vector2(w * 0.80, cy)
	if active_speaker == left_id:
		_draw_spot(lc, scale_factor, Color(0.95, 0.74, 0.42, 0.13))
	elif active_speaker == right_id:
		_draw_spot(rc, scale_factor, Color(0.95, 0.74, 0.42, 0.13))
	_draw_portrait(lc, scale_factor, left_id, left_mood)
	_draw_portrait(rc, scale_factor, right_id, right_mood)
	if active_speaker != "":
		if active_speaker != left_id:
			draw_rect(Rect2(0, 0, w * 0.40, h * 0.74), Color(0.02, 0.03, 0.04, 0.43))
		if active_speaker != right_id:
			draw_rect(Rect2(w * 0.60, 0, w * 0.40, h * 0.74), Color(0.02, 0.03, 0.04, 0.43))
	# Bottom rim light and panel border.
	draw_line(Vector2(0, h - 1.0), Vector2(w, h - 1.0), Color(0.43, 0.33, 0.22, 0.75), 1.0)
	draw_line(Vector2(0, 0), Vector2(w, 0), Color(0.43, 0.33, 0.22, 0.5), 1.0)
	if high_contrast:
		draw_rect(Rect2(0, 0, w, h), Color(0.9, 0.8, 0.55, 0.7), false, 1.5)


func _draw_spot(center: Vector2, s: float, col: Color) -> void:
	draw_circle(center + Vector2(0, 6 * s), 46.0 * s, Color(col.r, col.g, col.b, 1.0))
	draw_circle(center + Vector2(0, 6 * s), 31.0 * s, Color(col.r, col.g, col.b, col.a * 1.8))


func _mini_harbor(rect: Rect2, kind: String) -> void:
	var w := rect.size.x
	var h := rect.size.y
	var horizon := h * 0.58
	if kind == "dawn":
		for i in range(10):
			var t := float(i) / 9.0
			draw_rect(Rect2(0, h * 0.0 + horizon * t, w, horizon / 9.0 + 1.0), Color(0.16, 0.13, 0.17).lerp(Color(0.62, 0.36, 0.25), t))
		draw_circle(Vector2(w * 0.50, horizon), 28.0, Color(1.0, 0.79, 0.52, 0.82))
		draw_rect(Rect2(0, horizon, w, h - horizon), Color(0.16, 0.20, 0.23, 0.95))
		for i in range(7):
			var yy := horizon + 4.0 + i * h * 0.022
			draw_line(Vector2(w * 0.28 + i * 8.0, yy), Vector2(w * 0.72 - i * 4.0, yy), Color(1.0, 0.78, 0.48, 0.20 - i * 0.02), 1.2)
		# Silent lighthouse at right and gulls.
		_lighthouse_small(Vector2(w * 0.84, horizon), 26.0, Color(0.12, 0.14, 0.16))
		for i in range(4):
			var gx := w * (0.22 + i * 0.09) + sin(anim_time * 0.3 + i) * 4.0
			var gy := h * (0.18 + (i % 2) * 0.06)
			draw_arc(Vector2(gx, gy), 4.0, PI * 1.1, PI * 1.9, 6, Color(0.18, 0.15, 0.16, 0.75), 1.2, true)
		# Warm dock posts.
		draw_rect(Rect2(0, h * 0.80, w, h * 0.20), Color(0.10, 0.075, 0.06, 0.95))
		return
	if kind == "cave":
		draw_rect(Rect2(0, 0, w, h), Color(0.035, 0.052, 0.06, 1.0))
		var arch := PackedVector2Array([
			Vector2(w * 0.22, h), Vector2(w * 0.27, h * 0.34), Vector2(w * 0.40, h * 0.12),
			Vector2(w * 0.60, h * 0.10), Vector2(w * 0.73, h * 0.30), Vector2(w * 0.80, h),
		])
		draw_colored_polygon(arch, Color(0.015, 0.025, 0.035, 1.0))
		for i in range(3):
			draw_line(Vector2(w * 0.38 + i * w * 0.08, h * 0.11), Vector2(w * 0.40 + i * w * 0.07, h * 0.20), Color(0.30, 0.38, 0.38, 0.7), 2.0)
		# Water reflection inside cave.
		draw_rect(Rect2(w * 0.30, h * 0.60, w * 0.40, h * 0.40), Color(0.05, 0.20, 0.22, 0.85))
		for i in range(5):
			var yy := h * 0.64 + i * h * 0.035
			var off := sin(anim_time * 0.6 + i) * 4.0
			draw_line(Vector2(w * 0.34 + off, yy), Vector2(w * 0.62 + off, yy), Color(0.48, 0.80, 0.78, 0.18), 1.0)
		# Hanging lantern.
		draw_line(Vector2(w * 0.62, 0), Vector2(w * 0.62, h * 0.14), Color(0.28, 0.22, 0.15), 2.0)
		draw_circle(Vector2(w * 0.62, h * 0.18), 16.0, Color(0.95, 0.66, 0.30, 0.10))
		draw_circle(Vector2(w * 0.62, h * 0.18), 4.5, Color(1.0, 0.82, 0.44, 0.95))
		draw_rect(Rect2(0, h * 0.81, w, h * 0.19), Color(0.035, 0.03, 0.026, 0.96))
		return

	# Office / shore / storm: sky, sea and the lighthouse.
	var storm := kind == "storm"
	for i in range(10):
		var t := float(i) / 9.0
		var top_col := Color(0.05, 0.08, 0.11) if not storm else Color(0.035, 0.04, 0.06)
		var bot_col := Color(0.14, 0.22, 0.24) if not storm else Color(0.11, 0.14, 0.17)
		draw_rect(Rect2(0, horizon * t, w, horizon / 9.0 + 1.0), top_col.lerp(bot_col, t))
	var mx := w * 0.30
	var my := h * 0.20
	draw_circle(Vector2(mx, my), 34.0, Color(0.75, 0.85, 0.82, 0.05))
	draw_circle(Vector2(mx, my), 14.0, Color(0.86, 0.90, 0.84, 0.80 if not storm else 0.35))
	# Cloud bars.
	for i in range(4):
		var cyy := h * (0.10 + i * 0.055)
		var cw := w * (0.28 + 0.07 * (i % 2))
		var cx := w * (0.55 + 0.06 * i) + sin(anim_time * 0.2 + i) * 6.0
		draw_rect(Rect2(cx, cyy, cw, 10.0), Color(0.13, 0.18, 0.20, 0.42))
	draw_rect(Rect2(0, horizon, w, h - horizon), Color(0.045, 0.11, 0.13, 0.96))
	for i in range(6):
		var yy2 := horizon + 5.0 + i * h * 0.04
		var xx := w * 0.12 + i * 12.0
		draw_line(Vector2(xx, yy2), Vector2(w * 0.82 - i * 9.0, yy2), Color(0.48, 0.69, 0.68, 0.16), 1.1)
	# Cliff + lighthouse.
	draw_colored_polygon(PackedVector2Array([
		Vector2(w * 0.60, h * 0.72), Vector2(w * 0.71, horizon - 4.0),
		Vector2(w * 0.94, horizon - 6.0), Vector2(w, h * 0.75),
	]), Color(0.055, 0.08, 0.085, 0.96))
	_lighthouse_small(Vector2(w * 0.82, horizon - 2.0), 29.0, Color(0.10, 0.13, 0.15))
	# Its lamp and soft beam.
	var lamp := Vector2(w * 0.82, horizon - 32.0)
	draw_circle(lamp, 3.2, Color(1.0, 0.83, 0.48, 0.95))
	var sweep := 0.24 + sin(anim_time * 0.5) * 0.10 if not reduce_motion else 0.20
	draw_colored_polygon(PackedVector2Array([lamp, lamp + Vector2(-w * 0.55, -h * sweep), lamp + Vector2(-w * 0.55, -h * sweep + 22.0)]), Color(1.0, 0.85, 0.52, 0.055))
	if storm:
		for i in range(16):
			var rx := fmod(i * 53.0 + anim_time * 120.0, w + 30.0) - 15.0
			var ry := fmod(i * 71.0 + anim_time * 310.0, h * 0.78)
			draw_line(Vector2(rx, ry), Vector2(rx - 4.0, ry + 12.0), Color(0.75, 0.82, 0.86, 0.16), 1.0, true)
	if kind == "office":
		# Window mullions and sill framing the harbor.
		draw_rect(Rect2(w * 0.24, 0, 3.0, h * 0.66), Color(0.15, 0.11, 0.075, 0.9))
		draw_rect(Rect2(w * 0.74, 0, 3.0, h * 0.66), Color(0.15, 0.11, 0.075, 0.9))
		draw_rect(Rect2(w * 0.24, h * 0.64, w * 0.51, 5.0), Color(0.17, 0.125, 0.08, 0.95))
		# Hanging lantern warm glow at left edge.
		draw_circle(Vector2(w * 0.33, h * 0.27), 18.0, Color(1.0, 0.65, 0.30, 0.06))
		draw_circle(Vector2(w * 0.33, h * 0.27), 3.5, Color(1.0, 0.82, 0.45, 0.95))
	# Bottom table edge.
	draw_rect(Rect2(0, h * 0.78, w, h * 0.22), Color(0.055, 0.041, 0.032, 0.96))
	draw_line(Vector2(0, h * 0.78), Vector2(w, h * 0.78), Color(0.34, 0.25, 0.16, 0.7), 1.0)


func _lighthouse_small(base: Vector2, th: float, col: Color) -> void:
	var bw := th * 0.26
	var tw := th * 0.17
	var top := base.y - th
	draw_colored_polygon(PackedVector2Array([
		Vector2(base.x - bw, base.y), Vector2(base.x - tw, top),
		Vector2(base.x + tw, top), Vector2(base.x + bw, base.y),
	]), col)
	draw_rect(Rect2(base.x - tw * 1.35, top - 2.0, tw * 2.7, 3.0), col)
	draw_rect(Rect2(base.x - tw * 0.75, top - th * 0.34, tw * 1.5, th * 0.30), col)
	draw_colored_polygon(PackedVector2Array([
		Vector2(base.x - tw, top - th * 0.34), Vector2(base.x, top - th * 0.55),
		Vector2(base.x + tw, top - th * 0.34),
	]), col)


func _ellipse(center: Vector2, rx: float, ry: float, color: Color, points: int = 24) -> void:
	var pts := PackedVector2Array()
	for i in range(points):
		var a := TAU * float(i) / float(points)
		pts.append(center + Vector2(cos(a) * rx, sin(a) * ry))
	draw_colored_polygon(pts, color)


func _poly(center: Vector2, s: float, pts: Array, color: Color) -> void:
	var out := PackedVector2Array()
	for p in pts:
		out.append(center + Vector2(float(p[0]), float(p[1])) * s)
	draw_colored_polygon(out, color)


func _line(center: Vector2, s: float, x1: float, y1: float, x2: float, y2: float, color: Color, width: float = 1.2) -> void:
	draw_line(center + Vector2(x1, y1) * s, center + Vector2(x2, y2) * s, color, width * s, true)


func _draw_portrait(center: Vector2, s: float, id: String, mood: String) -> void:
	if not Data.CHARACTERS.has(id):
		return
	# Soft ground shadow.
	_ellipse(center + Vector2(0, 47) * s, 30.0 * s, 6.0 * s, Color(0, 0, 0, 0.35))
	match id:
		"wren":
			_draw_wren(center, s, mood)
		"sable":
			_draw_sable(center, s, mood)
		"toby":
			_draw_toby(center, s, mood)
		"silas":
			_draw_silas(center, s, mood)


func _eyes(center: Vector2, s: float, mood: String, col: Color, y: float = -2.0, spread: float = 7.0) -> void:
	var open_scale := 1.0
	if mood in ["gentle", "warm", "hopeful"]:
		open_scale = 0.55
	elif mood in ["sad", "guarded"]:
		open_scale = 0.75
	for side in [-1.0, 1.0]:
		var ex: float = side * spread
		_ellipse(center + Vector2(ex, y) * s, 2.7 * s, 1.9 * s * open_scale, Color(0.96, 0.94, 0.87, 0.92))
		_ellipse(center + Vector2((ex + 0.4 * side), y + 0.2) * s, 1.25 * s, 1.5 * s * max(open_scale, 0.45), col)
		draw_circle(center + Vector2(ex + 0.8 * side, y - 0.5) * s, 0.6 * s, Color(1, 1, 1, 0.85))
		# Brow angle by mood.
		var inner_y := y - 4.1
		var outer_y := y - 4.1
		if mood in ["stern", "defiant", "angry"]:
			inner_y += 1.5
		elif mood in ["worried", "sad"]:
			inner_y -= 1.4
		elif mood in ["guarded"]:
			outer_y += 0.8
		_line(center, s, ex - side * 3.1, inner_y + inner_y * 0.0, ex + side * 3.1, outer_y + (0.6 if mood in ["worried", "sad"] else 0.0), col.lerp(Color(0.2, 0.15, 0.12), 0.25), 1.15)


func _mouth(center: Vector2, s: float, mood: String, y: float = 9.5, width: float = 5.0, col: Color = Color(0.35, 0.17, 0.15)) -> void:
	match mood:
		"warm", "gentle", "hopeful":
			draw_arc(center + Vector2(0, y - 1.5) * s, width * 0.72 * s, 0.25, PI - 0.25, 10, col, 1.3 * s, true)
		"angry", "stern", "defiant":
			_line(center, s, -width * 0.62, y, width * 0.62, y - (0.8 if mood == "defiant" else 0.0), col, 1.25)
		"sad":
			draw_arc(center + Vector2(0, y + 2.5) * s, width * 0.66 * s, PI + 0.35, TAU - 0.35, 10, col, 1.2 * s, true)
		"worried":
			_line(center, s, -width * 0.45, y + 0.5, width * 0.45, y - 0.5, col, 1.2)
		"guarded":
			_line(center, s, -width * 0.5, y, width * 0.42, y + 0.4, col, 1.2)
		_:
			_line(center, s, -width * 0.45, y, width * 0.45, y, col, 1.2)


func _draw_wren(c: Vector2, s: float, mood: String) -> void:
	var coat := Color(0.10, 0.33, 0.34)
	var coat_hi := Color(0.16, 0.46, 0.45)
	var hair := Color(0.38, 0.17, 0.10)
	var hair_hi := Color(0.52, 0.25, 0.14)
	var skin := Color(0.85, 0.66, 0.51)
	var scarf := Color(0.86, 0.56, 0.24)
	# Coat bust.
	_poly(c, s, [[-29, 46], [-26, 24], [-13, 15], [13, 15], [26, 24], [29, 46]], coat)
	_poly(c, s, [[-18, 22], [-6, 17], [-3, 46], [-13, 46]], coat_hi)
	_poly(c, s, [[16, 23], [22, 30], [21, 46], [15, 46]], Color(0.07, 0.25, 0.27))
	# Neck and cream collar.
	_poly(c, s, [[-5, 8], [5, 8], [6, 18], [-6, 18]], skin.darkened(0.12))
	_poly(c, s, [[-11, 17], [-3, 13], [0, 24], [-9, 25]], Color(0.91, 0.86, 0.74))
	_poly(c, s, [[11, 17], [3, 13], [0, 24], [9, 25]], Color(0.86, 0.80, 0.68))
	# Scarf.
	_poly(c, s, [[-12, 15], [12, 15], [10, 22], [-10, 22]], scarf)
	_poly(c, s, [[-15, 19], [-10, 20], [-12, 34], [-17, 32]], scarf.darkened(0.12))
	# Hair bun behind.
	draw_circle(c + Vector2(13, -15) * s, 8.5 * s, hair)
	draw_circle(c + Vector2(14.5, -17) * s, 4.5 * s, hair_hi)
	# Head.
	_ellipse(c + Vector2(0, 0) * s, 16.5 * s, 20.0 * s, skin)
	_ellipse(c + Vector2(7, 4) * s, 9.0 * s, 13.0 * s, Color(0, 0, 0, 0.06))
	# Hair cap and swept fringe.
	_poly(c, s, [[-17, -4], [-18, -16], [-10, -24], [2, -26], [13, -22], [18, -12], [16, -4], [10, -11], [3, -13], [-3, -8], [-9, -10], [-12, -3]], hair)
	_poly(c, s, [[-10, -22], [-2, -25], [6, -23], [1, -20], [-6, -19]], hair_hi)
	_line(c, s, -12, -17, -9, -6, hair.darkened(0.18), 1.6)
	# Pencil behind ear (right side).
	_line(c, s, 15, 4, 19, -10, Color(0.93, 0.72, 0.28), 1.7)
	draw_circle(c + Vector2(19, -10) * s, 1.6 * s, Color(0.85, 0.35, 0.25))
	# Face.
	_eyes(c, s, mood, Color(0.17, 0.24, 0.22), -2.0, 6.6)
	_line(c, s, -1.0, 1.5, 0.5, 5.2, Color(0.55, 0.35, 0.25), 1.0)
	_mouth(c, s, mood, 9.8, 5.0)
	# Freckles.
	for px in [-6.5, -4.8, 5.0, 6.8]:
		draw_circle(c + Vector2(px, 4.0) * s, 0.55 * s, Color(0.55, 0.32, 0.22, 0.55))


func _draw_sable(c: Vector2, s: float, mood: String) -> void:
	var coat := Color(0.43, 0.11, 0.14)
	var coat_hi := Color(0.56, 0.17, 0.19)
	var hair := Color(0.065, 0.06, 0.075)
	var hair_hi := Color(0.15, 0.13, 0.16)
	var skin := Color(0.87, 0.75, 0.65)
	# Coat.
	_poly(c, s, [[-29, 46], [-25, 24], [-12, 15], [12, 15], [25, 24], [29, 46]], coat)
	_poly(c, s, [[12, 22], [19, 24], [24, 46], [16, 46]], coat_hi)
	# Silver collar.
	_poly(c, s, [[-11, 16], [-2, 13], [0, 25], [-10, 25]], Color(0.83, 0.83, 0.80))
	_poly(c, s, [[11, 16], [2, 13], [0, 25], [10, 25]], Color(0.74, 0.75, 0.73))
	# Silver pin.
	draw_circle(c + Vector2(11, 28) * s, 2.0 * s, Color(0.86, 0.88, 0.86))
	# Neck.
	_poly(c, s, [[-5, 8], [5, 8], [6, 18], [-6, 18]], skin.darkened(0.10))
	# Bob hair back.
	_ellipse(c + Vector2(0, 0) * s, 21.0 * s, 24.0 * s, hair)
	# Face.
	_ellipse(c + Vector2(0, 1) * s, 15.0 * s, 19.0 * s, skin)
	# Bob sides and fringe.
	_poly(c, s, [[-20, 2], [-18, -17], [-8, -25], [8, -25], [18, -17], [20, 2], [16, 7], [14, -8], [8, -13], [-8, -13], [-14, -8], [-16, 7]], hair)
	_poly(c, s, [[-12, -20], [-2, -24], [8, -22], [1, -18], [-7, -17]], hair_hi)
	# Sharp eyeliner flick.
	for side in [-1.0, 1.0]:
		_line(c, s, side * 3.8, -2.2, side * 10.2, -4.0, hair, 1.15)
	_eyes(c, s, mood, Color(0.14, 0.13, 0.16), -1.2, 6.7)
	_line(c, s, -0.5, 1.8, 0.5, 5.0, Color(0.58, 0.42, 0.34), 0.9)
	_mouth(c, s, mood, 9.5, 4.7, Color(0.45, 0.14, 0.16))
	# Earring.
	draw_circle(c + Vector2(-15, 6) * s, 1.4 * s, Color(0.86, 0.88, 0.84))


func _draw_toby(c: Vector2, s: float, mood: String) -> void:
	var coat := Color(0.12, 0.20, 0.30)
	var coat_hi := Color(0.18, 0.28, 0.38)
	var skin := Color(0.72, 0.55, 0.41)
	var beard := Color(0.60, 0.61, 0.60)
	var beard_hi := Color(0.74, 0.74, 0.72)
	# Coat.
	_poly(c, s, [[-30, 46], [-26, 23], [-13, 15], [13, 15], [26, 23], [30, 46]], coat)
	_poly(c, s, [[-20, 26], [-13, 19], [-8, 46], [-19, 46]], coat_hi)
	# Wool collar and brass toggle.
	_poly(c, s, [[-12, 15], [-2, 17], [0, 28], [-10, 25]], Color(0.26, 0.32, 0.38))
	_poly(c, s, [[12, 15], [2, 17], [0, 28], [10, 25]], Color(0.21, 0.27, 0.33))
	draw_circle(c + Vector2(0, 30) * s, 2.2 * s, Color(0.82, 0.63, 0.30))
	# Neck.
	_poly(c, s, [[-5, 8], [5, 8], [6, 18], [-6, 18]], skin.darkened(0.15))
	# Head.
	_ellipse(c + Vector2(0, 0) * s, 17.0 * s, 20.0 * s, skin)
	# Gray beard.
	_poly(c, s, [[-16, 3], [-12, 12], [-6, 18], [0, 20], [6, 18], [12, 12], [16, 3], [13, 9], [8, 14], [0, 16], [-8, 14], [-13, 9]], beard)
	_poly(c, s, [[-8, 12], [-2, 14], [-1, 18], [-7, 17]], beard_hi)
	# Hair sideburns.
	_poly(c, s, [[-17, -8], [-14, -18], [-6, -22], [6, -22], [14, -18], [17, -8], [15, -3], [12, -11], [4, -14], [-4, -14], [-12, -11], [-15, -3]], beard)
	# Keeper cap with brass band.
	_poly(c, s, [[-19, -14], [-17, -24], [-6, -29], [8, -28], [18, -22], [20, -14]], Color(0.11, 0.16, 0.22))
	_poly(c, s, [[-20, -14], [20, -14], [22, -10], [-22, -10]], Color(0.08, 0.11, 0.15))
	draw_rect(Rect2(c.x - 15 * s, c.y - 17.5 * s, 30 * s, 3.2 * s), Color(0.80, 0.61, 0.29, 0.90))
	draw_circle(c + Vector2(0, -18) * s, 2.3 * s, Color(0.92, 0.77, 0.40))
	# Round brass glasses.
	for side in [-1.0, 1.0]:
		draw_arc(c + Vector2(side * 6.4, -1.5) * s, 4.8 * s, 0, TAU, 18, Color(0.82, 0.65, 0.34, 0.95), 1.3 * s, true)
		draw_circle(c + Vector2(side * 6.4, -1.5) * s, 1.4 * s, Color(0.16, 0.13, 0.11))
		draw_circle(c + Vector2(side * 6.4 + 0.8, -2.0) * s, 0.6 * s, Color(1, 1, 1, 0.8))
	_line(c, s, -1.6, -1.5, 1.6, -1.5, Color(0.82, 0.65, 0.34, 0.95), 1.1)
	_line(c, s, -11.2, -1.5, -16.0, -3.5, Color(0.82, 0.65, 0.34, 0.95), 1.0)
	_line(c, s, 11.2, -1.5, 16.0, -3.5, Color(0.82, 0.65, 0.34, 0.95), 1.0)
	# Brows.
	for side in [-1.0, 1.0]:
		_line(c, s, side * 3.2, -7.2, side * 10.2, -8.0, beard.darkened(0.25), 1.7)
	_line(c, s, -1.2, 2.5, 1.0, 5.6, skin.darkened(0.25), 1.1)
	_mouth(c, s, mood, 10.0, 5.0, Color(0.25, 0.17, 0.14))
	# Weather lines.
	_line(c, s, 11, -11, 14, -10, Color(0.48, 0.35, 0.27, 0.5), 0.8)
	_line(c, s, 11, -9, 14, -8, Color(0.48, 0.35, 0.27, 0.5), 0.8)


func _draw_silas(c: Vector2, s: float, mood: String) -> void:
	var coat := Color(0.11, 0.12, 0.15)
	var coat_hi := Color(0.18, 0.19, 0.23)
	var skin := Color(0.78, 0.69, 0.64)
	var hair := Color(0.68, 0.70, 0.73)
	var hair_hi := Color(0.82, 0.83, 0.85)
	# Double-breasted coat.
	_poly(c, s, [[-30, 46], [-26, 22], [-13, 14], [13, 14], [26, 22], [30, 46]], coat)
	_poly(c, s, [[-20, 26], [-13, 19], [-9, 46], [-19, 46]], coat_hi)
	_poly(c, s, [[-13, 14], [0, 24], [-7, 28], [-15, 20]], Color(0.18, 0.19, 0.22))
	_poly(c, s, [[13, 14], [0, 24], [7, 28], [15, 20]], Color(0.16, 0.17, 0.20))
	# Brass buttons.
	for bx in [-7.0, 7.0]:
		for by in [30.0, 38.0]:
			draw_circle(c + Vector2(bx, by) * s, 1.7 * s, Color(0.80, 0.63, 0.31))
	# White cravat.
	_poly(c, s, [[-4, 16], [4, 16], [2, 25], [0, 28], [-2, 25]], Color(0.85, 0.82, 0.75))
	# Neck.
	_poly(c, s, [[-5, 8], [5, 8], [6, 17], [-6, 17]], skin.darkened(0.12))
	# Head.
	_ellipse(c + Vector2(0, 0) * s, 16.0 * s, 20.5 * s, skin)
	# Swept silver hair.
	_poly(c, s, [[-17, -5], [-18, -15], [-12, -23], [0, -26], [12, -23], [18, -15], [17, -6], [13, -13], [6, -17], [-3, -15], [-11, -12]], hair)
	_poly(c, s, [[-10, -22], [1, -25], [10, -22], [2, -19], [-6, -19]], hair_hi)
	# Sideburn wings.
	_poly(c, s, [[-17, -8], [-14, -2], [-15, 3]], hair)
	_poly(c, s, [[17, -8], [14, -2], [15, 3]], hair)
	# Eyes, brows.
	_eyes(c, s, mood, Color(0.20, 0.22, 0.26), -1.6, 6.6)
	for side in [-1.0, 1.0]:
		_line(c, s, side * 2.8, -6.8, side * 10.5, -7.6, hair.darkened(0.35), 1.9)
	_line(c, s, -1.2, 1.8, 1.0, 5.4, skin.darkened(0.22), 1.1)
	# Silver mustache.
	_poly(c, s, [[-8, 8], [-2, 6], [0, 8], [2, 6], [8, 8], [7, 10.5], [2, 10], [0, 11.5], [-2, 10], [-7, 10.5]], hair)
	_mouth(c, s, mood, 12.0, 4.2, Color(0.28, 0.18, 0.17))
	# Collar pin: harbor seal.
	draw_circle(c + Vector2(15, 23) * s, 2.3 * s, Color(0.75, 0.69, 0.52))
	draw_circle(c + Vector2(15, 23) * s, 1.0 * s, Color(0.24, 0.22, 0.18))