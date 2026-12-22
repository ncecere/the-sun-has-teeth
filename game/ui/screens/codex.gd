extends Screen
## Everything met so far. Unmet things show as a silhouette and say how they are met.
var tab := "cards"
var filt := "all"
var suit := ""
var rare := ""
var cost := -1
var order := 0
var met := 0  ## 0 everything, 1 met, 2 not met
var query := ""
var more_row: HBoxContainer
var body: Control
var tabs: HBoxContainer
var filters: HBoxContainer
var find_e: LineEdit
var count_l: Label
var turn := 0  ## which listing is being filled; an older one stops
func _ready() -> void:
	backdrop("hub", 0.72)
	Sound.music("island", "calm")
	var t := UI.title(UI.T("Codex"), 60, UI.SUN)
	add_child(t)
	t.position = Vector2(48, 20)
	tabs = UI.hbox(10)
	add_child(tabs)
	tabs.position = Vector2(270, 30)
	filters = UI.hbox(10)
	add_child(filters)
	filters.position = Vector2(48, 108)
	more_row = UI.hbox(10)
	add_child(more_row)
	body = Control.new()
	add_child(body)
	back_button(func(): App.main.go("hub"))
	count_l = UI.label("", 26, UI.DIM)
	add_child(count_l)
	open(args.get("tab", "cards"))
func layout() -> void:
	more_row.position = Vector2(48, 166 + 14 * (App.settings.text_scale - 1))
	body.position = Vector2(40, 178 + 20 * (App.settings.text_scale - 1) + (56 if more_row.get_child_count() > 0 else 0))
	body.size = Vector2(size.x - 80, size.y - body.position.y - 110)
	count_l.reset_size()
	count_l.position = Vector2(size.x - count_l.size.x - 50, size.y - 80)
func first_focus() -> Control:
	if filt != "all":
		for b in filters.get_children(): if b.get_meta("filt", "") == filt: return b
	for b in tabs.get_children(): if b.get_meta("tab", "") == tab: return b
	return null
func open(id: String) -> void:
	tab = id
	filt = "all"
	suit = ""
	rare = ""
	cost = -1
	query = ""
	_build()
func _build() -> void:
	UI.clear(tabs)
	for x in [["cards", "Cards"], ["enemies", "Enemies"], ["relics", "Relics"], ["events", "Stories"], ["words", "Words"], ["voyages", "Voyages"]]:
		tabs.add_child(UI.button(UI.T(x[1]), func(): open(x[0]), {"hot": tab == x[0]}))
		tabs.get_child(-1).set_meta("tab", x[0])
	UI.clear(filters)
	var opts: Array = {"cards": [["all", "All"]] + DB.HERO_ORDER.map(func(h): return [h, DB.HEROES[h].name]) + [["shared", "Shared"]], "enemies": [["all", "All"]] + DB.REGIONS.keys().map(func(k): return [k, DB.REGIONS[k].name]), "relics": [["all", "All"], ["common", "Common"], ["uncommon", "Uncommon"], ["rare", "Rare"], ["boss", "Bargains"], ["friend", "Companions"]]}.get(tab, [])
	for o in opts:
		var b := UI.button(UI.T(o[1]), func():
			filt = o[0]
			_build(), {"size": 23})
		b.set_meta("filt", o[0])
		if filt == o[0]: b.add_theme_color_override("font_color", UI.SUN)
		filters.add_child(b)
	if tab == "cards":
		for k in ["F", "S", "T"]:
			var b := UI.button(UI.T(DB.SUIT_NAME[k]), func():
				suit = "" if suit == k else k
				_build(), {"size": 23})
			if suit == k: b.add_theme_color_override("font_color", UI.suit_col(k))
			filters.add_child(b)
	_more()
	_list()
	layout()
	App.main.focus_first.call_deferred()
## Second row: words to look for, rarity, cost, what is met, and the order.
func _more() -> void:
	UI.clear(more_row)
	if not tab in ["cards", "enemies", "relics", "events"]: return
	find_e = LineEdit.new()
	find_e.placeholder_text = UI.T("Find a name or a word")
	find_e.text = query
	find_e.custom_minimum_size.x = 330
	find_e.add_theme_font_size_override("font_size", UI.fs(23))
	find_e.text_changed.connect(func(t):
		query = t.strip_edges().to_lower()
		_list()
		layout())
	more_row.add_child(find_e)
	var cyc := func(names: Array, at: int, tip: String, cb: Callable):
		var b := UI.button(UI.T(names[at]), func(): pass, {"size": 23})
		b.name = "m_%d" % more_row.get_child_count()
		if at > 0: b.add_theme_color_override("font_color", UI.SUN)
		App.tip(b, UI.T(tip))
		b.pressed.connect(func():
			var nm := String(b.name)
			cb.call((at + 1) % names.size())
			_more()
			_list()
			layout()
			var x = more_row.find_child(nm, false, false)
			if x is Control: x.grab_focus())
		more_row.add_child(b)
	if tab == "cards":
		var rs := ["", "starter", "common", "uncommon", "rare"]
		rs = rs.filter(func(x): return x == "" or DB.card_list.any(func(d): return d.rarity == x))
		cyc.call(rs.map(func(x): return "Any rarity" if x == "" else x.capitalize()), rs.find(rare), "Press to step through the rarities.", func(k): rare = rs[k])
		cyc.call(["Any cost", "Costs 0", "Costs 1", "Costs 2", "Costs 3"], cost + 1, "Press to step through the costs.", func(k): cost = k - 1)
		cyc.call(["In printed order", "By cost", "By name", "By rarity"], order, "Press to change the order.", func(k): order = k)
	cyc.call(["Met and unmet", "Only met", "Not met yet"], met, "Press to choose what to show.", func(k): met = k)
func _hit(d: Dictionary, on: bool) -> bool:
	if met == 1 and not on or met == 2 and on: return false
	if query == "": return true
	if not on and tab != "cards": return false
	var hay: String = UI.T(d.name).to_lower()
	match tab:
		"cards": hay += " " + Describe.card(d, 0).to_lower()
		"enemies": hay += " " + UI.T(d.rule).to_lower()
		_: hay += " " + UI.T(d.text).to_lower()
	return hay.contains(query)
func _cell(name: String, tex: Texture2D, known: bool, cb: Callable, w: float = 190, h: float = 170, tip: String = "") -> Button:
	var b := UI.button("", cb if known else func(): App.main.say(tip))
	b.custom_minimum_size = Vector2(w, h + 58)
	var i := UI.img(tex, w - 20, h)
	i.position = Vector2(10, 8)
	if not known: i.modulate = Color(0.03, 0.1, 0.12)
	b.add_child(i)
	var l := UI.label(name if known else "?", 22, UI.BONE if known else UI.DIM, UI.bold, {"center": true, "wrap": w - 14})
	l.position = Vector2(7, h + 8)
	l.size = Vector2(w - 14, 48)
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.add_theme_constant_override("line_spacing", -6)
	b.add_child(l)
	if not known: App.tip(b, tip)
	return b
func _list() -> void:
	UI.clear(body)
	turn += 1
	var makers: Array[Callable] = []  # tiles beyond the first screen arrive a few per frame, so opening never stalls
	var seen: Dictionary = App.profile.seen
	var flow := HFlowContainer.new()
	flow.add_theme_constant_override("h_separation", 14)
	flow.add_theme_constant_override("v_separation", 14)
	flow.resized.connect(func():  # spread a row over the whole width
		if flow.get_child_count() == 0: return
		var w: float = flow.get_child(0).get_combined_minimum_size().x
		var n := floori((flow.size.x + 14.0) / (w + 14.0))
		if n > 1: flow.add_theme_constant_override("h_separation", maxi(14, floori((flow.size.x - n * w) / (n - 1)))))
	var have := 0
	var total := 0
	var node: Control = flow
	match tab:
		"cards":
			var cl: Array = DB.card_list.duplicate()
			var rk := ["starter", "common", "uncommon", "rare"]
			if order == 1: cl.sort_custom(func(a, b): return [a.cost[0], a.name] < [b.cost[0], b.name])
			if order == 2: cl.sort_custom(func(a, b): return UI.T(a.name).naturalnocasecmp_to(UI.T(b.name)) < 0)
			if order == 3: cl.sort_custom(func(a, b): return [rk.find(a.rarity), a.name] < [rk.find(b.rarity), b.name])
			for d in cl:
				if rare != "" and d.rarity != rare or cost >= 0 and int(d.cost[0]) != cost or not _hit(d, seen.cards.has(d.id)): continue
				if (filt != "all" and d.pool != filt) or (suit != "" and d.suit != suit) or d.get("junk", false) or d.get("token", false): continue
				total += 1
				have += 1 if seen.cards.has(d.id) else 0
				makers.append(func() -> Control:
					var v := CardView.make(d.id, 0, 0.74)
					v.picked.connect(func(_x): Piles.inspect(d.id))
					v.inspected.connect(func(_x): Piles.inspect(d.id))
					if not seen.cards.has(d.id): v.modulate = Color(0.6, 0.66, 0.66)
					return v)
			flow.add_theme_constant_override("h_separation", 18)
			flow.add_theme_constant_override("v_separation", 20)
		"enemies":
			for d in DB.enemy_list:
				var on: bool = seen.enemies.has(d.id)
				if filt != "all" and d.region != filt or not _hit(d, on): continue
				total += 1
				have += 1 if on else 0
				makers.append(func() -> Control: return _cell(d.name, Art.actor(d.id), on, func(): Piles.enemy_card(d.id), 220, 200, UI.T("Lives in %s.") % DB.REGIONS[d.region].name))
		"relics":
			for d in DB.relic_list:  # the companions are the last shelf: they are relics that walk
				if filt != "all" and d.tier != filt: continue
				var on: bool = seen.relics.has(d.id)
				if not _hit(d, on): continue
				total += 1
				have += 1 if on else 0
				makers.append(func() -> Control: return _cell(d.name, Art.relic(d.id), on, func(): _relic(d), 190, 130, {"boss": UI.T("Offered after a regional boss."), "common": UI.T("Sold by merchants, carried by elites."), "friend": UI.T("Met on the road. It walks with you for a while.")}.get(d.tier, UI.T("Carried by elites, sold by merchants."))))
		"events":
			for d in DB.event_list:
				var on: bool = seen.events.has(d.id)
				if not _hit(d, on): continue
				total += 1
				have += 1 if on else 0
				makers.append(func() -> Control: return _cell(d.name, Art.event(d.id), on, func(): _event(d), 290, 170, UI.T("Something that happens at a Story stop.")))
		"words":
			var v := UI.vbox(12)
			for k in Describe.KEYWORDS: v.add_child(UI.rich("[b][color=#65d5cb]%s[/color][/b]   %s" % [UI.T(k), UI.T(Describe.KEYWORDS[k])], 28, minf(1100, size.x - 160)))
			node = v
		"voyages":
			var v := UI.vbox(10)
			if App.profile.history.is_empty(): v.add_child(UI.label(UI.T("No voyages yet. The pier is that way."), 30, UI.DIM, UI.ital))
			for h in App.profile.history:
				var b := UI.button("", func(): _voyage(h))
				b.custom_minimum_size = Vector2(minf(1300, size.x - 120), 62)
				var won: bool = h.result in ["win", "secret", "secret_loss"]
				var row := UI.hbox(24, [UI.label(DB.HEROES[h.hero].name, 28, UI.SUN if won else UI.BONE, UI.heavy), UI.label({"win": UI.T("came home"), "secret": UI.T("closed the sun's mouth"), "secret_loss": UI.T("came home"), "loss": UI.T("lost in %s, stop %d") % [DB.REGIONS[h.region].name, h.stop], "abandon": UI.T("turned back"), "demo": UI.T("finished the demo")}[h.result], 27), UI.label(UI.T("Rank %d") % h.rank, 25, UI.DIM), UI.label(h.seed, 25, UI.TEAL), UI.label(Time.get_date_string_from_unix_time(int(h.when)), 24, UI.DIM)])
				row.get_child(0).custom_minimum_size.x = 120
				row.get_child(1).custom_minimum_size.x = 460
				row.mouse_filter = Control.MOUSE_FILTER_IGNORE
				row.position = Vector2(24, 13)
				b.add_child(row)
				v.add_child(b)
			node = v
	var m := MarginContainer.new()
	for x in ["left", "right", "top", "bottom"]: m.add_theme_constant_override("margin_" + x, 12)
	m.add_child(node)
	var s := UI.scroll(m)
	body.add_child(UI.full(s))
	if node == flow: _fill(flow, makers, turn)
	if node == flow and makers.is_empty(): node.add_child(UI.label(UI.T("Nothing matches."), 28, UI.DIM))
	count_l.text = UI.T("Met %d of %d") % [have, total] if total > 0 else ""
func _fill(flow: Control, makers: Array[Callable], mine: int) -> void:
	for i in makers.size():
		if i >= 18 and i % 4 == 0:
			await get_tree().process_frame
			if mine != turn or not is_instance_valid(flow): return
		flow.add_child(makers[i].call())
func _relic(d: Dictionary) -> void:
	var p := UI.panel()
	p.add_child(UI.hbox(30, [UI.img(Art.relic(d.id), 320, 320), UI.vbox(14, [UI.title(d.name, 50, UI.SUN, {"wrap": 520}), UI.label(UI.T({"boss": "Bargain", "friend": "Companion"}.get(d.tier, d.tier.capitalize())), 26, UI.DIM, UI.bold), UI.rich(UI.mark(UI.T(d.text)), 30, 520), UI.spacer(), UI.button(UI.T("Close"), App.main.close_modal)])]))
	App.main.open_modal(p)
func _event(d: Dictionary) -> void:
	var p := UI.panel()
	p.add_child(UI.vbox(14, [UI.title(d.name, 50, UI.SUN), UI.img(Art.event(d.id), 900, 480, TextureRect.STRETCH_KEEP_ASPECT_COVERED), UI.label(UI.T(d.text), 27, UI.BONE, null, {"wrap": 900}), UI.button(UI.T("Close"), App.main.close_modal)]))
	p.get_child(0).get_child(1).clip_contents = true
	App.main.open_modal(p)
func _voyage(h: Dictionary) -> void:
	var list: Array = h.deck.map(func(c): return {"id": c[0], "up": int(c[1])}).filter(func(c): return DB.cards.has(c.id))
	Piles._frame("%s, %s" % [DB.HEROES[h.hero].name, h.seed], Piles._grid(Piles._sorted(list), Callable()), 1500, 760, [UI.button(UI.T("Sail this seed"), func(): _replay(h), {"hot": true})])
func _replay(h: Dictionary) -> void:
	App.main.close_modal()
	var go := func():
		App.sail({"hero": h.hero, "seed": h.seed, "rank": h.rank, "mods": h.get("mods", []), "mode": "custom", "regions": h.get("regions", []).slice(0, 3), "locked": h.get("locked", [])} if h.get("regions", []).size() >= 3 else {"hero": h.hero, "seed": h.seed, "rank": h.rank, "mode": "custom"}, func(): App.main.go("chart", {"fresh": true}))
	if App.run != null: App.main.ask(UI.T("Leave the voyage at sea?"), UI.T("This replaces the voyage you have under way."), UI.T("Sail"), go, UI.T("Go back"), true)
	else: go.call()
