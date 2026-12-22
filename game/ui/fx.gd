class_name Fx
extends Node2D
## Carved shapes, torn paper and numbers. Everything is fire-and-forget and never blocks input.
var items: Array = []

func _process(dt: float) -> void:
	if items.is_empty(): return
	var keep := []
	for i in items:
		i.age += dt
		if i.has("who") and is_instance_valid(i.who):
			i.p = i.who.centre() + i.off
			if i.k == "plate": i.p = Vector2(clampf(i.p.x, 260, get_viewport_rect().size.x - 260), maxf(344.0, i.p.y - i.who.bounds.y * 0.5) + i.stack + i.get("push", 0.0))
			if i.k == "plate":  # words stay clear of a number that is on its way past, and do not jump back
				for n in items:
					if n.k != "num" or n.age < 0 or n.age > n.life * 0.85 or absf(n.p.x - i.p.x) > 150: continue
					var at: float = n.p.y - n.rise * (1.0 - pow(1.0 - n.age / n.life, 3)) - n.s * 0.3
					if absf(at - i.p.y) < n.s * 0.42 + 24: i["push"] = i.get("push", 0.0) + at + n.s * 0.42 + 25 - i.p.y
		if i.age < i.life: keep.append(i)
		elif i.has("done"): i.done.call()
		if i.has("v"):
			i.p += i.v * dt
			i.v += i.get("g", Vector2.ZERO) * dt
			i.a = i.get("a", 0.0) + i.get("w", 0.0) * dt
	items = keep
	queue_redraw()

## Stretches or squeezes everything added while it is set, so long sequences follow the speed setting.
var pace := 1.0
func add(o: Dictionary) -> void:
	if pace != 1.0:
		o["life"] = o.get("life", 0.3) * pace
		o["delay"] = float(o.get("delay", 0.0)) * pace
	o["age"] = -float(o.get("delay", 0.0))
	items.append(o)

func burst(p: Vector2, col: Color, size: float = 90, spikes: int = 11) -> void:
	add({"k": "burst", "p": p, "c": col, "s": size, "n": spikes, "life": 0.2, "r": randf() * TAU})
func slash(p: Vector2, dir: float, col: Color, size: float = 210) -> void:
	add({"k": "slash", "p": p, "d": dir, "c": col, "s": size, "life": 0.24, "r": randf_range(-0.5, 0.35)})
## What a blow leaves behind depends on what did it. `d` is the way it travels.
func mark(kind: String, p: Vector2, d: float, col: Color, size: float) -> void:
	if kind == "slash" or kind == "": slash(p, d, col, size)
	else: add({"k": "mark", "m": kind, "p": p, "d": d, "c": col, "s": size, "life": 0.34, "r": randf_range(-0.18, 0.18)})
func moon(p: Vector2, size: float, life: float) -> void:
	add({"k": "moon", "p": p, "s": size, "life": life})
func jaws(w: float, h: float, life: float) -> void:
	add({"k": "jaws", "p": Vector2.ZERO, "w0": w, "h0": h, "life": life})
func rain(w: float, h: float, col: Color, life: float) -> void:
	for i in 130: add({"k": "drop", "p": Vector2(randf() * (w + 300), randf_range(-0.6, 0.1) * h), "v": Vector2(-560, 1900), "c": col, "s": randf_range(50, 130), "life": life * randf_range(0.5, 1.0), "delay": randf() * life * 0.5})
func fan(p: Vector2, col: Color, size: float = 150, dir: float = 1.0) -> void:
	add({"k": "fan", "p": p, "c": col, "s": size, "life": 0.5, "d": dir})
func compass(p: Vector2, col: Color, size: float = 130) -> void:
	add({"k": "compass", "p": p, "c": col, "s": size, "life": 0.55})
func ring(p: Vector2, col: Color, size: float = 160, life: float = 0.45) -> void:
	add({"k": "ring", "p": p, "c": col, "s": size, "life": life, "r": randf() * TAU})
func thorns(p: Vector2, n: int, big: float = 1.0) -> void:
	for i in mini(3 + n, 14): add({"k": "thorn", "p": p + Vector2(randf_range(-90, 90), 20), "s": randf_range(60, 150) * big, "w": big, "life": 0.55, "delay": i * 0.02, "r": randf_range(-0.35, 0.35)})
func scraps(p: Vector2, cols: Array, n: int = 16, force: float = 420) -> void:
	if App.still(): n = n / 4
	# a few long strips of cloth among the paper, when the blow is big enough to tear some
	if n >= 14 and Art.prop("leaf_scrap") != null:
		for i in n / 7: add({"k": "scrap", "pic": "leaf_scrap", "s": randf_range(46, 84), "p": p + Vector2.from_angle(randf() * TAU) * 40, "v": Vector2.from_angle(randf_range(-PI, 0.0)) * randf_range(0.5, 1.0) * force, "g": Vector2(0, 520), "w": randf_range(-5, 5), "a": randf() * TAU, "c": Color.WHITE, "life": randf_range(0.7, 1.1)})
	for i in n:
		var q := PackedVector2Array()
		var m := randi_range(4, 6)
		for j in m: q.append(Vector2.from_angle(TAU * j / m + randf() * 0.5) * randf_range(4, 13))
		add({"k": "scrap", "p": p + Vector2.from_angle(randf() * TAU) * randf_range(30, 70), "v": Vector2.from_angle(randf_range(-PI, 0.15)) * randf_range(0.3, 1.0) * force, "g": Vector2(0, 760), "w": randf_range(-9, 9), "a": randf() * TAU, "c": cols[randi() % cols.size()], "q": q, "life": randf_range(0.5, 1.0)})
## Gobs of ink, or anything else painted, thrown up and falling.
func gobs(pic: String, p: Vector2, n: int, force: float, big: float = 70) -> void:
	if App.still(): n = n / 4
	for i in n: add({"k": "scrap", "pic": pic, "s": big * randf_range(0.45, 1.25), "p": p + Vector2(randf_range(-90, 90), randf_range(-20, 20)), "v": Vector2.from_angle(randf_range(-PI * 0.92, -PI * 0.08)) * randf_range(0.45, 1.0) * force, "g": Vector2(0, 1250), "w": randf_range(-5, 5), "a": randf() * TAU, "c": UI.INK, "q": _disc(big * 0.2), "life": randf_range(0.8, 1.3)})
func embers(p: Vector2, spread: Vector2, n: int = 30) -> void:
	if App.still(): n = n / 4
	for i in n: add({"k": "ember", "p": p + Vector2(randf_range(-1, 1) * spread.x, randf_range(-1, 1) * spread.y), "v": Vector2(randf_range(-40, 40), randf_range(-190, -50)), "life": randf_range(0.6, 1.5), "s": randf_range(2, 5), "delay": randf() * 0.7})
var keep_off := Callable()  ## gives the boxes no number may climb into: a "+5" on a tile that says 5 reads as 55
func _below(p: Vector2, w: float, s: float) -> float:
	if not keep_off.is_valid(): return p.y
	for r: Rect2 in keep_off.call(): if p.x + w / 2 > r.position.x and p.x - w / 2 < r.end.x and p.y + s * 0.4 > r.position.y: p.y = maxf(p.y, r.end.y + s * 0.42)
	return p.y
## How far a new number may climb: to the moves above it, or to the number that got there first.
func _rise(p: Vector2, w: float, s: float) -> float:
	var top := _below(p - Vector2(0, 74), w, s)
	for i in items: if i.k == "num" and i.age < i.life * 0.8 and absf(i.p.x - p.x) < 60 + w / 2 and i.p.y - i.rise <= p.y: top = maxf(top, i.p.y - i.rise + (i.s + s) * 0.42)
	return clampf(p.y - top, 0.0, 74.0) if top > p.y - 74 else 74.0
func number(p: Vector2, text: String, col: Color, size: int = 64, o: Dictionary = {}) -> void:
	# Keep overlapping numbers apart, by how wide they really are and where they are now.
	var mine := UI.head.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, UI.fs(size)).x
	for again in 5:
		var clear := true
		for i in items:
			if i.k == "num" and i.age < i.life * 0.8 and absf(i.p.x - p.x) < (mine + UI.head.get_string_size(i.t, HORIZONTAL_ALIGNMENT_LEFT, -1, i.s).x) * 0.5 + 16 and absf(i.p.y - p.y) < (UI.fs(size) + i.s) * 0.42:
				p = Vector2(i.p.x + (mine + UI.head.get_string_size(i.t, HORIZONTAL_ALIGNMENT_LEFT, -1, i.s).x) * 0.5 + 22, p.y - 14)
				clear = false
				break
		if clear: break
	for i in items: if i.k == "num" and i.age > 0.3 and i.p.distance_to(p) < 190: i.age = maxf(i.age, i.life * 0.8)  # the last one makes way
	add({"k": "num", "p": p, "t": text, "c": col, "rise": _rise(p, mine, UI.fs(size)), "s": UI.fs(size), "life": o.get("life", 0.95), "delay": o.get("delay", 0.0)})
## A number that stays with the one it belongs to, wherever it lunges.
func number_on(who: Node2D, off: Vector2, text: String, col: Color, size: int = 64, o: Dictionary = {}) -> void:
	number(who.centre() + off, text, col, size, o)
	items[-1]["who"] = who
	items[-1]["off"] = items[-1].p - who.centre()
func thread(a: Vector2, b: Vector2, col: Color, life: float = 0.4) -> void:
	add({"k": "thread", "p": a, "b": b, "c": col, "life": life})
## Something thrown: it spins, trails, and lands on time.
func shot(shape: String, a: Vector2, b: Vector2, life: float, z: float = 1.0) -> void:
	if life <= 0: return
	if App.still():  # nothing crosses the room: a mark where it left, and the thing itself where it lands
		if items.is_empty() or items[-1].k != "shot": ring(a, UI.BONE, 60, 0.22)
		add({"k": "shot", "p": b, "b": b, "sh": shape, "life": maxf(life, 0.2), "arc": 0.0, "r": 0.0, "z": z})
		return
	add({"k": "shot", "p": a, "b": b, "sh": shape, "life": life, "arc": randf_range(20, 70), "r": randf_range(-6, 6), "z": z})
## A painted object with its own keyframes: [time 0..1, position, angle, scale, alpha]. It turns about `piv`, given as a fraction of the picture.
func prop(name: String, width: float, piv: Vector2, keys: Array, life: float, o: Dictionary = {}) -> bool:
	var t := Art.prop(name)
	if t == null or life <= 0 or App.still(): return t != null
	var i := {"k": "prop", "p": Vector2.ZERO, "tex": t, "w0": width, "piv": piv, "keys": keys, "life": life}
	i.merge(o)
	add(i)
	return true
func coins(p: Vector2, n: int) -> void:
	for i in (n if not App.still() else 4): add({"k": "scrap", "p": p + Vector2(randf_range(-160, 160), randf_range(-40, 40)), "v": Vector2(randf_range(-90, 90), randf_range(-60, 160)), "g": Vector2(0, 900), "w": randf_range(-9, 9), "a": randf() * TAU, "c": UI.SUN, "q": _disc(9), "pic": "gold_coin", "s": randf_range(30, 46), "life": randf_range(0.5, 0.9), "delay": randf() * 0.3})
static func _disc(r: float) -> PackedVector2Array:
	var q := PackedVector2Array()
	for i in 10: q.append(Vector2.from_angle(TAU * i / 10) * r)
	return q
func wave(p: Vector2, w: float) -> void:
	add({"k": "wave", "p": p, "s": w, "life": 0.7, "c": UI.TEAL})
func shards(p: Vector2, n: int = 9) -> void:
	for i in n: add({"k": "scrap", "p": p, "v": Vector2.from_angle(randf() * TAU) * randf_range(160, 520), "g": Vector2(0, 500), "w": randf_range(-12, 12), "a": randf() * TAU, "c": [Color("#c9fff4"), UI.TEAL, UI.BONE][i % 3], "q": PackedVector2Array([Vector2(-5, 14), Vector2(6, 9), Vector2(3, -19)]), "life": randf_range(0.4, 0.8)})

## Stamps a painted piece: `piv` is the point of the picture that sits on `at`, `w` its width there.
func _tex(name: String, at: Vector2, w: float, piv: Vector2, an: float, sc: Vector2, col: Color) -> bool:
	var t := Art.prop(name)
	if t == null: return false
	var sz := Vector2(w, w * t.get_height() / t.get_width())
	draw_set_transform(at, an, sc)
	draw_texture_rect(t, Rect2(-sz * piv, sz), false, col)
	draw_set_transform(Vector2.ZERO)
	return true
## Part of a painted piece: only what lies inside `cut` (0 to 1 across the picture) is drawn, so a stroke can be drawn as it lands.
func _cut(name: String, w: float, piv: Vector2, cut: PackedVector2Array, col: Color) -> bool:
	var t: Texture2D = Art.prop(name)
	if t == null: return false
	var sz := Vector2(w, w * t.get_height() / t.get_width())
	for part in Geometry2D.intersect_polygons(cut, PackedVector2Array([Vector2.ZERO, Vector2(1, 0), Vector2.ONE, Vector2(0, 1)])):
		if part.size() < 3 or Geometry2D.triangulate_polygon(part).is_empty(): continue
		var q := PackedVector2Array()
		for v in part: q.append((v - piv) * sz)
		draw_colored_polygon(q, col, part, t)
	return true
## The painted pieces are already inked in the game's colours; this only leans them towards whoever struck.
static func _lean(c: Color, al: float, k: float = 0.3) -> Color:
	var m := Color.WHITE.lerp(c.lightened(0.25), k)
	return Color(m, al)

func _draw() -> void:
	for i in items: if i.k != "num" and i.k != "plate": _one(i)
	for i in items: if i.k == "num" or i.k == "plate": _one(i)  # words over pictures, always
func _one(i: Dictionary) -> void:
		if i.age < 0: return
		var t: float = i.age / i.life
		var out := 1.0 - t
		match i.k:
			"burst":
				var q := PackedVector2Array()
				var e := 1.0 - pow(out, 3)
				if _tex("mark_hit", i.p, i.s * 2.3, Vector2(0.5, 0.5), i.r, Vector2.ONE * (0.5 + 0.55 * e), _lean(i.c, minf(1.0, out * 2.6), 0.12)): return
				for j in i.n * 2: q.append(i.p + Vector2.from_angle(i.r + PI * j / i.n) * i.s * (0.42 + 0.8 * e) * ((1.0 + 0.3 * sin(j * 3.1)) if j % 2 == 0 else 0.42))
				draw_colored_polygon(q, Color(UI.INK, out))
				var q2 := PackedVector2Array()
				for v in q: q2.append(i.p + (v - i.p) * 0.86)
				draw_colored_polygon(q2, Color(i.c, minf(1.0, out * 2)))
				var q3 := PackedVector2Array()
				for v in q: q3.append(i.p + (v - i.p) * 0.48 * out)
				if out > 0.15: draw_colored_polygon(q3, Color(UI.BONE, out))
			"slash":
				var head := minf(1.0, t * 2.6)
				var tail := maxf(0.0, t * 1.9 - 0.75)
				if Art.prop("mark_slash") != null:
					# the crescent is swept from its upper tip to its lower one, and its start fades behind it
					var hub := Vector2(0.65, 0.4)
					var pie := PackedVector2Array([hub])
					for j in 13: pie.append(hub + Vector2.from_angle(deg_to_rad(lerpf(238.0, 36.0, lerpf(tail, head, j / 12.0)))) * 0.95)
					draw_set_transform(i.p, i.r * 0.6, Vector2(-i.d, 1) * (0.92 + 0.16 * t))
					if head - tail > 0.08: _cut("mark_slash", i.s * 1.75, Vector2(0.4, 0.55), pie, _lean(i.c, minf(1.0, out * 4.0)))
					draw_set_transform(Vector2.ZERO)
					return
				var up := PackedVector2Array()
				var dn := PackedVector2Array()
				for j in 17:
					var u := lerpf(tail, head, j / 16.0)
					var an := lerpf(-1.25, 1.1, u)
					var c = Vector2(cos(an) * 0.55, sin(an)) * i.s
					var w: float = i.s * 0.17 * sin(PI * clampf((u - tail) / maxf(0.01, head - tail), 0, 1)) * (0.4 + out)
					var nrm := Vector2(cos(an), sin(an) * 0.6).normalized()
					up.append(c + nrm * w)
					dn.append(c - nrm * w * 0.35)
				dn.reverse()
				up.append_array(dn)
				draw_set_transform(i.p - Vector2(i.d * i.s * 0.3, 0), i.r, Vector2(i.d, 1))
				if head - tail > 0.12:
					draw_polyline(up, UI.INK, 12, true)
					draw_colored_polygon(up, i.c)
				draw_set_transform(Vector2.ZERO)
			"mark": _mark(i, t, out)
			"drop": draw_line(i.p, i.p + Vector2(0.28, -1.0) * i.s, Color(i.c, 0.85 * minf(1.0, out * 3.0)), 5, true)
			"moon":
				# a whole moon, a crack across it, two halves
				var grow := minf(1.0, t * 5.0)
				var part := smoothstep(0.42, 0.9, t)
				var crack := clampf((t - 0.2) / 0.2, 0.0, 1.0)
				var pale := Color(1, 1, 1, minf(1.0, out * 4.0))
				if Art.prop("moon_half_right") != null:
					var jit := Vector2(sin(i.age * 70.0) * 5.0 * crack * (1.0 - minf(1.0, part * 6.0)), 0)
					if crack <= 0.0: _tex("moon_whole", i.p, i.s * 2.0, Vector2(0.5, 0.5), 0.0, Vector2.ONE * grow, pale)
					else: for q in 2:
						var sgn := -1.0 if q == 0 else 1.0
						_tex("moon_half_left" if q == 0 else "moon_half_right", i.p + jit + Vector2(sgn * (6.0 * crack + 130 * part), 260 * part * part * i.s / 200.0), i.s * 1.06, Vector2(1.0 if q == 0 else 0.0, 0.5), sgn * 0.5 * part, Vector2.ONE * grow, pale)
					return
				for q in 2:
					var sgn := -1.0 if q == 0 else 1.0
					draw_set_transform(i.p + Vector2(sgn * 130 * part, 260 * part * part * i.s / 200.0), sgn * 0.5 * part, Vector2.ONE * grow)
					var poly := PackedVector2Array()
					for j in 21: poly.append(Vector2.from_angle(PI * 0.5 - sgn * PI * j / 20.0) * i.s)
					for j in range(1, 8): poly.append(Vector2((24.0 if j % 2 == 0 else -22.0), lerpf(-i.s, i.s, j / 8.0)))
					draw_colored_polygon(poly, Color(UI.INK, minf(1.0, out * 4.0)))
					var inner := PackedVector2Array()
					for v in poly: inner.append(v * 0.93 + Vector2(sgn * 2, 0))
					draw_colored_polygon(inner, Color(Color("#ffe9c2"), minf(1.0, out * 4.0)))
					for r in 6: draw_arc(Vector2.ZERO, i.s * (0.86 - r * 0.075), -sgn * 0.0 + (0.35 if q == 1 else PI - 1.15), (1.15 if q == 1 else PI - 0.35), 14, Color(UI.INK, 0.5 * minf(1.0, out * 4.0)), 3.0 - r * 0.35, true)
					for cr in [[0.5, -0.3, 0.14], [0.35, 0.45, 0.1], [0.72, 0.1, 0.08]]: draw_circle(Vector2(sgn * cr[0], cr[1]) * i.s, cr[2] * i.s, Color(Color("#d9b98a"), minf(1.0, out * 4.0)))
				draw_set_transform(i.p)
				if part <= 0.0 and crack > 0.0:
					var ln := PackedVector2Array()
					for j in 9: if j / 8.0 <= crack: ln.append(Vector2((24.0 if j % 2 == 0 else -22.0) if j % 8 != 0 else 0.0, lerpf(-i.s, i.s, j / 8.0)))
					if ln.size() > 1: draw_polyline(ln, UI.INK, 9, true)
				draw_set_transform(Vector2.ZERO)
			"jaws":
				# the sun's own teeth close over the whole stage and open again
				var shut: float = sin(minf(1.0, t * 1.25) * PI)
				if Art.prop("jaw_lower") != null:
					var tall: float = i.w0 * 1.08 * Art.prop("jaw_upper").get_height() / Art.prop("jaw_upper").get_width()
					var reach: float = minf(tall, i.h0 * 0.6)
					_tex("jaw_upper", Vector2(i.w0 / 2, -40 + (reach + 60) * shut), i.w0 * 1.08, Vector2(0.5, 1.0), sin(i.age * 50.0) * 0.004 * shut, Vector2.ONE, Color.WHITE)
					_tex("jaw_lower", Vector2(i.w0 / 2, i.h0 + 40 - (reach + 60) * shut), i.w0 * 1.08, Vector2(0.5, 0.0), 0.0, Vector2.ONE, Color.WHITE)
					return
				for q in 2:
					var y0: float = -40.0 if q == 0 else i.h0 + 40.0
					var dir := 1.0 if q == 0 else -1.0
					for j in 13:
						var x: float = i.w0 * (j + (0.0 if q == 0 else 0.5)) / 12.0
						var ln: float = i.h0 * (0.44 + 0.1 * sin(j * 2.1)) * shut
						draw_colored_polygon(PackedVector2Array([Vector2(x - i.w0 / 21.0, y0), Vector2(x + i.w0 / 21.0, y0), Vector2(x + sin(j) * 14, y0 + dir * (ln + 60))]), UI.INK)
						draw_colored_polygon(PackedVector2Array([Vector2(x - i.w0 / 26.0, y0), Vector2(x + i.w0 / 26.0, y0), Vector2(x + sin(j) * 14, y0 + dir * (ln + 34))]), Color("#ffe4b1"))
						draw_colored_polygon(PackedVector2Array([Vector2(x + i.w0 / 90.0, y0), Vector2(x + i.w0 / 26.0, y0), Vector2(x + sin(j) * 14, y0 + dir * (ln + 34))]), Color("#e58a35"))
			"fan":
				var e := 1.0 - pow(1.0 - minf(1, t * 2.4), 3)
				var al := minf(1.0, out * 2.2)
				if _tex("shell_fan", i.p + Vector2(i.d * i.s * 0.55, i.s * 0.62), i.s * 1.35, Vector2(0.5, 0.97), i.d * (0.5 - 0.42 * e), Vector2(e * i.d, e) * (1.0 + 0.05 * sin(minf(1.0, t * 3.0) * PI)), Color(Color.WHITE.lerp(i.c, 0.12), al)): return
				for ringi in 3:
					var rr: float = i.s * (0.5 + ringi * 0.26) * e
					for j in 5:
						var a0 := -1.1 + j * 0.44
						var q := PackedVector2Array()
						for m in 7:
							var an := a0 + 0.42 * m / 6.0
							q.append(Vector2.from_angle(an) * (rr + sin(PI * m / 6.0) * i.s * 0.1))
						draw_set_transform(i.p, 0, Vector2(i.d, 1))
						draw_polyline(q, Color(UI.INK, al), 13, true)
						draw_polyline(q, Color(i.c, al), 7 - ringi, true)
				draw_set_transform(Vector2.ZERO)
			"compass":
				var e := 1.0 - pow(1.0 - minf(1, t * 2.2), 3)
				if _tex("star_glint", i.p, i.s * 2.1, Vector2(0.5, 0.5), t * 0.9 - 0.3, Vector2.ONE * maxf(0.01, e), _lean(i.c, minf(1.0, out * 2.5), 0.25)): return
				draw_set_transform(i.p, t * 0.9, Vector2.ONE * e)
				for j in 8:
					var an := TAU * j / 8
					var ln: float = i.s * (1.0 if j % 2 == 0 else 0.52)
					var q := PackedVector2Array([Vector2.from_angle(an) * ln, Vector2.from_angle(an + 0.39) * i.s * 0.2, Vector2.from_angle(an - 0.39) * i.s * 0.2])
					draw_colored_polygon(q, Color(i.c if j % 2 == 0 else UI.BONE, minf(1, out * 2)))
				draw_arc(Vector2.ZERO, i.s * 0.7, 0, TAU, 40, Color(i.c, out), 4, true)
				draw_set_transform(Vector2.ZERO)
			"ring":
				var e := 1.0 - pow(out, 3)
				if _tex("ring_torn", i.p, i.s * 2.15, Vector2(0.5, 0.5), i.get("r", 0.0) + t * 0.5, Vector2.ONE * maxf(0.01, e), Color(i.c.lightened(0.15), minf(1.0, out * 1.6))): return
				draw_arc(i.p, i.s * e, 0, TAU, 56, Color(i.c, out), 2 + 12 * out, true)
			"thorn":
				var g := sin(minf(1.0, t * 1.9) * PI * 0.5) * (1.0 if t < 0.6 else out * 2.5)
				draw_set_transform(i.p, i.r, Vector2(i.get("w", 1.0), 1))
				var hh: float = i.s * g
				if Art.prop("thorn_cane") != null:
					_tex("thorn_cane", i.p + Vector2(0, 6), i.s * 0.62, Vector2(0.5, 1.0), i.r, Vector2((1.0 if fmod(absf(i.r) * 100.0, 2.0) < 1.0 else -1.0) * (0.7 + 0.3 * g), maxf(0.01, g)), Color(1, 1, 1, minf(1.0, out * 4.0)))
					return
				var tc := Color("#ef7a2d") if i.get("w", 1.0) == 1.0 else UI.RED
				draw_colored_polygon(PackedVector2Array([Vector2(-9, 4), Vector2(9, 4), Vector2(2, -hh)]), UI.INK)
				draw_colored_polygon(PackedVector2Array([Vector2(-5, 2), Vector2(5, 2), Vector2(1, -hh * 0.9)]), tc)
				draw_colored_polygon(PackedVector2Array([Vector2(4, -hh * 0.35), Vector2(22, -hh * 0.52), Vector2(3, -hh * 0.5)]), tc)
				draw_set_transform(Vector2.ZERO)
			"scrap" when i.has("pic") and Art.prop(i.pic) != null:
				_tex(i.pic, i.p, i.s, Vector2(0.5, 0.5), i.a, Vector2(1, (0.4 + 0.6 * absf(sin(i.age * 9.0))) if i.pic == "gold_coin" else 1.0), Color(1, 1, 1, minf(1.0, out * 3.0)))
			"scrap":
				draw_set_transform(i.p, i.a, Vector2(1, 0.4 + 0.6 * absf(sin(i.age * 9.0))))
				draw_colored_polygon(i.q, Color(i.c, minf(1.0, out * 2.4)))
				draw_set_transform(Vector2.ZERO)
			"ember":
				draw_circle(i.p, i.s * 2.4 * out, Color(1, 0.35, 0.1, 0.25 * out))
				draw_circle(i.p, i.s * out, Color(1, 0.8, 0.4, out))
			"thread":
				var n := 22
				var q := PackedVector2Array()
				for j in n + 1:
					var u := float(j) / n
					q.append(i.p.lerp(i.b, u) + Vector2(0, -sin(u * PI) * 90 * out + sin(u * 30 + i.age * 40) * 5 * out))
				draw_polyline(q, Color(UI.INK, out), 9, true)
				draw_polyline(q, Color(i.c, out), 4, true)
			"wave":
				var q := PackedVector2Array()
				var e := 1.0 - pow(out, 2)
				if Art.prop("wave_crest") != null:
					# it rears out of the floor, rolls on, and sinks back into it
					var up := sin(minf(1.0, t * 1.15) * PI)
					_tex("wave_crest", i.p + Vector2(i.s * (0.18 - 0.36 * e), 30.0), i.s * 1.15, Vector2(0.5, 1.0), 0.05 * sin(t * PI), Vector2(1.0, maxf(0.01, up)), Color(Color.WHITE.lerp(i.c, 0.35 if i.c.get_luminance() < 0.3 else 0.1), minf(1.0, out * 4.0)))
					return
				for j in 25:
					var u := j / 24.0
					q.append(i.p + Vector2((u - 0.5) * i.s * (0.6 + e * 0.6), -absf(sin(u * 16.0 + e * 5)) * 26 * out - sin(u * PI) * 40 * out))
				draw_polyline(q, Color(UI.INK, out), 14, true)
				draw_polyline(q, Color(i.c, out), 7, true)
			"shot":
				var u := t * t * (3.0 - 2.0 * t)
				for g in 5:
					var v: float = maxf(0.0, u - g * 0.07)
					var at: Vector2 = i.p.lerp(i.b, v) - Vector2(0, sin(v * PI) * i.arc)
					_thing(i.sh, at, (i.b - i.p).angle(), i.r * v, (1.0 - g * 0.17) * i.get("z", 1.0), 1.0 if g == 0 else 0.42 - g * 0.08)
			"prop":
				var ks: Array = i.keys
				var n := 0
				while n < ks.size() - 2 and t >= ks[n + 1][0]: n += 1
				var u := smoothstep(0.0, 1.0, clampf((t - ks[n][0]) / maxf(0.001, ks[n + 1][0] - ks[n][0]), 0, 1))
				var at: Vector2 = ks[n][1].lerp(ks[n + 1][1], u)
				var an := lerpf(ks[n][2], ks[n + 1][2], u)
				var sc := lerpf(ks[n][3], ks[n + 1][3], u)
				var al := lerpf(ks[n][4], ks[n + 1][4], u)
				var sz := Vector2(i.w0, i.w0 * i.tex.get_height() / i.tex.get_width())
				if i.has("rope"):
					# taut while it flies, slack once it holds
					var tail: Vector2 = at - Vector2.from_angle(an) * sz.x * i.piv.x * sc
					var q := PackedVector2Array()
					for j in 19:
						var v := j / 18.0
						q.append((i.rope as Vector2).lerp(tail, v) + Vector2(0, sin(v * PI) * (46.0 * absf(t - 0.4)) + sin(v * 22.0 + i.age * 30.0) * 3.0 * out))
					draw_polyline(q, Color(UI.INK, al), 11, true)
					draw_polyline(q, Color("#c9a063", al), 5, true)
				if i.has("glow"): draw_circle(at, i.w0 * 0.34 * sc, Color(i.glow, 0.22 * al))
				draw_set_transform(at, an, Vector2(sc, sc))
				draw_texture_rect(i.tex, Rect2(-sz * i.piv, sz), false, Color(i.get("tint", Color.WHITE), al))
				draw_set_transform(Vector2.ZERO)
			"plate":
				var a := minf(1.0, minf(i.age * 9.0, (i.life - i.age) * 5.0))
				var f := UI.heavy
				var fz := UI.fs(26)
				var w: float = f.get_string_size(i.t, HORIZONTAL_ALIGNMENT_LEFT, -1, fz).x
				var grow := 1.0 - pow(1.0 - minf(1.0, i.age * 7.0), 3)
				if i.age < 0.45 and not i.has("who"): draw_line(i.p, i.p.lerp(i.b, minf(1, i.age * 5.0)), Color(UI.SUN, 0.7 * (1.0 - i.age / 0.45)), 3, true)
				draw_set_transform(i.p, 0, Vector2(grow, 1))
				draw_style_box(CutBox.make(Color(0.02, 0.07, 0.09, 0.95 * a), Color(UI.SUN, a), {"width": 2.5, "notch": 8.0, "rough": 2.0, "shadow": Vector2.ZERO}), Rect2(-w / 2 - 18, -19, w + 36, 38))
				draw_string(f, Vector2(-w / 2, fz * 0.34), i.t, HORIZONTAL_ALIGNMENT_LEFT, -1, fz, Color(UI.SUN, a))
				draw_set_transform(Vector2.ZERO)
			"num":
				var rise: float = i.rise * (1.0 - pow(out, 3))
				var sc := 1.0 + 0.75 * pow(maxf(0.0, 1.0 - t * 6.0), 2)
				var al := minf(1.0, out * 3.0)
				var f := UI.head
				var w: float = f.get_string_size(i.t, HORIZONTAL_ALIGNMENT_LEFT, -1, i.s).x
				draw_set_transform(i.p - Vector2(0, rise), 0, Vector2(sc, sc))
				draw_string_outline(f, Vector2(-w / 2, i.s * 0.3), i.t, HORIZONTAL_ALIGNMENT_LEFT, -1, i.s, 16, Color(UI.INK, al))
				draw_string(f, Vector2(-w / 2, i.s * 0.3), i.t, HORIZONTAL_ALIGNMENT_LEFT, -1, i.s, Color(i.c, al))
				draw_set_transform(Vector2.ZERO)

func _pierce(i: Dictionary, t: float, hit: float, al: float) -> bool:
	# the point goes in; the splinters only fly once it has
	var a := maxf(0.0, t * 1.5 - 0.7)
	var b := 0.87 + 0.13 * smoothstep(0.8, 1.0, hit)
	draw_set_transform(i.p + Vector2(i.d * i.s * 1.5 * (hit - 1.0), 0), i.r, Vector2(i.d, 1))
	return _cut("mark_pierce", i.s * 2.4, Vector2(0.8, 0.5), PackedVector2Array([Vector2(a, 0), Vector2(b, 0), Vector2(b, 1), Vector2(a, 1)]), _lean(i.c, al))

func _mark(i: Dictionary, t: float, out: float) -> void:
	var s: float = i.s
	var hit := 1.0 - pow(1.0 - minf(1.0, t * 3.4), 3)
	var al := minf(1.0, out * 2.4)
	var ink := Color(UI.INK, al)
	var col := Color(i.c, al)
	draw_set_transform(i.p, i.r, Vector2(i.d, 1))
	match i.m:
		"bite":
			# two rows of teeth meet, and leave their print
			if Art.prop("jaw_upper") != null and Art.prop("jaw_lower") != null:
				var apart := s * 0.55 * (1.0 - hit) + s * 0.10 * smoothstep(0.55, 1.0, t)
				draw_set_transform(Vector2.ZERO)
				_tex("jaw_upper", i.p + Vector2(0, -apart + s * 0.10), s * 1.7, Vector2(0.5, 1.0), 0.0, Vector2.ONE, Color(1, 1, 1, al))
				_tex("jaw_lower", i.p + Vector2(0, apart - s * 0.10), s * 1.7, Vector2(0.5, 0.0), 0.0, Vector2.ONE, Color(1, 1, 1, al))
				return
			var gap: float = s * 0.62 * (1.0 - hit) + s * 0.07
			for q in 2:
				var up := -1.0 if q == 0 else 1.0
				for j in 6:
					var x := lerpf(-s * 0.62, s * 0.62, j / 5.0)
					var root_y := up * (gap + s * (0.46 - 0.3 * pow(absf(x) / s, 2.0)))
					var tip := up * gap * (0.4 if j % 2 == 0 else 1.0)
					draw_colored_polygon(PackedVector2Array([Vector2(x - s * 0.13, root_y), Vector2(x + s * 0.13, root_y), Vector2(x, tip)]), ink)
					draw_colored_polygon(PackedVector2Array([Vector2(x - s * 0.085, root_y), Vector2(x + s * 0.085, root_y), Vector2(x, tip + up * s * 0.05)]), Color(UI.BONE.lerp(i.c, t), al))
		"claws":
			if _cut("mark_claws", s * 1.8, Vector2(0.5, 0.5), PackedVector2Array([Vector2(-1, -1), Vector2(2.4 * hit, -1), Vector2(-1, 2.4 * hit)]) if hit < 0.97 else PackedVector2Array([Vector2.ZERO, Vector2(1, 0), Vector2.ONE, Vector2(0, 1)]), _lean(i.c, al)):
				draw_set_transform(Vector2.ZERO)
				return
			for j in 4:
				var a := Vector2(-s * 0.55 + j * s * 0.26, -s * 0.72 + absf(j - 1.5) * s * 0.1)
				var b := a + Vector2(s * 0.34, s * 1.35) * hit
				var n := (b - a).orthogonal().normalized() * s
				var one := PackedVector2Array()
				var two := PackedVector2Array()
				for k in 9:
					var u := k / 8.0
					var bow := a.lerp(b, u) + n * sin(u * PI) * 0.13
					var wide := sin(pow(u, 0.7) * PI) * 0.045 * (0.35 + out)
					one.append(bow + n * wide)
					two.append(bow - n * wide)
				two.reverse()
				var cut := one + two
				draw_polyline(cut + PackedVector2Array([a]), ink, 9, true)
				if hit > 0.1 and Geometry2D.triangulate_polygon(cut).size() > 0: draw_colored_polygon(cut, col)
		"pierce":
			var x0 := lerpf(-s * 1.5, s * 0.1, hit)
			if _pierce(i, t, hit, al):
				draw_set_transform(Vector2.ZERO)
				return
			draw_colored_polygon(PackedVector2Array([Vector2(x0 - s, -s * 0.03), Vector2(x0, -s * 0.13), Vector2(x0 + s * 0.72, 0), Vector2(x0, s * 0.13), Vector2(x0 - s, s * 0.03)]), ink)
			draw_colored_polygon(PackedVector2Array([Vector2(x0 - s * 0.86, 0), Vector2(x0, -s * 0.08), Vector2(x0 + s * 0.6, 0), Vector2(x0, s * 0.08)]), col)
			for j in 6:
				var an := -0.9 + j * 0.36
				draw_line(Vector2(s * 0.5, 0) + Vector2.from_angle(an) * s * 0.18, Vector2(s * 0.5, 0) + Vector2.from_angle(an) * s * (0.2 + 0.55 * hit), Color(UI.BONE, al), 6 * out + 1, true)
		"quake":  # the floor itself, thrown up
			if Art.prop("floor_crack") != null:
				draw_set_transform(Vector2.ZERO)
				_tex("floor_crack", i.p + Vector2(0, s * 0.12), s * 2.3, Vector2(0.5, 0.82), 0.0, Vector2(0.4 + 0.6 * hit, 0.2 + 0.85 * hit), Color(1, 1, 1, minf(1.0, out * 3.0)))
				return
		"crush":
			# the ground of the picture cracks outward
			if Art.prop("mark_crush") != null:
				draw_set_transform(Vector2.ZERO)
				_tex("mark_crush", i.p, s * 1.2, Vector2(0.5, 0.5), i.r, Vector2.ONE * (0.3 + 0.75 * hit + 0.06 * t), _lean(i.c, al, 0.2))
				return
			for j in 9:
				var an := TAU * j / 9.0 + 0.2
				var q := PackedVector2Array([Vector2.ZERO])
				for k in range(1, 5): q.append(Vector2.from_angle(an + (0.2 if k % 2 == 0 else -0.16)) * s * 0.27 * k * hit)
				draw_polyline(q, ink, 15 * out + 3, true)
				draw_polyline(q, col, 7 * out + 1, true)
			var pl := PackedVector2Array()
			for j in 14: pl.append(Vector2.from_angle(TAU * j / 14.0) * s * (0.5 if j % 2 == 0 else 0.3) * (0.5 + 0.5 * hit) * Vector2(1.2, 0.8))
			draw_colored_polygon(pl, Color(UI.BONE, al * out))
		"splash":
			if Art.prop("ink_splash") != null:
				draw_set_transform(Vector2.ZERO)
				var up := sin(minf(1.0, 0.25 + t * 0.85) * PI)
				_tex("ink_splash", i.p + Vector2(0, s * 0.5), s * 2.0, Vector2(0.5, 0.97), i.r * 0.4, Vector2(0.7 + 0.4 * hit, maxf(0.01, up * 1.1)), Color(Color.WHITE.lerp(i.c, 0.15), minf(1.0, out * 4.0)))
				return
			for j in 11:
				var an := lerpf(-PI * 0.96, -PI * 0.04, j / 10.0)
				var at := Vector2.from_angle(an) * s * (0.3 + 0.75 * hit) * (1.0 if j % 2 == 0 else 0.7) + Vector2(0, s * 0.8 * t * t)
				draw_circle(at, s * 0.12 * (0.5 + out), ink)
				draw_circle(at, s * 0.075 * (0.5 + out), col)
			var wv := PackedVector2Array()
			for j in 15: wv.append(Vector2(lerpf(-1.0, 1.0, j / 14.0) * s * (0.5 + 0.5 * hit), -absf(sin(j * 0.9 + t * 6.0)) * s * 0.3 * out + s * 0.24))
			draw_polyline(wv, ink, 17, true)
			draw_polyline(wv, col, 9, true)
		"lash":
			if Art.prop("mark_lash") != null:
				# it runs out along its length, cracks, and is pulled back
				var end := hit
				var from := maxf(0.0, t * 2.0 - 1.0)
				draw_set_transform(i.p, i.r + 0.12 * sin(t * PI), Vector2(i.d, 1.35 - 0.5 * t))
				if end - from > 0.04: _cut("mark_lash", s * 2.6, Vector2(0.55, 0.5), PackedVector2Array([Vector2(from, 0), Vector2(end, 0), Vector2(end, 1), Vector2(from, 1)]), _lean(i.c, al))
				draw_set_transform(Vector2.ZERO)
				if hit > 0.9: _tex("mark_hit", i.p + Vector2(i.d * s * 0.5, 0), s * 0.7 * (1.0 + t), Vector2(0.5, 0.5), i.r * 4.0, Vector2.ONE, _lean(i.c, al, 0.4))
				return
			var q := PackedVector2Array()
			for j in 24:
				var u := j / 23.0
				if u > hit: break
				q.append(Vector2(lerpf(s * 1.1, -s * 0.9, u), sin(u * PI * 1.6 + 0.4) * s * 0.5 * (1.0 - t * 0.4)))
			if q.size() > 2:
				draw_polyline(q, ink, 17 * out + 4, true)
				draw_polyline(q, col, 8 * out + 2, true)
				draw_circle(q[-1], s * 0.13 * out, Color(UI.BONE, al))
		"sparks":
			if Art.prop("mark_sparks") != null:
				draw_set_transform(Vector2.ZERO)
				_tex("mark_sparks", i.p, s * 2.0, Vector2(0.5, 0.5), i.r + t * 0.5, Vector2.ONE * (0.4 + 0.7 * hit), _lean(i.c, al))
				return
			for j in 8:
				var an := TAU * j / 8.0 + t
				var ln := s * (0.9 if j % 2 == 0 else 0.5) * hit
				draw_colored_polygon(PackedVector2Array([Vector2.from_angle(an) * ln, Vector2.from_angle(an + 0.3) * s * 0.2, Vector2.from_angle(an - 0.3) * s * 0.2]), col if j % 2 == 0 else Color(UI.BONE, al))
	draw_set_transform(Vector2.ZERO)

func _thing(sh: String, at: Vector2, dir: float, spin: float, z: float, al: float) -> void:
	var ink := Color(UI.INK, al)
	var white := Color(1, 1, 1, al)
	match sh:
		"paper": if _tex("folded_letter", at, 74 * z, Vector2(0.5, 0.5), dir + spin, Vector2(1.0, 0.5 + 0.5 * absf(cos(spin * 2.0))), white): return
		"ink": if _tex("ink_blob", at, 84 * z, Vector2(0.6, 0.5), dir, Vector2.ONE, white): return
		"light": if _tex("light_shard", at, 170 * z, Vector2(0.6, 0.5), dir, Vector2.ONE, white): return
		"coin": if _tex("gold_coin", at, 48 * z, Vector2(0.5, 0.5), spin * 0.3, Vector2(0.35 + 0.65 * absf(cos(spin * 2.0)), 1.0), white): return
	match sh:
		"paper":
			draw_set_transform(at, dir + spin, Vector2(z, z * (0.5 + 0.5 * absf(cos(spin * 2.0)))))
			draw_rect(Rect2(-24, -16, 48, 32), ink)
			draw_rect(Rect2(-20, -12, 40, 24), Color(UI.BONE, al))
			draw_polyline(PackedVector2Array([Vector2(-20, -12), Vector2(0, 4), Vector2(20, -12)]), ink, 3, true)
		"ink":
			draw_set_transform(at, dir, Vector2(z * 1.5, z))
			draw_circle(Vector2.ZERO, 19, Color(UI.TEAL, al * 0.6))
			draw_circle(Vector2.ZERO, 15, ink)
			draw_circle(Vector2(-26, 5), 8, ink)
			draw_circle(Vector2(-42, -4), 5, ink)
		"star", "light":
			draw_set_transform(at, spin if sh == "star" else dir, Vector2(z, z) if sh == "star" else Vector2(z * 2.4, z * 0.8))
			var q := PackedVector2Array()
			var o := PackedVector2Array()
			for k in 8:
				q.append(Vector2.from_angle(TAU * k / 8) * (24 if k % 2 == 0 else 8))
				o.append(Vector2.from_angle(TAU * k / 8) * (32 if k % 2 == 0 else 13))
			draw_colored_polygon(o, Color(UI.RED, al))
			draw_colored_polygon(q, Color(UI.SUN.lerp(UI.BONE, 0.5), al))
		"glass", "thorn", "spear":
			draw_set_transform(at, dir, Vector2(z, z) * (1.7 if sh == "spear" else 1.0))
			var c: Color = {"glass": Color("#a8fff0"), "thorn": Color("#ef7a2d"), "spear": UI.BONE}[sh]
			draw_colored_polygon(PackedVector2Array([Vector2(42, 0), Vector2(-28, -12), Vector2(-18, 0), Vector2(-28, 12)]), ink)
			draw_colored_polygon(PackedVector2Array([Vector2(34, 0), Vector2(-21, -7), Vector2(-13, 0), Vector2(-21, 7)]), Color(c, al))
		"coin":
			draw_set_transform(at, spin, Vector2(z * (0.35 + 0.65 * absf(cos(spin * 2.0))), z))
			draw_circle(Vector2.ZERO, 18, ink)
			draw_circle(Vector2.ZERO, 14, Color(UI.SUN, al))
			draw_circle(Vector2.ZERO, 7, Color("#a8622a", al))
		"net":
			draw_set_transform(at, spin * 0.4, Vector2(z, z))
			for k in 5:
				draw_line(Vector2(-34, -28 + k * 14), Vector2(34, -28 + k * 14), Color(UI.BONE, al), 3, true)
				draw_line(Vector2(-28 + k * 14, -34), Vector2(-28 + k * 14, 34), Color(UI.BONE, al), 3, true)
	draw_set_transform(Vector2.ZERO)
