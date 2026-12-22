extends Screen
var g: GridContainer
var sc: ScrollContainer
func _ready() -> void:
	backdrop("hub", 0.72)
	Sound.music("island", "calm")
	var p: Dictionary = App.profile
	var t := UI.title(UI.T("Achievements"), 60, UI.SUN)
	add_child(t)
	t.position = Vector2(48, 20)
	var n := UI.label(UI.T("%d of %d") % [p.ach.size(), Meta.ACH.size()], 32, UI.BONE, UI.heavy)
	add_child(n)
	n.position = Vector2(420, 44)
	g = UI.grid(maxi(2, int((size.x - 90) / 450)), 14)
	for id in Meta.ACH:
		var a: Array = Meta.ACH[id]
		var on: bool = p.ach.has(id)
		var b := UI.button("", func(): App.main.say(UI.T("Earned %s.") % Time.get_date_string_from_unix_time(int(p.ach[id])) if on else UI.T(a[1])))
		b.custom_minimum_size = Vector2(430, 116)
		var im := UI.img(Art.tex("marks/%s.webp" % id), 92, 92)
		im.position = Vector2(14, 14)
		im.modulate = Color.WHITE if on else Color(0.3, 0.42, 0.44)
		b.add_child(im)
		var v := UI.vbox(0, [UI.label(UI.T(a[0]), 27, UI.SUN if on else UI.BONE, UI.heavy), UI.label(UI.T(a[1]), 23, UI.BONE if on else UI.DIM, null, {"wrap": 304})])
		v.position = Vector2(114, 12)
		v.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v.add_theme_constant_override("separation", -2)
		b.add_child(v)
		g.add_child(b)
	var m := MarginContainer.new()
	for x in ["left", "right", "top", "bottom"]: m.add_theme_constant_override("margin_" + x, 12)
	m.add_child(g)
	sc = UI.scroll(m)
	add_child(sc)
	back_button(func(): App.main.go("hub"))
	layout()
func layout() -> void:
	g.columns = maxi(2, int((size.x - 90) / 450))
	sc.position = Vector2(36, 112)
	sc.size = Vector2(size.x - 72, size.y - 230)
