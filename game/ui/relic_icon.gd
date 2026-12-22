class_name RelicIcon
extends Control
var id := ""
var n := 0
var pop := 0.0
static func make(id_: String, s: float = 56, n_: int = 0) -> RelicIcon:
	var r := RelicIcon.new()
	r.id = id_
	r.n = n_
	r.custom_minimum_size = Vector2(s, s)
	r.size = Vector2(s, s)
	r.focus_mode = Control.FOCUS_ALL
	App.tip(r, func():
		var d: Dictionary = DB.relics[r.id]
		return "[b][color=#f7ac39]%s[/color][/b]\n%s%s" % [d.name, UI.mark(UI.T(d.text)), ("\n[color=#b9aa86]" + UI.T("Triggered %d times this voyage.") % r.n + "[/color]") if r.n > 0 else ("\n[color=#b9aa86]" + UI.T("Walks with you. Fights left: %d") % App.run.s.friend.left + "[/color]" if d.tier == "friend" and App.run != null and App.run.s.get("friend", null) != null else "")])
	r.mouse_filter = Control.MOUSE_FILTER_STOP
	return r
func ping() -> void:
	pop = 1.0
	n += 1
func _process(dt: float) -> void:
	if pop > 0:
		pop = maxf(0, pop - dt * 2.2)
		queue_redraw()
func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	focus_entered.connect(queue_redraw)
	focus_exited.connect(queue_redraw)
func _draw() -> void:
	var c := size / 2
	var z := 1.0 + pop * 0.55
	if pop > 0: draw_circle(c, size.x * 0.75 * z, Color(UI.SUN, pop * 0.45))
	if has_focus(): draw_arc(c, size.x * 0.56, 0, TAU, 30, UI.SUN, 4, true)
	var t := Art.relic(id)
	if t != null: draw_texture_rect(t, Rect2(c - size / 2 * z, size * z), false)
	else: draw_circle(c, size.x * 0.4, UI.SUN)
