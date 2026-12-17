extends Control
## Small emblem for the title and chapter cards: a wax-sealed letter, a key,
## and a lantern flame inside a brass ring.

var anim_time := 0.0
var reduce_motion := false


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2(116, 116)


func _process(delta: float) -> void:
	if reduce_motion:
		return
	anim_time += delta
	queue_redraw()


func _draw() -> void:
	var c := size * 0.5
	var flick := 1.0 + (sin(anim_time * 3.1) * 0.08 if not reduce_motion else 0.0)
	# Halo.
	for r in [50.0, 39.0, 30.0]:
		draw_circle(c, r, Color(0.95, 0.68, 0.32, 0.022 + (50.0 - r) * 0.0018))
	# Brass ring.
	draw_arc(c, 45.0, 0, TAU, 48, Color(0.80, 0.62, 0.32, 0.85), 2.0, true)
	draw_arc(c, 41.0, 0, TAU, 48, Color(0.92, 0.76, 0.44, 0.35), 1.0, true)
	# Letter envelope tilted slightly.
	var paper := Color(0.90, 0.84, 0.70)
	var paper_dark := Color(0.70, 0.62, 0.47)
	var ink := Color(0.28, 0.20, 0.13)
	var env := PackedVector2Array([c + Vector2(-26, -14), c + Vector2(25, -18), c + Vector2(28, 13), c + Vector2(-23, 17)])
	draw_colored_polygon(env, paper)
	draw_line(c + Vector2(-26, -14), c + Vector2(1, 2), paper_dark, 1.5, true)
	draw_line(c + Vector2(25, -18), c + Vector2(1, 2), paper_dark, 1.5, true)
	draw_line(c + Vector2(-23, 17), c + Vector2(-2, 1), paper_dark, 1.2, true)
	draw_line(c + Vector2(28, 13), c + Vector2(4, 0), paper_dark, 1.2, true)
	for i in range(2):
		draw_line(c + Vector2(-14, -4 + i * 5), c + Vector2(-5, -5 + i * 5), Color(ink.r, ink.g, ink.b, 0.55), 1.2, true)
	# Red wax seal.
	draw_circle(c + Vector2(1, 2), 8.5, Color(0.55, 0.12, 0.11))
	draw_circle(c + Vector2(1, 2), 6.2, Color(0.72, 0.19, 0.15))
	draw_arc(c + Vector2(1, 2), 4.0, 0, TAU, 18, Color(0.96, 0.74, 0.44, 0.65), 1.0, true)
	# Key crossing lower right.
	draw_arc(c + Vector2(21, 19), 6.0, 0, TAU, 18, Color(0.92, 0.80, 0.52), 2.4, true)
	draw_line(c + Vector2(25, 24), c + Vector2(42, 40), Color(0.95, 0.84, 0.56), 2.6, true)
	draw_line(c + Vector2(38, 36), c + Vector2(38, 42), Color(0.82, 0.68, 0.40), 2.2, true)
	# Flame above left.
	var fc := c + Vector2(-22, -26)
	for r in [16.0, 9.0]:
		draw_circle(fc, r, Color(1.0, 0.72, 0.34, 0.07))
	var flame := PackedVector2Array([
		fc + Vector2(0, -10 * flick), fc + Vector2(5.5, -1), fc + Vector2(4.2, 5), fc + Vector2(0, 8),
		fc + Vector2(-4.2, 5), fc + Vector2(-5.5, -1),
	])
	draw_colored_polygon(flame, Color(1.0, 0.76, 0.34))
	draw_circle(fc + Vector2(0, 3), 3.2, Color(1.0, 0.94, 0.72, 0.9))