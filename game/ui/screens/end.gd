extends Screen
## Every way a voyage can stop: beaten, home, inside the sun, abandoned, or the end of the demo.
var r: Run
var res := ""
var pic: StageView
var body: Control
var page := 0
var pages: Array = []
var fx: Fx
var data: Dictionary
var chosen := ""
var typing: Tween
var lab: Label
var asks: Array = []  ## the last choice waits until its question has been read out
func _ready() -> void:
	r = App.run
	if r == null:
		App.main.go.call_deferred("hub")
		return
	res = r.s.result
	data = DB.read_json("res://game/content/endings.json")
	back_cb = func(): if page < pages.size(): _skip() else: _leave("hub")
	match res:
		"win", "secret_loss": pages = [data[r.s.hero]]
		"secret": pages = [data.sun_question]
	fx = Fx.new()
	fx.z_index = 4
	body = Control.new()
	add_child(UI.full(body))
	add_child(fx)
	if pages.is_empty(): _summary()
	else: _tell()
func layout() -> void:
	var c: Control = body.get_node_or_null("Card")
	if c == null: return
	if c.size != c.get_combined_minimum_size(): c.reset_size()
	if c.has_meta("low"): c.position = Vector2(size.x / 2 - c.size.x / 2, size.y - c.size.y - 46)
	else: c.position = ((size - c.size) / 2).max(Vector2(20, 20))
func _scene(name: String, dim: float = 0.0) -> void:
	if pic != null: pic.queue_free()
	pic = backdrop(name, dim)
	move_child(pic, 0)

# ---------------------------------------------------------------- telling
func _tell() -> void:
	var d: Dictionary = pages[page]
	_scene(d.art)
	Sound.music("title" if chosen == "" and res != "secret" else "sun", "hush" if res == "secret" and chosen == "" else "calm")
	UI.clear(body)
	var p := UI.panel({"edge": UI.SUN, "pad": [44, 28], "fill": Color(UI.INK, 0.93)})
	p.name = "Card"
	p.set_meta("low", true)
	var v := UI.vbox(14)
	v.custom_minimum_size.x = minf(1180, size.x - 160)
	v.add_child(UI.title(UI.T(d.title), 56, UI.SUN))
	lab = UI.label("\n".join(d.text.map(func(x): return UI.T(x))), 29, UI.BONE, null, {"wrap": minf(1180, size.x - 160)})
	v.add_child(lab)
	var row := UI.hbox(16)
	row.alignment = BoxContainer.ALIGNMENT_END
	asks = []
	if d == data.sun_question:
		for k in ["names", "island"]:
			var o: Dictionary = data[k]
			var b := UI.button(UI.T(o.label), func(): _choose(k), {"hot": true, "size": 30})
			var bx := UI.vbox(6, [b, UI.label(UI.T(o.cost), 23, UI.DIM, null, {"wrap": 480, "center": true})])
			row.add_child(bx)
			asks.append(b)
		row.alignment = BoxContainer.ALIGNMENT_CENTER
	else: row.add_child(UI.button(UI.T("Go on"), _next, {"hot": true, "w": 220}))
	v.add_child(row)
	p.add_child(v)
	body.add_child(p)
	p.resized.connect(layout)
	layout.call_deferred()
	if typing != null: typing.kill()
	if App.t(1) > 0 and not App.still():
		lab.visible_ratio = 0
		typing = lab.create_tween()
		typing.tween_property(lab, "visible_ratio", 1.0, App.t(lab.text.length() * 0.018))
		for b in asks: b.disabled = true
		typing.tween_callback(_told)
		p.modulate.a = 0
		p.create_tween().tween_property(p, "modulate:a", 1.0, 0.5).set_delay(App.t(0.7))
	App.main.focus_first.call_deferred()
func _told() -> void:
	for b in asks: b.disabled = false
	App.main.focus_first.call_deferred()
func _choose(k: String) -> void:
	chosen = k
	Meta.final_choice(App.profile, k)
	App.save_profile()
	Sound.sfx("relic")
	pages = [data[k]]
	page = 0
	_tell()
func _skip() -> void:
	if typing != null and typing.is_running():
		typing.kill()
		lab.visible_ratio = 1
		_told()
	elif pages[page] != data.sun_question: _next()
func _next() -> void:
	if typing != null and typing.is_running():
		_skip()
		return
	page += 1
	Sound.sfx("page")
	if page < pages.size(): _tell()
	else: _summary()

# ---------------------------------------------------------------- the reckoning
func _summary() -> void:
	page = pages.size()
	var won: bool = r.s.won or res in ["win", "secret", "secret_loss"]
	if res in ["loss", "abandon"]:
		_scene("defeat", 0.35)
		Sound.music("", "hush")
	elif res == "demo":
		_scene("chart_orchard", 0.4)
		Sound.music("island", "calm")
	elif pic == null: _scene("reward", 0.4)
	else: pic.dim_v = 0.5
	UI.clear(body)
	var p := UI.panel({"edge": UI.SUN if won else Color("#8f2f1c"), "pad": [40, 26]})
	p.name = "Card"
	var v := UI.vbox(14)
	v.custom_minimum_size.x = minf(1320, size.x - 120)
	var h: Dictionary = DB.HEROES[r.s.hero]
	var head: String = {"win": UI.T("%s came home") % h.name, "secret": UI.T("The sun has closed its mouth"), "secret_loss": UI.T("%s came home, and nearly further") % h.name, "loss": UI.T("The sun keeps %s, for now") % h.name, "abandon": UI.T("%s turns back") % h.name, "demo": UI.T("The road goes on")}[res]
	v.add_child(UI.title(head, 58, UI.SUN if won or res == "demo" else UI.REDTEXT))
	if res == "loss":
		v.add_child(UI.label(UI.T(r.lesson()), 31, UI.BONE, UI.bold, {"wrap": v.custom_minimum_size.x}))
		var chain := _chain()
		if chain != "": v.add_child(UI.rich(chain, 26, v.custom_minimum_size.x, UI.DIM))
	elif res == "secret_loss": v.add_child(UI.label(UI.T("The First Hunger sent you back up the way you came. The voyage still counts as won, and the way in stays open."), 28, UI.BONE, null, {"wrap": v.custom_minimum_size.x}))
	elif res == "demo": v.add_child(UI.label(UI.T("This is where the demo stops. In the full game the Orchard of Glass is next, or the Paper Marsh, and three more people are waiting to be remembered. Your island and mastery can come with you."), 28, UI.BONE, null, {"wrap": v.custom_minimum_size.x}))
	elif won: v.add_child(UI.label(UI.T("%d of 5 homes on the island have been returned.") % App.profile.wins.size(), 28, UI.TEAL, UI.bold))
	var cols := UI.hbox(38)
	cols.add_child(_stats())
	var right := UI.vbox(10)
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right.add_child(UI.label(UI.T("Relics, and how often each one fired"), 25, UI.DIM, UI.bold))
	var rf := HFlowContainer.new()
	for x in r.s.relics:
		var c := UI.vbox(0, [RelicIcon.make(x.id, 62, 0), UI.label(str(int(x.get("fires", x.n))) if int(x.get("fires", x.n)) > 0 else "-", 21, UI.BONE, null, {"center": true})])
		rf.add_child(c)
	if r.s.relics.is_empty(): rf.add_child(UI.label(UI.T("None."), 25, UI.DIM))
	right.add_child(rf)
	var top := _top_cards()
	if not top.is_empty():
		right.add_child(UI.label(UI.T("Most played"), 25, UI.DIM, UI.bold))
		var hb := UI.hbox(12)
		for e in top:
			var cv := CardView.make(e[0], 0, 0.6)
			cv.picked.connect(func(x): Piles.inspect(x.id))
			var tt := UI.vbox(4, [cv, UI.label(UI.T("once") if e[1] == 1 else UI.T("%d times") % e[1], 22, UI.BONE, null, {"center": true})])
			hb.add_child(tt)
		right.add_child(hb)
	cols.add_child(right)
	v.add_child(cols)
	if r.s.assist.values().has(true): v.add_child(UI.label(UI.T("Sailed with help. Everything still counts."), 23, UI.DIM))
	for l in (r.loose_ends().slice(0, 2) if res in ["win", "secret", "secret_loss"] else []): v.add_child(UI.label(UI.T(l), 25, UI.TEAL, UI.ital, {"wrap": v.custom_minimum_size.x}))
	var row := UI.hbox(14)
	row.add_child(UI.button("%s  %s" % [UI.T("Seed"), r.s.seed], func():
		DisplayServer.clipboard_set(r.s.seed)
		App.main.say(UI.T("Seed copied.")), {"size": 24}))
	row.add_child(UI.button(UI.T("Your deck"), func(): Piles.deck(r), {"size": 24}))
	row.add_child(UI.spacer())
	if won: row.add_child(UI.button(UI.T("Credits"), func(): _leave("credits")))
	row.add_child(UI.button(UI.T("The island"), func(): _leave("hub"), {"hot": won or res in ["abandon", "demo"]}))
	if not won and res != "demo":
		var again := UI.button(UI.T("Sail again"), _again, {"hot": true, "w": 260, "size": 31})
		again.name = "Again"
		row.add_child(again)
	if App.unsaved_end:
		var warn := UI.hbox(16)
		warn.add_child(UI.label(UI.T("This ending is not saved yet. Free some room on the disk and try again."), 25, UI.REDTEXT, UI.bold, {"wrap": 620}))
		var save := UI.button(UI.T("Save again"), func():
			if App.save_profile():
				App.main.say(UI.T("Saved."))
				_summary(), {"hot": true, "size": 26})
		save.name = "SaveAgain"
		warn.add_child(save)
		v.add_child(warn)
	v.add_child(row)
	p.add_child(v)
	body.add_child(p)
	layout()
	layout.call_deferred()
	if won: fx.embers(Vector2(size.x / 2, size.y * 0.9), Vector2(size.x * 0.45, 60), 60)
	App.main.focus_first.call_deferred()
func first_focus() -> Control:
	var a = body.find_child("SaveAgain", true, false)  # nothing else can be done until it is safe
	if a == null: a = body.find_child("Again", true, false)
	return a if a is Control else null
func _stats() -> Control:
	var g := UI.grid(2, 6)
	g.add_theme_constant_override("h_separation", 26)
	var s: Dictionary = r.s.stats
	var secs := int(r.s.get("played_s", 0))
	for x in [[UI.T("Reached"), "%s, %s" % [DB.REGIONS[r.s.regions[mini(r.s.region_i, r.s.regions.size() - 1)]].name, UI.T("stop %d") % r.s.path.size()]], [UI.T("Rank"), str(r.s.rank)], [UI.T("Fights won"), UI.T("%d, with %d %s and %d %s") % [s.wins, s.elites, UI.T("elite") if s.elites == 1 else UI.T("elites"), s.bosses, UI.T("boss") if s.bosses == 1 else UI.T("bosses")]],
		[UI.T("Moves stolen"), UI.T("%d, played back %d") % [s.fed, s.mem]], [UI.T("Bites taken"), str(s.bites)], [UI.T("Damage dealt"), str(s.dealt)], [UI.T("Damage blocked"), str(s.blocked)], [UI.T("Worst blow"), UI.T("%d from %s") % [s.worst, s.worst_by] if s.worst > 0 else UI.T("None")], [UI.T("Time"), "%d:%02d" % [secs / 60, secs % 60]]]:
		g.add_child(UI.label(x[0], 25, UI.DIM))
		g.add_child(UI.label(x[1], 25, UI.BONE, UI.bold))
	if r.s.mode == "daily":
		g.add_child(UI.label(UI.T("Score"), 28, UI.SUN, UI.bold))
		g.add_child(UI.label(str(Meta.score(r.s)), 28, UI.SUN, UI.heavy))
	return g
func _top_cards() -> Array:
	var l := []
	for k in r.s.played: if DB.cards.has(k) and not DB.cards[k].get("token", false): l.append([k, int(r.s.played[k])])
	l.sort_custom(func(a, b): return a[1] > b[1] or (a[1] == b[1] and a[0] < b[0]))
	return l.slice(0, 4)
## The last three fights, so a loss reads as a chain and not as one bad draw.
func _chain() -> String:
	var f: Array = r.s.history.filter(func(h): return h.k == "fight" and int(h.lost) > 0)
	if f.is_empty(): return ""
	return UI.T("How it got here:") + "  " + "   >   ".join(f.slice(-4).map(func(h): return "%s [b]-%d HP[/b]" % [" + ".join(h.foes.map(func(x): return DB.enemies[x].name)), h.lost]))
func _again() -> void:
	var o := {"hero": r.s.hero, "seed": load("res://game/ui/screens/heroes.gd")._word_seed(), "rank": r.s.rank, "assist": r.s.assist.duplicate(), "mods": r.s.mods.duplicate(), "mode": "custom" if r.s.mode == "custom" else "voyage"}
	App.sail(o, func(): App.main.go("chart", {"fresh": true}))
func _leave(to: String) -> void:
	App.clear_run()
	App.main.go(to, {"back": "hub"})
