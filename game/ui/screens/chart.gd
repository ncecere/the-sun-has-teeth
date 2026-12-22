extends Screen
## The engraved chart. Look anywhere, pin a route, travel only after confirming.
const NAME := {"normal": "Fight", "elite": "Elite", "boss": "Boss", "shop": "Merchant", "refuge": "Refuge", "story": "Story", "hoard": "Hoard", "ambush": "Ambush"}
var nodes := {}
var pins: Array = []
var sel := -1
var paper: Paper
var info: PanelContainer
var boss_box: PanelContainer
var token: Token
var moving := false
func _ready() -> void:
	var r := run()
	backdrop(DB.REGIONS[r.region()].chart, 0.0)
	Sound.music(r.region(), "road")
	pins = r.s.get("pins", [])
	paper = Paper.new()
	paper.host = self
	add_child(UI.full(paper))
	for n in r.s.map:
		var b := Node_.new()
		b.host = self
		b.n = n
		add_child(b)
		nodes[int(n.id)] = b
	token = Token.new()
	token.tex = Art.actor(DB.HEROES[r.s.hero].art + "_idle")
	if r.s.get("friend", null) != null: token.mate = Art.actor(r.s.friend.id)
	add_child(token)
	info = UI.panel({"pad": [26, 18], "edge": UI.SUN})
	add_child(info)
	var h := vitals()
	h.name = "Vitals"
	var reg: Dictionary = DB.REGIONS[r.region()]
	var bn := UI.img(Art.ui("banner"), 700, 128, TextureRect.STRETCH_SCALE)
	bn.name = "Cloth"
	add_child(bn)
	var t := UI.outline(UI.title(UI.T(reg.name), 44, UI.BONE), 12)
	add_child(t)
	t.name = "Head"
	var l := UI.panel({"pad": [18, 3], "edge": Color("#5a2413"), "fill": Color("#f6dfae")})
	l.add_child(UI.label(UI.T(reg.line), 24, Color("#4a1c0e"), UI.ital))
	add_child(l)
	l.name = "Line"
	_secret()
	back_cb = func(): Pause.open()
	select(_reach()[0].id if not _reach().is_empty() else -1, false)
	layout()
	if r.s.last_text != "":
		App.main.toast(r.s.last_text)
		r.s.last_text = ""
	if args.get("fresh", false) and r.s.path.is_empty(): _arrive_banner(reg)
	if r.s.pick != null: Picks.run_pick.call_deferred(func(): App.main.go("chart"))
func _reach() -> Array: return run().next_nodes()
func pos_of(n: Dictionary) -> Vector2:
	var w := minf(size.x, size.y * 1.9)
	var x := size.x * 0.5 + (float(n.stop) / 8.0 - 0.485) * w * 0.775
	var y = size.y * 0.485 + n.y * size.y * 0.0112
	return Vector2(x, y) + Vector2(sin(n.wob * 1.7) * 14, cos(n.wob * 2.3) * 13)
func layout() -> void:
	for id in nodes: nodes[id].position = pos_of(nodes[id].n) - nodes[id].size / 2
	var hd: Control = get_node("Head")
	# The cloth hangs between the teeth and the buttons, and your relics hang beside it, never behind.
	var bar := get_node("Vitals")
	var most: float = 2.0 * (size.x / 2 - 584 - bar._more())
	var fs := UI.fs(44)
	hd.add_theme_font_size_override("font_size", fs)
	while fs > 30 and hd.get_combined_minimum_size().x > most - 130:
		fs -= 1
		hd.add_theme_font_size_override("font_size", fs)
	var hm := hd.get_combined_minimum_size()
	var cl: Control = get_node("Cloth")
	cl.custom_minimum_size = Vector2.ZERO  # it was made 700 wide, and would not go narrower
	cl.size = Vector2(minf(hm.x + 170, most), 96)
	bar.relics.position = Vector2(size.x * 0.5 + cl.size.x / 2 + 10, 22)
	bar.relics.size = Vector2(maxf(120.0, bar.menu_b.get_parent().position.x - bar.relics.position.x - 16), 60)
	bar.fit()
	cl.position = Vector2(size.x * 0.5 - cl.size.x / 2, 8)
	hd.position = Vector2(size.x * 0.5 - hm.x / 2, 8 + 48 - hm.y / 2)
	var l: Control = get_node("Line")
	l.position = Vector2(size.x * 0.5 - l.get_combined_minimum_size().x / 2, 106)
	info.reset_size()
	info.position = Vector2(_clear_x(), size.y - info.size.y - 26)
	if is_instance_valid(App.main) and "toasts" in App.main: App.main.toasts.offset_bottom = -info.size.y - 40  # notices stand on the panel, not over it
	if not moving:
		token.position = _at()
		token._side = Vector2(-66, 34) if run().s.at >= 0 else Vector2(0, 34)
	paper.queue_redraw()
## The panel sits in the middle, unless that would hide stops and one side would hide fewer.
func _clear_x() -> float:
	var ahead: Dictionary = run().ahead()
	var best := size.x * 0.5 - info.size.x / 2
	var least := INF
	for x in [best, size.x - info.size.x - 40.0, 40.0]:
		var r := Rect2(x, size.y - info.size.y - 26, info.size.x, info.size.y)
		var hides := 0.0
		for id in nodes:
			var q := Rect2(nodes[id].position, nodes[id].size + Vector2(0, 26))
			if r.intersects(q): hides += 1000 if id == sel else (10 if ahead.has(id) else 1) + r.intersection(q).size.y / 100.0
		if hides < least - 0.01:
			least = hides
			best = x
	return best
func _at() -> Vector2:
	var r := run()
	return pos_of(r.s.map[r.s.at]) if r.s.at >= 0 else pos_of(r.s.map[0]) - Vector2(size.x * 0.062, 0)
func _arrive_banner(_reg: Dictionary) -> void:
	Sound.sfx("travel")
	if App.still() or App.t(1) == 0: return
	# The cloth with the region's name drops in and settles, and the stops are inked in from the near shore. Nothing covers the map.
	for x in ["Cloth", "Head", "Line"]:
		var c: Control = get_node(x)
		var y := c.position.y
		c.position.y = y - 190
		var t := c.create_tween()
		t.tween_interval(0.1 if x != "Line" else 0.3)
		t.tween_property(c, "position:y", y, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	for id in nodes:
		var b: Control = nodes[id]
		b.pivot_offset = b.size / 2
		b.scale = Vector2.ZERO
		var t := b.create_tween()
		t.tween_interval(0.12 + 0.055 * float(b.n.stop))
		t.tween_property(b, "scale", Vector2.ONE, 0.28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
func _secret() -> void:
	if not run().s.secret: return
	var p := UI.panel({"pad": [18, 10], "edge": UI.SUN})
	var h := UI.hbox(8, [UI.label(UI.T("Way into the sun"), 23, UI.SUN, UI.heavy)])
	for k in ["F", "S", "T"]:
		var i := Glyph.icon(k, 15)
		i.modulate = Color.WHITE if run().s.stolen[k] > 0 else Color(1, 1, 1, 0.38)
		h.add_child(i)
	App.tip(p, UI.T("Steal at least one Fang, one Shell and one Star this voyage, then beat the third boss."))
	p.add_child(h)
	add_child(p)
	p.position = Vector2(30, 112)
func select(id: int, sound: bool = true) -> void:
	if moving: return
	sel = id
	if sound: Sound.sfx("raise")
	for k in nodes: nodes[k].queue_redraw()
	UI.clear(info)
	if id < 0: return
	var n: Dictionary = run().s.map[id]
	var can := false
	for x in _reach(): if x.id == id: can = true
	var row := UI.hbox(26)
	var v := UI.vbox(4)
	v.custom_minimum_size.x = 760
	v.add_child(UI.title("%d. %s" % [n.stop + 1, UI.T(NAME[n.kind])], 40, UI.SUN))
	match n.kind:
		"normal", "elite", "boss":
			for f in n.foes:
				var d: Dictionary = DB.enemies[f]
				var hp: int = run().foe_setup(n.foes, n.kind)[n.foes.find(f)].hp
				v.add_child(UI.rich("[b]%s[/b]  %d HP%s" % [UI.T(d.name), hp, ".  " + UI.mark(UI.T(d.rule)) if d.rule != "" else ""], 25, 760))
			var bd := DB.bond(n.foes)
			if bd != "": v.add_child(UI.rich(UI.mark(UI.T(DB.BONDS[bd]), "#ffc55e"), 25, 760))
			var g: Array = run().gold_range(n.kind, "", n.foes.size())
			var some := UI.T("%d to %d gold") % g if g[0] != g[1] else UI.T("%d gold") % g[0]
			var ex: int = run().stat("elite_extra")
			v.add_child(UI.label({"normal": UI.T("Pays %s and a card.") % some if n.foes.size() < 3 else UI.T("Three at once, the hardest ordinary fight there is. Pays %s and a card.") % some, "elite": UI.T("Pays %s, a better card and %d of %d relics.") % [some, 1 + ex, 2 + ex], "boss": UI.T("Pays %s and offers a bargain.") % some if run().s.region_i < 2 and not run().s.demo else UI.T("The last fight of this voyage. Beat it and you can go home.") if run().s.demo else (UI.T("Beat it and you can go home, or, with a stolen move of every suit, further in.") if run().s.secret else UI.T("Beat it and you can go home."))}[n.kind], 24, UI.DIM))
		"ambush": v.add_child(UI.label(UI.T("Two or three of them, and you will not see who until you are in it. Pays %d to %d gold, and a better card.") % run().gold_range("normal", "ambush"), 26, UI.BONE, null, {"wrap": 760}))
		"hoard": v.add_child(UI.label(UI.T("Treasure in the open. Take one of two relics for a lit tooth or 9 HP. Each region leaves something else beside them."), 26, UI.BONE, null, {"wrap": 760}))
		"shop": v.add_child(UI.label(UI.T("Five cards, two relics, one upgrade and card removal."), 26))
		"refuge": v.add_child(UI.label(UI.T("Heal %d HP, upgrade a card, or cool the sun's Hunger.") % run().rest_amount(), 26))
		"story": v.add_child(UI.label(UI.T("Something happens. You can always walk on.") + (" " + UI.T("There is also somewhere to sit and heal a little.") if n.stop == 7 else ""), 26, UI.BONE, null, {"wrap": 760}))
	row.add_child(v)
	var b := UI.vbox(10)
	b.alignment = BoxContainer.ALIGNMENT_CENTER
	if can:
		var g := UI.button(UI.T("Travel"), func(): travel(id), {"hot": true, "size": 32, "w": 230})
		g.name = "Go"
		b.add_child(g)
	elif run().s.path.has(id) or run().s.path.has(float(id)): b.add_child(UI.label(UI.T("Already visited"), 25, UI.DIM))
	elif not run().ahead().has(id): b.add_child(UI.label(UI.T("Out of reach now"), 25, UI.DIM))
	else: b.add_child(UI.button(UI.T("Unpin") if pins.has(id) else UI.T("Pin this stop"), func(): pin(id), {"w": 230}))
	if n.kind in ["normal", "elite", "boss"]: b.add_child(UI.button(UI.T("Study"), func(): Piles.enemy_card(n.foes[0], null, -1, run().foe_setup(n.foes, n.kind)), {"w": 230, "size": 24}))
	row.add_child(b)
	info.add_child(row)
	layout.call_deferred()
	_link.call_deferred(id)
## Down from any stop goes to its Travel button. Up from the button comes back to the stop.
func _link(id: int) -> void:
	if not nodes.has(id): return
	var f: Control = null
	for c in info.find_children("*", "Button", true, false):
		if f == null: f = c
		c.focus_neighbor_top = c.get_path_to(nodes[id])
	if f != null: nodes[id].focus_neighbor_bottom = nodes[id].get_path_to(f)
	if get_viewport().gui_get_focus_owner() == null: nodes[id].grab_focus()
func pin(id: int) -> void:
	if pins.has(id): pins.erase(id)
	else:
		for p in pins.duplicate(): if run().s.map[p].stop == run().s.map[id].stop: pins.erase(p)
		pins.append(id)
	run().s["pins"] = pins
	App.save_run()
	select(id)
	paper.queue_redraw()
func travel(id: int) -> void:
	if moving: return
	moving = true
	var from := token.position
	var to := pos_of(run().s.map[id])
	Sound.sfx("travel")
	if App.t(1) > 0 and not App.still():
		var t := create_tween()
		t.tween_method(func(u: float): token.position = from.lerp(to, u) - Vector2(0, absf(sin(u * PI * 3)) * 16), 0.0, 1.0, App.t(0.5)).set_trans(Tween.TRANS_SINE)
		await t.finished
	var stop: int = run().s.map[id].stop
	for p in pins.duplicate(): if run().s.map[p].stop <= stop: pins.erase(p)
	var e := App.act({"t": "travel", "node": id})
	if e != "":
		moving = false
		App.main.say(e)
		return
	App.main.resume({"fresh": true})
func first_focus() -> Control:
	var g = info.find_child("Go", true, false)
	if g != null: return g
	var r := _reach()
	return nodes[int(r[0].id)] if not r.is_empty() else null
func _unhandled_input(e: InputEvent) -> void:
	super(e)
	if e.is_action_pressed("piles"): Piles.deck(run())

class Paper extends Control:
	var host
	func _ready() -> void: mouse_filter = Control.MOUSE_FILTER_IGNORE
	func _draw() -> void:
		var r: Run = App.run
		var by := {}
		for n in r.s.map:
			if not by.has(n.stop): by[n.stop] = []
			by[n.stop].append(n)
		var live := r.ahead()
		for i in 8:
			for a in by[i]:
				for b in by[i + 1]:
					if not a.to.has(b.id): continue
					var walked: bool = r.s.path.has(a.id) and r.s.path.has(b.id)
					var pinned: bool = host.pins.has(b.id) and (host.pins.has(a.id) or r.s.at == a.id)
					_route(host.pos_of(a), host.pos_of(b), walked, pinned, not walked and a.id != r.s.at and not live.has(a.id))
		var st: Vector2 = host.pos_of(r.s.map[0]) - Vector2(size.x * 0.062, 0)
		_route(st, host.pos_of(r.s.map[0]), not r.s.path.is_empty(), false, false)
	func _route(a: Vector2, b: Vector2, walked: bool, pinned: bool, past: bool) -> void:
		var d := (b - a).normalized()
		a += d * 50
		b -= d * 50
		var n := int(a.distance_to(b) / (13 if walked else 17))
		for i in n:
			var p := a.lerp(b, (i + 0.5) / n) + d.orthogonal() * sin(PI * (i + 0.5) / n) * 7
			if walked:
				draw_circle(p, 5, Color("#3a160c"))
				draw_circle(p + Vector2(1, 1), 2.4, Color("#ffe9c2"))
			elif pinned: draw_line(p - d * 6, p + d * 6, UI.RED, 6, true)
			elif App.run.region() in ["under", "sun"]:  # dark charts take pale thread
				if not past: draw_line(p - d * 6, p + d * 6, Color(UI.INK, 0.85), 7, true)
				draw_line(p - d * 4.5, p + d * 4.5, Color(UI.BONE, 0.25 if past else 0.9), 3.5, true)
			else: draw_line(p - d * 4.5, p + d * 4.5, Color(0.16, 0.12, 0.09, 0.22 if past else 0.75), 3.5, true)

class Token extends Control:
	var tex: Texture2D
	var mate: Texture2D  ## whoever is walking along
	var _side := Vector2(-66, 34)  ## beside the stop, clear of its picture and its name
	var clock := 0.0
	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		z_index = 8
		texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	func _process(dt: float) -> void:
		if App.still(): return
		clock += dt
		queue_redraw()
	func _draw() -> void:
		if tex == null: return
		var h := 112.0
		var w := h * tex.get_width() / tex.get_height()
		draw_set_transform(_side + Vector2(0, -2), 0, Vector2(1, 0.3))
		draw_circle(Vector2.ZERO, 30, Color(0.1, 0.05, 0.02, 0.45))
		if mate != null:
			var hop := absf(sin(clock * 2.6)) * 7.0
			var mw := 66.0 * mate.get_width() / mate.get_height()
			draw_set_transform(_side + Vector2(-52, 2), 0, Vector2(1, 0.3))
			draw_circle(Vector2.ZERO, 20, Color(0.1, 0.05, 0.02, 0.4))
			draw_set_transform(_side + Vector2(-52, 4 - hop), sin(clock * 2.6) * 0.06)
			draw_texture_rect(mate, Rect2(-mw / 2, -66, mw, 66), false)
		var br := sin(clock * 2.0) * 0.015
		draw_set_transform(_side, sin(clock * 1.3) * 0.02, Vector2(1 - br, 1 + br))
		draw_texture_rect(tex, Rect2(-w * 0.45, -h, w, h), false)
		draw_set_transform(Vector2.ZERO)

class Node_ extends Control:
	var host
	var n: Dictionary
	var hot := false
	var clock := randf() * 9
	func _init() -> void:
		size = Vector2(104, 104)
		focus_mode = Control.FOCUS_ALL
		texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	func _ready() -> void:
		mouse_entered.connect(func(): _h(true))
		mouse_exited.connect(func(): _h(false))
		focus_entered.connect(func():
			_h(true)
			if App.pad or not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT): host.select(n.id, false))
		focus_exited.connect(func(): _h(false))
	func _h(v: bool) -> void:
		hot = v
		if v: Sound.sfx("hover")
		queue_redraw()
	func _process(dt: float) -> void:
		clock += dt
		queue_redraw()
	func _gui_input(e: InputEvent) -> void:
		if (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT) or e.is_action_pressed("ui_accept"):
			accept_event()
			var can := false
			for x in host._reach(): if x.id == n.id: can = true
			# One click looks. Leaving takes a second click close behind it, a key, or the Travel button.
			if host.sel == n.id and can and (e is not InputEventMouseButton or e.double_click): host.travel(n.id)
			elif host.sel == n.id and can: pass
			elif host.sel == n.id: host.pin(n.id)
			else: host.select(n.id)
	func _draw() -> void:
		var r: Run = App.run
		var can := false
		for x in r.next_nodes(): if x.id == n.id: can = true
		var been: bool = r.s.path.has(n.id)
		var c := size / 2
		var base := 44.0 if n.kind != "boss" else 58.0
		var z := 1.0 + (0.14 if hot or host.sel == n.id else 0.0) + (0.045 * sin(clock * 3.4) if can and not App.still() else 0.0)
		if can:
			for i in 3: draw_circle(c, (base + 16 - i * 5) * z, Color(UI.SUN, 0.24 + 0.1 * sin(clock * 3.4)))
			draw_arc(c, (base + 6) * z, 0, TAU, 40, UI.RED, 5, true)
		if host.sel == n.id: draw_arc(c, (base + 11) * z, 0, TAU, 40, UI.INK, 4, true)
		var t := Art.ui("node_" + n.kind)
		var gone: bool = not can and not been and not r.ahead().has(n.id)
		var col := Color(1, 1, 1) if can or n.kind == "boss" else (Color(0.62, 0.56, 0.5, 0.75) if been else Color(0.6, 0.55, 0.5, 0.45) if gone else Color(0.9, 0.87, 0.82))
		if t != null: draw_texture_rect(t, Rect2(c - Vector2(base, base) * z, Vector2(base, base) * 2 * z), false, col)
		if been:
			draw_line(c + Vector2(-22, -22), c + Vector2(22, 22), Color("#5a1a0c"), 7, true)
			draw_line(c + Vector2(22, -22), c + Vector2(-22, 22), Color("#5a1a0c"), 7, true)
		if host.pins.has(n.id):
			draw_line(c + Vector2(26, -20), c + Vector2(34, -52), UI.INK, 4, true)
			draw_circle(c + Vector2(35, -56), 11, UI.INK)
			draw_circle(c + Vector2(35, -56), 8.5, UI.RED)
		if not gone or hot:
			var big: bool = hot or host.sel == n.id or can
			var lf := (24 if big else 19) * minf(1.18, UI.fs(100) / float(UI.dz(100)))  # and dz() below takes it the rest of the way
			var s: String = UI.T(host.NAME[n.kind]) + (" ×%d" % n.foes.size() if n.kind == "normal" and n.foes.size() > 1 else "")
			var w := UI.heavy.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, UI.dz(lf)).x
			draw_colored_polygon(PackedVector2Array([Vector2(c.x - w / 2 - 10, c.y + base * z + 8), Vector2(c.x + w / 2 + 8, c.y + base * z + 6), Vector2(c.x + w / 2 + 11, c.y + base * z + 33), Vector2(c.x - w / 2 - 8, c.y + base * z + 35)]), Color(Color("#f6dfae"), 0.92))
			draw_string_outline(UI.heavy, Vector2(c.x - w / 2, c.y + base * z + 27), s, HORIZONTAL_ALIGNMENT_LEFT, -1, UI.dz(lf), 7, Color("#f6dfae"))
			draw_string(UI.heavy, Vector2(c.x - w / 2, c.y + base * z + 27), s, HORIZONTAL_ALIGNMENT_LEFT, -1, UI.dz(lf), UI.INK)
