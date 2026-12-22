extends Screen
func _ready() -> void:
	backdrop("title", 0.55)
	build()
func build() -> void:
	for c in get_children(): if c is not StageView: c.queue_free()
	var v := UI.vbox(26, [UI.title(UI.T("Three logbooks"), 70, UI.SUN, {"center": true})])
	var row := UI.hbox(34)
	for i in [1, 2, 3]: row.add_child(_slot(i))
	v.add_child(row)
	var c := CenterContainer.new()
	c.add_child(v)
	add_child(UI.full(c))
	back_button(func(): App.main.go("title"))
	App.main.focus_first.call_deferred()
func _slot(i: int) -> Control:
	var d: Dictionary = App.peek(i)
	var pr: Dictionary = App.fresh_profile()
	pr.merge(d.profile, true)
	var cur: bool = i == int(App.settings.slot)
	var sea: bool = d.state != "empty" and not d.run.is_empty() and d.run.get("phase", "over") != "over"
	var bk := Cover.new()
	bk.hue = [Color("#8f2d1c"), Color("#17555c"), Color("#8a5a17")][i - 1]
	bk.cur = cur
	bk.sea = sea
	bk.blank = d.state == "empty"
	bk.custom_minimum_size = Vector2(440, 520)
	var v := UI.vbox(8)
	v.position = Vector2(78, 34)
	v.custom_minimum_size = Vector2(326, 452)
	v.size = v.custom_minimum_size
	bk.add_child(v)
	var ti := UI.title(UI.T("Logbook %d") % i, 46, Color("#ffdf9c"), {"center": true})
	UI.outline(ti, 8)
	v.add_child(ti)
	# five places on the cover; a face is pasted in for everyone who has come home
	var faces := UI.hbox(-27)
	faces.alignment = BoxContainer.ALIGNMENT_CENTER
	for id in DB.HERO_ORDER:
		var im := UI.img(Art.actor(DB.HEROES[id].art + "_idle"), 84, 118)
		var met: bool = pr.unlocked.has(id) and d.state != "empty"
		im.modulate = Color.WHITE if pr.wins.has(id) else (Color(0.42, 0.36, 0.33) if met else Color(0.0, 0.0, 0.0, 0.38))
		App.tip(im, "%s. %s" % [DB.HEROES[id].name if met else "?", UI.T("Home.") if pr.wins.has(id) else (UI.T("Still at sea.") if met else UI.T("Not met yet."))])
		faces.add_child(im)
	v.add_child(faces)
	var note := UI.vbox(3)
	note.custom_minimum_size.y = 128
	if d.state == "empty": note.add_child(UI.label(UI.T("Blank pages."), 28, Color("#ffe4b1"), UI.ital, {"center": true}))
	elif d.state == "broken": note.add_child(UI.label(UI.T("Water damage. This logbook cannot be read and has no backup."), 24, UI.BONE, null, {"wrap": 320}))
	else:
		if d.state == "recovered": note.add_child(UI.label(UI.T("Damaged. The last good copy will be used."), 22, UI.SUN, null, {"wrap": 320}))
		note.add_child(UI.label(UI.T("%d voyages begun, %d finished") % [pr.attempts, _sum(pr.wins)], 24, UI.BONE, UI.bold))
		note.add_child(UI.label(UI.T("%d of %d achievements") % [pr.ach.size(), Meta.ACH.size()], 24, UI.BONE, UI.bold))
		if sea: note.add_child(UI.label(UI.T("At sea: %s, %s, stop %d") % [DB.HEROES[d.run.hero].name, DB.REGIONS[d.run.regions[mini(d.run.region_i, d.run.regions.size() - 1)]].name, d.run.path.size()], 23, UI.SUN, UI.bold, {"wrap": 320}))
		elif pr.made > 0: note.add_child(UI.label(UI.T("Begun %s") % Time.get_date_string_from_unix_time(int(pr.made)), 22, UI.BONE))
	v.add_child(note)
	v.add_child(UI.spacer())
	v.add_child(UI.button(UI.T("Open"), func():
		App.load_slot(i)
		App.save_settings()
		if App.save_note != "": App.toast.emit(App.save_note, null)
		App.main.go("hub" if d.state != "empty" else "title"), {"hot": cur}))
	if cur and not App.demo_logbook().is_empty():
		v.add_child(UI.button(UI.T("Bring demo logbook"), func(): preload("res://game/ui/screens/title.gd").bring(), {"size": 24}))
	if d.state != "empty":
		v.add_child(UI.button(UI.T("Erase"), func(): _erase(i), {"danger": true, "size": 24}))
	for b in v.find_children("*", "Button", true, false):
		b.mouse_entered.connect(func(): bk.up = 1.0)
		b.mouse_exited.connect(func(): bk.up = 0.0)
		b.focus_entered.connect(func(): bk.up = 1.0)
		b.focus_exited.connect(func(): bk.up = 0.0)
	return bk
## A cloth-bound book: page edges, a stitched spine, a bitten sun pressed into the cover, a ribbon when somebody is at sea.
class Cover extends Control:
	var hue := Color.WHITE
	var cur := false
	var sea := false
	var blank := false
	var up := 0.0
	var lift := 0.0
	var clock := randf() * 5
	func _ready() -> void: mouse_filter = Control.MOUSE_FILTER_PASS
	func _process(dt: float) -> void:
		clock += dt
		lift = move_toward(lift, up, dt * 6.0) if not App.still() else up
		pivot_offset = Vector2(size.x / 2, size.y)
		rotation = -0.014 * lift
		scale = Vector2.ONE * (1.0 + 0.018 * lift)
		queue_redraw()
	func _draw() -> void:
		var r := Rect2(Vector2(10, 0), size - Vector2(28, 14))
		draw_colored_polygon(CutBox.outline(Rect2(r.position + Vector2(10, 20), r.size), 4, 10), Color(0, 0, 0, 0.45))
		# pages
		var pg := Rect2(r.position + Vector2(20, 10), r.size + Vector2(-8, 0))
		draw_colored_polygon(CutBox.outline(pg, 3, 6), Color("#ecd4a0"))
		for i in 5: draw_line(Vector2(pg.end.x - 2 - i * 2.4, pg.position.y + 16), Vector2(pg.end.x - 2 - i * 2.4, pg.end.y - 8), Color("#9b7a4a", 0.7), 1.0, true)
		for i in 4: draw_line(Vector2(pg.position.x + 16, pg.end.y - 2 - i * 2.4), Vector2(pg.end.x - 12, pg.end.y - 2 - i * 2.4), Color("#9b7a4a", 0.7), 1.0, true)
		if sea: # the ribbon hangs out and moves with the draught
			var pts := PackedVector2Array()
			for i in 9: pts.append(Vector2(r.end.x - 74 + sin(clock * 1.6 + i * 0.7) * i * (0.9 if not App.still() else 0.0), r.end.y - 6 + i * 9))
			draw_polyline(pts, UI.INK, 23, true)
			draw_polyline(pts, UI.RED, 17, true)
		var c := CutBox.outline(r, 4, 12)
		draw_colored_polygon(c, hue)
		# worn cloth
		for i in 26:
			var y := r.position.y + 14 + i * (r.size.y - 26) / 26.0
			draw_line(Vector2(r.position.x + 62, y), Vector2(r.end.x - 12, y + sin(i * 2.1) * 3), Color(0, 0, 0, 0.055), 5, true)
		var sun := Art.ui("sun_bite")
		if sun != null: draw_texture_rect(sun, Rect2(r.get_center() + Vector2(-112, 36), Vector2(280, 280)), false, Color(1, 0.75, 0.36, 0.13))
		# spine
		draw_rect(Rect2(r.position + Vector2(3, 6), Vector2(46, r.size.y - 12)), hue.darkened(0.42))
		draw_line(r.position + Vector2(50, 6), Vector2(r.position.x + 50, r.end.y - 6), UI.INK, 3, true)
		for i in 9:
			var y := r.position.y + 34 + i * (r.size.y - 68) / 8.0
			draw_line(Vector2(r.position.x + 12, y - 8), Vector2(r.position.x + 40, y + 8), UI.INK, 8, true)
			draw_line(Vector2(r.position.x + 12, y - 8), Vector2(r.position.x + 40, y + 8), Color("#e8c98a"), 4.5, true)
		# corners and tooling
		for q in [[Vector2(r.end.x, r.position.y), Vector2(-46, 0), Vector2(0, 46)], [r.end, Vector2(-46, 0), Vector2(0, -46)]]:
			draw_colored_polygon(PackedVector2Array([q[0], q[0] + q[1], q[0] + q[2]]), Color("#d79a3a"))
			draw_line(q[0] + q[1], q[0] + q[2], UI.INK, 3, true)
		var k := CutBox.outline(Rect2(r.position + Vector2(62, 14), r.size - Vector2(76, 28)), 2, 14)
		k.append(k[0])
		draw_polyline(k, Color("#f0c16c", 0.85), 2.2, true)
		c.append(c[0])
		draw_polyline(c, UI.SUN if cur or lift > 0.1 else UI.INK, 5.0 if cur else 3.5, true)
func _sum(w: Dictionary) -> int:
	var n := 0
	for k in w: n += int(w[k])
	return n
## Two separate steps, so nobody loses a logbook to one stray click.
func _erase(i: int) -> void:
	App.main.ask(UI.T("Erase logbook %d?") % i, UI.T("Everything in it goes: progress, unlocks and any voyage at sea."), UI.T("Continue"), func():
		var p := UI.panel()
		var v := UI.vbox(16, [UI.title(UI.T("Type ERASE to confirm"), 44, UI.REDTEXT)])
		var e := LineEdit.new()
		e.custom_minimum_size.x = 500
		v.add_child(e)
		var b := UI.button(UI.T("Erase logbook %d") % i, func():
			App.erase_slot(i)
			App.main.close_modal()
			build(), {"danger": true})
		b.disabled = true
		e.text_changed.connect(func(t): b.disabled = t.strip_edges().to_upper() != "ERASE")
		var row := UI.hbox(14, [UI.button(UI.T("Keep it"), App.main.close_modal), b])
		if App.pad:
			var h := UI.button(UI.T("Hold to confirm on controller"), func(): e.text = "ERASE"; b.disabled = false)
			row.add_child(h)
		v.add_child(row)
		p.add_child(v)
		App.main.open_modal(p), UI.T("Keep it"), true)
