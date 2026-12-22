class_name Glyph
## Vector suit marks and small symbols. Shape first, colour second, so they survive any palette.
static func suit(c: CanvasItem, k: String, p: Vector2, r: float, col: Color = Color(0, 0, 0, 0), ink: Color = UI.INK) -> void:
	if col.a == 0:
		var tx := Art.ui({"F": "suit_fang", "S": "suit_shell", "T": "suit_star"}[k])
		if tx != null and r > 11 and int(App.settings.palette) == 0:
			var s := Vector2(tx.get_width(), tx.get_height()) * (r * 2.25 / tx.get_height())
			c.draw_texture_rect(tx, Rect2(p - s / 2, s), false)
			return
		col = UI.suit_col(k)
	match k:
		"F":  # notched fang
			var q := PackedVector2Array([Vector2(-0.92, -0.8), Vector2(-0.3, -0.62), Vector2(0.0, -0.86), Vector2(0.34, -0.6), Vector2(0.94, -0.8), Vector2(0.52, 0.12), Vector2(0.3, 0.02), Vector2(0.06, 1.0), Vector2(-0.46, 0.06)])
			_poly(c, q, p, r, col, ink)
		"S":  # scalloped fan
			var q := PackedVector2Array([Vector2(-0.24, 0.92), Vector2(-0.34, 0.6)])
			for j in 5:
				var a0 := PI + 0.05 + j * (PI - 0.1) / 5
				for m in 5: q.append(Vector2.from_angle(a0 + (PI - 0.1) / 5 * m / 4.0) * (0.86 + 0.15 * sin(PI * m / 4.0)) + Vector2(0, 0.12))
			q.append_array([Vector2(0.34, 0.6), Vector2(0.24, 0.92)])
			_poly(c, q, p, r, col, ink)
			for j in 4:
				var a := PI + 0.05 + (j + 1) * (PI - 0.1) / 5
				c.draw_line(p + Vector2(0, 0.6) * r, p + (Vector2.from_angle(a) * 0.72 + Vector2(0, 0.12)) * r, ink, maxf(1.4, r * 0.1), true)
		_:  # four-point compass
			var q := PackedVector2Array()
			for j in 8: q.append(Vector2.from_angle(TAU * j / 8 - PI / 2) * (1.05 if j % 2 == 0 else 0.34))
			_poly(c, q, p, r, col, ink)
			for j in 4: c.draw_line(p, p + Vector2.from_angle(TAU * j / 4 - PI / 2) * r * 0.62, Color(ink, 0.55), maxf(1.0, r * 0.07), true)

static func _poly(c: CanvasItem, q: PackedVector2Array, p: Vector2, r: float, col: Color, ink: Color) -> void:
	var o := PackedVector2Array()
	for v in q: o.append(p + v * r)
	c.draw_colored_polygon(o, col)
	o.append(o[0])
	o.append(o[1])
	if ink.a > 0: c.draw_polyline(o, ink, maxf(1.6, r * 0.16), true)

static func shield(c: CanvasItem, p: Vector2, r: float, col: Color, ink: Color = UI.INK) -> void:
	var q := PackedVector2Array()
	for j in 4:
		for m in 5: q.append(Vector2(lerpf(-0.9, 0.9, (j + m / 4.0) / 4.0), -0.62 - 0.2 * sin(PI * m / 4.0)))
	q.append_array([Vector2(0.9, 0.15), Vector2(0.55, 0.7), Vector2(0, 1.02), Vector2(-0.55, 0.7), Vector2(-0.9, 0.15)])
	_poly(c, q, p, r, col, ink)

static func spark(c: CanvasItem, p: Vector2, r: float, on: bool, clock: float = 0.0) -> void:
	c.draw_circle(p, r, UI.INK)
	c.draw_circle(p, r * 0.84, Color("#16343a"))
	if not on:
		c.draw_arc(p, r * 0.55, 0, TAU, 20, Color("#2f5559"), 2, true)
		return
	var q := PackedVector2Array()
	for j in 16: q.append(p + Vector2.from_angle(TAU * j / 16 + clock * 0.25) * r * (0.94 if j % 2 == 0 else 0.6))
	c.draw_colored_polygon(q, UI.RED)
	c.draw_circle(p, r * 0.56, UI.SUN)
	c.draw_circle(p - Vector2(r, r) * 0.14, r * 0.22, Color("#fff1cf"))

static func power(c: CanvasItem, p: Vector2, r: float) -> void:
	_poly(c, PackedVector2Array([Vector2(0, -1), Vector2(0.85, -0.05), Vector2(0.38, -0.05), Vector2(0.38, 0.35), Vector2(-0.38, 0.35), Vector2(-0.38, -0.05), Vector2(-0.85, -0.05)]), p, r, UI.RED, UI.INK)
	_poly(c, PackedVector2Array([Vector2(-0.38, 0.55), Vector2(0.38, 0.55), Vector2(0.38, 0.85), Vector2(-0.38, 0.85)]), p, r, UI.SUN, UI.INK)
static func briar(c: CanvasItem, p: Vector2, r: float) -> void:
	c.draw_polyline(PackedVector2Array([p + Vector2(-0.8, 0.8) * r, p + Vector2(-0.2, 0.1) * r, p + Vector2(0.3, 0.0) * r, p + Vector2(0.8, -0.8) * r]), UI.INK, r * 0.5, true)
	c.draw_polyline(PackedVector2Array([p + Vector2(-0.8, 0.8) * r, p + Vector2(-0.2, 0.1) * r, p + Vector2(0.3, 0.0) * r, p + Vector2(0.8, -0.8) * r]), Color("#7fae5a"), r * 0.26, true)
	for v in [[Vector2(-0.45, 0.4), Vector2(-0.95, 0.05)], [Vector2(0.05, 0.05), Vector2(-0.05, -0.65)], [Vector2(0.5, -0.3), Vector2(1.0, 0.05)]]:
		c.draw_line(p + v[0] * r, p + v[1] * r, UI.INK, r * 0.42, true)
		c.draw_line(p + v[0] * r, p + v[1] * r, Color("#ef7a2d"), r * 0.2, true)
static func lock(c: CanvasItem, p: Vector2, r: float) -> void:
	c.draw_arc(p + Vector2(0, -0.25) * r, r * 0.46, PI, TAU, 14, UI.INK, r * 0.5, true)
	c.draw_arc(p + Vector2(0, -0.25) * r, r * 0.46, PI, TAU, 14, UI.BONE, r * 0.22, true)
	c.draw_rect(Rect2(p + Vector2(-0.75, -0.25) * r, Vector2(1.5, 1.15) * r), UI.INK)
	c.draw_rect(Rect2(p + Vector2(-0.58, -0.1) * r, Vector2(1.16, 0.84) * r), UI.BONE)
	c.draw_circle(p + Vector2(0, 0.28) * r, r * 0.17, UI.INK)
static func coin(c: CanvasItem, p: Vector2, r: float) -> void:
	c.draw_circle(p, r, UI.INK)
	c.draw_circle(p, r * 0.84, UI.SUN)
	c.draw_circle(p, r * 0.6, Color("#d98f22"))
	c.draw_colored_polygon(PackedVector2Array([p + Vector2(-0.26, -0.36) * r, p + Vector2(0.26, -0.36) * r, p + Vector2(0, 0.42) * r]), UI.BONE)

## A Control wrapper so glyphs can sit in containers.
class Icon extends Control:
	var kind := "F"
	var r := 14.0
	var on := true
	func _draw() -> void:
		var p := size / 2
		match kind:
			"F", "S", "T": Glyph.suit(self, kind, p, r)
			"guard": Glyph.shield(self, p, r, UI.TEAL)
			"spark": Glyph.spark(self, p, r, on)
			"power": Glyph.power(self, p, r)
			"briar": Glyph.briar(self, p, r)
			"lock": Glyph.lock(self, p, r)
			"coin": Glyph.coin(self, p, r)
static func icon(kind: String, r: float = 14) -> Icon:
	var i := Icon.new()
	i.kind = kind
	i.r = r
	i.custom_minimum_size = Vector2(r * 2.3, r * 2.3)
	i.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return i
