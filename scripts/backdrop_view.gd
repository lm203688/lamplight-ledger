extends Control
## Full-screen atmospheric backdrop: storm sky, sea, lighthouse beam,
## rain, and the warm edge of the archive desk.

var anim_time := 0.0
var reduce_motion := false
var high_contrast := false


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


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
	# Sky gradient bands.
	var bands := 22
	for i in range(bands):
		var t := float(i) / float(bands - 1)
		var top := Color(0.035, 0.075, 0.10)
		var bot := Color(0.10, 0.16, 0.19)
		var c := top.lerp(bot, t)
		draw_rect(Rect2(0, h * 0.63 * t, w, h * 0.63 / bands + 1.0), c)
	# Moon halo behind clouds.
	var moon := Vector2(w * 0.74, h * 0.15)
	for r in [92.0, 66.0, 44.0]:
		draw_circle(moon, r, Color(0.73, 0.83, 0.82, 0.035 + (92.0 - r) * 0.0011))
	draw_circle(moon, 22.0, Color(0.88, 0.90, 0.79, 0.78))
	if not reduce_motion:
		var drift := sin(anim_time * 0.18) * 10.0
		for i in range(5):
			var cx := fmod(w * 0.10 + i * w * 0.23 + drift * (i - 2), w + 120.0) - 60.0
			var cy := h * (0.09 + 0.035 * (i % 3))
			for k in range(3):
				draw_circle(Vector2(cx + k * 26.0, cy + (k % 2) * 5.0), 30.0 - k * 4.0, Color(0.16, 0.22, 0.25, 0.20))
	# Distant cliffs.
	var cliff := PackedVector2Array([
		Vector2(0, h * 0.52), Vector2(w * 0.14, h * 0.47), Vector2(w * 0.30, h * 0.50),
		Vector2(w * 0.46, h * 0.53), Vector2(w * 0.56, h * 0.51), Vector2(w * 0.58, h * 0.64),
		Vector2(0, h * 0.64),
	])
	draw_colored_polygon(cliff, Color(0.045, 0.075, 0.085))
	# Lighthouse on the right cliff.
	_lighthouse(Vector2(w * 0.83, h * 0.51), h * 0.058, h)
	# Sea.
	draw_rect(Rect2(0, h * 0.63, w, h * 0.37), Color(0.035, 0.085, 0.105))
	for i in range(14):
		var yy := h * 0.635 + i * h * 0.017
		var amp := 2.0 + (i % 4) * 0.8
		var ph := anim_time * (0.45 + i * 0.04) + i * 0.9 if not reduce_motion else i * 0.9
		var x := -20.0
		while x < w + 20.0:
			var seg := 34.0 + (i % 3) * 12.0
			var y1 := yy + sin(x * 0.035 + ph) * amp
			var y2 := yy + sin((x + seg) * 0.035 + ph + 0.8) * amp
			var a := 0.10 + 0.10 * sin(x * 0.02 + i)
			draw_line(Vector2(x, y1), Vector2(x + seg, y2), Color(0.62, 0.78, 0.76, max(0.03, a)), 1.2, true)
			x += seg + 22.0
	# Rain.
	if not reduce_motion:
		for i in range(46):
			var rx := fmod(i * 79.0 + anim_time * 90.0, w + 40.0) - 20.0
			var ry := fmod(i * 131.0 + anim_time * 290.0, h * 0.75)
			draw_line(Vector2(rx, ry), Vector2(rx - 4.0, ry + 13.0), Color(0.68, 0.82, 0.84, 0.09), 1.0, true)
	# Archive desk foreground.
	draw_rect(Rect2(0, h * 0.86, w, h * 0.14), Color(0.050, 0.036, 0.028))
	draw_rect(Rect2(0, h * 0.86, w, 2.0), Color(0.33, 0.24, 0.15, 0.9))
	for i in range(8):
		var yy2 := h * 0.88 + i * h * 0.014
		draw_line(Vector2(0, yy2), Vector2(w, yy2 + sin(i * 1.7) * 6.0), Color(0.13, 0.095, 0.065, 0.45), 1.0)
	# Warm lantern pool.
	var pool := Vector2(w * 0.18, h * 0.90)
	for r in [140.0, 90.0, 42.0]:
		draw_circle(pool, r, Color(0.95, 0.60, 0.25, 0.018))
	if high_contrast:
		draw_rect(Rect2(0, 0, w, h), Color(0.02, 0.04, 0.06, 0.25))


func _lighthouse(base: Vector2, th: float, h: float) -> void:
	var bw := th * 0.34
	var tw := th * 0.22
	var top_y := base.y - th * 2.15
	var tower := PackedVector2Array([
		Vector2(base.x - bw, base.y), Vector2(base.x - tw, top_y),
		Vector2(base.x + tw, top_y), Vector2(base.x + bw, base.y),
	])
	draw_colored_polygon(tower, Color(0.11, 0.13, 0.14))
	# Pale stripes.
	for k in range(2):
		var yy := base.y - th * (0.55 + k * 0.72)
		var half := bw - (bw - tw) * (base.y - yy) / (th * 2.15)
		draw_rect(Rect2(base.x - half, yy - th * 0.10, half * 2.0, th * 0.20), Color(0.39, 0.41, 0.38, 0.62))
	# Gallery and lamp room.
	draw_rect(Rect2(base.x - tw * 1.35, top_y - 4.0, tw * 2.7, 5.0), Color(0.10, 0.12, 0.13))
	draw_rect(Rect2(base.x - tw * 0.85, top_y - th * 0.46, tw * 1.7, th * 0.42), Color(0.12, 0.14, 0.15))
	var lamp := Vector2(base.x, top_y - th * 0.25)
	draw_circle(lamp, th * 0.22, Color(1.0, 0.82, 0.42, 0.95))
	for r in [th * 0.55, th * 0.95]:
		draw_circle(lamp, r, Color(1.0, 0.80, 0.40, 0.06))
	# Rotating beam.
	var ang := -0.30 + (sin(anim_time * 0.42) * 0.34 if not reduce_motion else 0.08)
	var beam_len := th * 6.5
	var spread := 0.13
	for side in [-1.0, 1.0]:
		var a := ang if side > 0.0 else PI + ang
		var p1 := lamp + Vector2(cos(a), sin(a) * 0.52) * beam_len
		var p2 := lamp + Vector2(cos(a + spread), sin(a + spread) * 0.52) * beam_len
		var p0 := lamp + Vector2(cos(a - spread), sin(a - spread) * 0.52) * beam_len
		var alpha := 0.075 if side > 0.0 else 0.035
		draw_colored_polygon(PackedVector2Array([lamp, p1, p2]), Color(1.0, 0.88, 0.55, alpha))
		draw_colored_polygon(PackedVector2Array([lamp, p1, p0]), Color(1.0, 0.88, 0.55, alpha * 0.65))