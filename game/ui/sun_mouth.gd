class_name SunMouth
extends Node2D
## The sun over the battle. Three sockets hold the lit teeth. On the third Feed the mouth clamps shut.
var r := 118.0
var lit := 0
var ghost := 0       ## how many teeth a proposed Feed would light
var lethal := false
var clock := 0.0
var open := 1.0      ## 1 open, 0 shut
var glow := 0.0
var heat := 0.0
var spin := 0.0
var tooth_y := [0.0, 0.0, 0.0]  ## drop-in offsets
var tooth_pop := [1.0, 1.0, 1.0]
var chew := 0.0

func _process(dt: float) -> void:
	if not App.still():
		clock += dt
		spin += dt * (0.045 + heat * 0.5)
	glow = maxf(0, glow - dt * 1.6)
	chew = maxf(0, chew - dt)
	queue_redraw()

func _draw() -> void:
	var beat := 0.0 if App.still() else sin(clock * 1.3) * 0.012
	var s := 1.0 + beat + glow * 0.09
	for i in 5: draw_circle(Vector2.ZERO, r * (1.3 + i * 0.28) * s, Color(0.97, 0.5 - i * 0.05, 0.18, (0.075 + glow * 0.09 + heat * 0.05) * (1.0 - i * 0.17)))
	var rays := Art.ui("sun_rays")
	if rays != null:
		for ring in 2:
			var rs := r * (3.05 if ring == 0 else 2.72) * (s + glow * 0.12 + (0.0 if App.still() else sin(clock * (1.1 + ring) + ring) * 0.015))
			draw_set_transform(Vector2.ZERO, spin * (1.0 if ring == 0 else -1.6) + ring * 0.2, Vector2.ONE)
			draw_texture_rect(rays, Rect2(-rs / 2, -rs / 2, rs, rs), false)
	draw_set_transform(Vector2.ZERO)
	var t := Art.ui("sun_open")
	var d := r * 2.2 * s
	if t != null: draw_texture_rect(t, Rect2(-d / 2, -d / 2, d, d), false)
	# Eighteen separate teeth, so the mouth can breathe, chew and close.
	var tx := Art.ui("tooth")
	if tx == null: return
	var n := 18
	var gum := r * 0.70 * s
	for i in n:
		var a := TAU * i / n - PI / 2 + 0.03 * sin(clock * 0.6)
		var idle := 0.0 if App.still() else sin(clock * 1.9 + i * 1.7) * 0.05
		var chewing := absf(sin(clock * 19.0 + i)) * 0.3 * minf(1.0, chew * 3.0)
		var long := r * (0.33 + 0.07 * sin(i * 2.4) + idle * 0.5 + chewing) * lerpf(1.95, 1.0, open)
		var wide := r * 0.215
		draw_set_transform(Vector2.from_angle(a) * gum, a + PI / 2, Vector2.ONE)
		draw_texture_rect(tx, Rect2(-wide / 2, -long * 0.08, wide, long), false, Color(1, 1, 1) if heat < 0.01 else Color(1, 1 - heat * 0.3, 1 - heat * 0.6))
	draw_set_transform(Vector2.ZERO)

## Hunger sockets drawn on their own quiet plate under the mouth, so the count reads at a glance.
class Sockets extends Control:
	var sun: SunMouth
	func _init() -> void: custom_minimum_size = Vector2(196, 62)
	func _process(_d: float) -> void: queue_redraw()
	func _draw() -> void:
		var tx := Art.ui("tooth")
		draw_style_box(CutBox.make(Color("#061417"), UI.RED if sun.lethal and fmod(sun.clock, 0.7) < 0.45 else Color("#7d5426"), {"width": 3.0, "notch": 14.0, "rough": 3.0}), Rect2(Vector2.ZERO, size))
		for i in 3:
			var c := Vector2(size.x / 2 + (i - 1) * 58, size.y / 2)
			var on := i < sun.lit
			var maybe := not on and i < sun.lit + sun.ghost
			draw_circle(c, 22, Color("#132e33"))
			draw_arc(c, 22, 0, TAU, 28, Color("#3c5a58"), 2.0, true)
			if on or maybe:
				var a := 1.0 if on else 0.38 + 0.25 * sin(sun.clock * 5.0)
				var s: float = 42.0 * sun.tooth_pop[i]
				var o := Vector2(0, sun.tooth_y[i])
				if tx != null:
					var asp := float(tx.get_width()) / tx.get_height()
					draw_texture_rect(tx, Rect2(c + o - Vector2(s * asp, s) / 2, Vector2(s * asp, s)), false, Color(1, 1, 1, a))
				else: draw_colored_polygon(PackedVector2Array([c + o + Vector2(-13, -16), c + o + Vector2(13, -16), c + o + Vector2(0, 18)]), Color(UI.BONE, a))
				if on: draw_arc(c, 25, 0, TAU, 28, Color(UI.SUN, 0.8), 3.0, true)

func eat() -> void:
	glow = 1.0
	chew = 0.5
	if App.t(1) == 0: return
	var t := create_tween()
	t.tween_property(self, "open", 0.35, 0.08)
	t.tween_property(self, "open", 1.0, 0.24).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func light(n: int) -> void:
	lit = n
	if n > 0 and App.t(1) > 0:
		var i := n - 1
		var t := create_tween().set_parallel(true)
		t.tween_method(func(v): tooth_y[i] = v, -46.0, 0.0, 0.26).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
		t.tween_method(func(v): tooth_pop[i] = v, 1.7, 1.0, 0.26)

func bite() -> void:
	glow = 1.0
	if App.t(1) == 0: return
	var t := create_tween()
	t.tween_property(self, "scale", Vector2(1.55, 1.55), 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_property(self, "open", 0.0, 0.05)
	t.tween_property(self, "scale", Vector2(1.38, 1.2), 0.04)
	t.tween_interval(0.24)
	t.tween_property(self, "open", 1.0, 0.2)
	t.parallel().tween_property(self, "scale", Vector2.ONE, 0.4).set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_OUT)
