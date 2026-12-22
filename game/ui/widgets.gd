class_name HpBar
extends RefCounted
## Health bars with a hatched forecast.
static func draw(c: CanvasItem, r: Rect2, hp: float, mx: int, loss: int = 0, gain: int = 0, show_num: bool = true, ghost: float = 0.0) -> void:
	c.draw_rect(r.grow(4), UI.INK)
	c.draw_rect(r, Color("#3a1712"))
	var u := r.size.x / maxf(1, mx)
	var mark := -1.0
	if ghost > hp: c.draw_rect(Rect2(r.position, Vector2(u * minf(ghost, mx), r.size.y)), Color("#e39a35"))
	c.draw_rect(Rect2(r.position, Vector2(u * hp, r.size.y)), UI.RED)
	c.draw_rect(Rect2(r.position, Vector2(u * hp, r.size.y * 0.3)), Color("#ee7350"))
	if loss > 0:
		var a: float = maxf(0, hp - loss)
		var seg := Rect2(r.position + Vector2(u * a, 0), Vector2(u * (hp - a), r.size.y))
		c.draw_rect(seg, Color("#2a0f0c"))
		var x := seg.position.x - r.size.y
		while x < seg.end.x:
			var p := Vector2(x, seg.end.y)
			var q := Vector2(x + r.size.y, seg.position.y)
			if p.x < seg.position.x: p += (q - p) * (seg.position.x - p.x) / (q.x - p.x)
			if q.x > seg.end.x: q = p + (q - p) * (seg.end.x - p.x) / maxf(0.01, q.x - p.x)
			if q.x > p.x: c.draw_line(p, q, UI.SUN, 2.5, true)
			x += 8
		mark = seg.position.x
	if show_num:
		var s := "%d / %d" % [hp, mx]
		var fs := int(clampf(r.size.y * 1.05, 18, maxf(30.0, UI.dz(30))))
		var w := UI.heavy.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		var p := Vector2(r.get_center().x - w / 2, r.get_center().y + fs * 0.33)
		if mark > 0.0 and mark > p.x - 12 and mark < p.x + w + 12:  # the line stops above and below the digits
			c.draw_line(Vector2(mark, r.position.y - 6), Vector2(mark, r.position.y + 3), UI.BONE, 3)
			c.draw_line(Vector2(mark, r.end.y - 3), Vector2(mark, r.end.y + 6), UI.BONE, 3)
			mark = -1.0
		c.draw_string_outline(UI.heavy, p, s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 9, UI.INK)
		c.draw_string(UI.heavy, p, s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, UI.BONE)
	if mark > 0.0: c.draw_line(Vector2(mark, r.position.y - 4), Vector2(mark, r.end.y + 4), UI.BONE, 3)
