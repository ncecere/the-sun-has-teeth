class_name Picks
## Mid-voyage choices the rules are waiting on: upgrade, remove, copy, trade, relic, draft.
static func run_pick(after: Callable) -> void:
	var p = App.run.s.pick
	if p == null:
		after.call()
		return
	var done := func(ids: Array):
		var e := App.act({"t": "pass"}) if ids.is_empty() else App.act({"t": "pick", "ids": ids})
		if e != "": App.main.say(e)
		else: Sound.sfx("confirm")
		run_pick(after)
	var title: String = {"remove": UI.T("Remove which card?"), "upgrade": UI.T("Upgrade which card?"), "dup": UI.T("Copy which card?"), "swap": UI.T("Trade away which card?"), "relic": UI.T("Take one relic"), "draft": UI.T("Take one card")}[p.kind]
	if p.why == "Green Flash": title = UI.T("Green Flash: remove a card if you like")
	match p.kind:
		"relic": relics(title, p.from, func(id): done.call([id]))
		"draft": Piles.choose(title, p.from.map(func(i): return {"key": i, "id": p.cards[i].id, "up": p.cards[i].up}), 1, done, p.optional, false, UI.T("Take none") if p.optional else "")
		_: Piles.choose(title, p.from.map(func(i): return {"key": i, "id": App.run.card(i).id, "up": App.run.card(i).up}), 1, done, p.optional, p.kind == "upgrade", UI.T("Keep them all") if p.optional else "")

static func relics(title: String, ids: Array, cb: Callable) -> void:
	var box := UI.panel()
	var v := UI.vbox(18, [UI.title(title, 48, UI.SUN, {"center": true})])
	var row := UI.hbox(22)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	for id in ids:
		row.add_child(relic_card(id, UI.T("Take it"), func():
			App.main.close_modal()
			cb.call(id)))
	v.add_child(row)
	box.add_child(v)
	box.set_meta("locked", true)
	App.main.open_modal(box)

static func relic_card(id: String, verb: String, cb: Callable, price: String = "") -> PanelContainer:
	var d: Dictionary = DB.relics[id]
	var p := UI.panel({"pad": [20, 18], "edge": UI.SUN if d.tier == "boss" else Color("#3c7278")})
	var v := UI.vbox(8)
	v.custom_minimum_size = Vector2(290, 330)
	v.add_child(UI.img(Art.relic(id), 130, 130))
	v.add_child(UI.label(UI.T(d.name), 28, UI.SUN, UI.heavy, {"center": true, "wrap": 280}))
	v.add_child(UI.rich("[center]" + UI.mark(UI.T(d.text)) + "[/center]", 24, 280))
	v.add_child(UI.spacer())
	if price != "": v.add_child(UI.label(price, 26, UI.BONE, UI.heavy, {"center": true}))
	v.add_child(UI.button(verb, cb))
	p.add_child(v)
	return p
