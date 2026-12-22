class_name CutBox
extends StyleBox
## Hand-cut paper: an uneven polygon with an ink edge, an offset registration shadow and optional hatching.
@export var fill := Color("#0c262b")
@export var edge := Color("#07191c")
@export var line := Color(0, 0, 0, 0)  ## inner keyline
@export var width := 3.0
@export var rough := 4.0
@export var notch := 10.0
@export var shadow := Vector2(0, 5)
@export var hatch := Color(0, 0, 0, 0)
@export var expand := 0.0

static func make(fill_: Color, edge_: Color, o: Dictionary = {}) -> CutBox:
	var b := CutBox.new()
	b.fill = fill_
	b.edge = edge_
	for k in o:
		if k == "pad": b.pad(o.pad[0], o.pad[1])
		else: b.set(k, o[k])
	return b
func pad(h: float, v: float) -> CutBox:
	content_margin_left = h
	content_margin_right = h
	content_margin_top = v
	content_margin_bottom = v
	return self

static func outline(r: Rect2, rough_: float, notch_: float) -> PackedVector2Array:
	# Deterministic in size only, so a panel never shimmers while it moves.
	var p := PackedVector2Array()
	var n := minf(notch_, minf(r.size.x, r.size.y) * 0.3)
	var c := [Vector2(r.position.x + n, r.position.y), Vector2(r.end.x - n * 0.7, r.position.y), Vector2(r.end.x, r.position.y + n * 0.8), Vector2(r.end.x, r.end.y - n),
		Vector2(r.end.x - n * 0.9, r.end.y), Vector2(r.position.x + n * 0.7, r.end.y), Vector2(r.position.x, r.end.y - n * 0.8), Vector2(r.position.x, r.position.y + n)]
	var h := int(r.size.x * 7 + r.size.y * 13)
	for i in 8:
		var a: Vector2 = c[i]
		var b: Vector2 = c[(i + 1) % 8]
		p.append(a)
		var l := a.distance_to(b)
		if l < 60: continue
		var steps := clampi(int(l / 74.0), 1, 14)
		var nrm := (b - a).normalized().orthogonal()
		for k in range(1, steps + 1):
			h = (h * 1103515245 + 12345) & 0x7fffffff
			var t := (k - 0.35 + float((h >> 8) % 100) / 160.0) / (steps + 0.6)
			if t < 0.97: p.append(a.lerp(b, t) + nrm * (float((h >> 16) % 100) / 100.0 - 0.35) * rough_)
	return p

func _draw(ci: RID, rect: Rect2) -> void:
	var r := rect.grow(expand)
	if r.size.x < 4 or r.size.y < 4: return
	var p := outline(r, rough, notch)
	if shadow != Vector2.ZERO:
		var q := PackedVector2Array()
		for v in p: q.append(v + shadow)
		RenderingServer.canvas_item_add_polygon(ci, q, PackedColorArray([Color(0, 0, 0, 0.45)]))
	if fill.a > 0: RenderingServer.canvas_item_add_polygon(ci, p, PackedColorArray([fill]))
	if hatch.a > 0:
		var x := r.position.x + 12.0
		while x < r.end.x + r.size.y * 0.5:
			var a := Vector2(minf(x, r.end.x - 6), r.position.y + 6 + maxf(0, (x - r.end.x + 6) * 2.0))
			var y2 := r.end.y - 6
			var bx := a.x - (y2 - a.y) * 0.5
			if bx < r.position.x + 6:
				y2 = a.y + (a.x - r.position.x - 6) * 2.0
				bx = r.position.x + 6
			if y2 > a.y: RenderingServer.canvas_item_add_line(ci, a, Vector2(bx, y2), hatch, 2.0, true)
			x += 14.0
	if line.a > 0:
		var inner := outline(r.grow(-7), rough * 0.6, notch * 0.8)
		inner.append(inner[0])
		RenderingServer.canvas_item_add_polyline(ci, inner, PackedColorArray([line]), 1.6, true)
	if width > 0 and edge.a > 0:
		p.append(p[0])
		p.append(p[1])
		RenderingServer.canvas_item_add_polyline(ci, p, PackedColorArray([edge]), width, true)
