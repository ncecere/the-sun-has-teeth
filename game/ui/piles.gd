class_name Piles
## Inspectors that open over any screen: decks, piles, one card, one enemy, the log, card choosers.
static func _frame(title: String, body: Control, w: float, h: float, extra: Array = []) -> PanelContainer:
	var p := UI.panel()
	var v := UI.vbox(14)
	var top := UI.hbox(18)
	var t := UI.title(title, 46, UI.SUN)
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(t)
	for e in extra: top.add_child(e)
	top.add_child(UI.button(UI.T("Close"), App.main.close_modal))
	v.add_child(top)
	var s := UI.scroll(body)
	var vs: Vector2 = App.main.size
	s.custom_minimum_size = Vector2(minf(w, vs.x - 180), 200)
	var fit := func():
		if is_instance_valid(s): s.custom_minimum_size.y = clampf(body.get_combined_minimum_size().y + 6, 160, minf(h, vs.y - 240))
	body.minimum_size_changed.connect(fit)
	fit.call_deferred()
	v.add_child(s)
	p.add_child(v)
	App.main.open_modal(p)
	return p

static func _grid(list: Array, cb: Callable, k: float = 0.86, c: Combat = null) -> Control:
	var m := MarginContainer.new()
	for x in ["left", "right", "top", "bottom"]: m.add_theme_constant_override("margin_" + x, 18)
	var g := HFlowContainer.new()
	g.add_theme_constant_override("h_separation", 22)
	g.add_theme_constant_override("v_separation", 24)
	g.alignment = FlowContainer.ALIGNMENT_CENTER
	if list.is_empty(): g.add_child(UI.label(UI.T("Nothing here yet."), 30, UI.DIM, UI.ital))
	for e in list:
		var v := CardView.make(e.id, e.get("up", 0), k)
		v.count = e.get("n", 1)
		v.set_meta("entry", e)
		v.picked.connect(func(x): cb.call(x) if cb.is_valid() else inspect(e.id, e.get("up", 0), c))
		v.inspected.connect(func(_x): inspect(e.id, e.get("up", 0), c))
		g.add_child(v)
	m.add_child(g)
	return m

static func _sorted(list: Array) -> Array:
	var by := {}
	for e in list:
		var key := "%s%s/%s/%d" % ["FST".find(DB.cards[e.id].suit), DB.cards[e.id].cost[0], e.id, e.get("up", 0)]
		if by.has(key): by[key].n += 1
		else: by[key] = {"id": e.id, "up": e.get("up", 0), "n": 1}
	var ks := by.keys()
	ks.sort()
	return ks.map(func(k): return by[k])

static var deck_order := 0  ## suit, cost, or newest first; kept while the game runs
static func ordered(list: Array, how: int) -> Array:
	var out := _sorted(list)
	if how == 0: return out
	var rank := {}
	for i in out.size():
		var e: Dictionary = out[i]
		if how == 1:
			rank[e] = DB.cards[e.id].cost[0] * 1000 + i
		else:  # the deck is kept in the order it was gathered
			for j in list.size():
				if list[j].id == e.id and list[j].get("up", 0) == e.up: rank[e] = -j
	out.sort_custom(func(a, b): return rank[a] < rank[b])
	return out

static func suits(list: Array) -> HBoxContainer:
	var n := {"F": 0, "S": 0, "T": 0}
	for e in list: n[DB.cards[e.id].suit] += 1
	var h := UI.hbox(6)
	for k in ["F", "S", "T"]:
		h.add_child(Glyph.icon(k, 15))
		h.add_child(UI.label("%d %s  " % [n[k], UI.T(DB.SUIT_NAME[k])], 26, UI.BONE, UI.bold))
	return h

static func deck(r: Run) -> void:
	if r == null or App.main.modal_open(): return
	var hold := MarginContainer.new()
	var names := [UI.T("Order: suit"), UI.T("Order: cost"), UI.T("Order: newest")]
	var look := {"suit": "", "q": ""}
	var fill := func():
		for x in hold.get_children():
			hold.remove_child(x)
			x.queue_free()
		var few: Array = r.s.deck.filter(func(e):
			var d: Dictionary = DB.cards[e.id]
			return (look.suit == "" or d.suit == look.suit) and (look.q == "" or look.q in (d.name + " " + Describe.card(d, e.get("up", 0))).to_lower()))
		hold.add_child(_grid(ordered(few, deck_order), Callable()))
	var b := UI.button(names[deck_order], func(): pass, {"size": 24})
	b.pressed.connect(func():
		deck_order = (deck_order + 1) % 3
		b.text = names[deck_order]
		fill.call())
	var find := LineEdit.new()
	find.placeholder_text = UI.T("Find a name or a word")
	find.custom_minimum_size.x = 270
	find.add_theme_font_size_override("font_size", UI.fs(23))
	find.text_changed.connect(func(t):
		look.q = t.strip_edges().to_lower()
		fill.call())
	var only := UI.hbox(6)
	var n := {"F": 0, "S": 0, "T": 0}
	for e in r.s.deck: n[DB.cards[e.id].suit] += 1
	for k in ["F", "S", "T"]:  # counts that are also the filter
		var g := UI.button("%s %d" % [UI.T(DB.SUIT_NAME[k]), n[k]], func(): pass, {"size": 24})
		App.tip(g, UI.T("Show only these. Press again for all."))
		g.pressed.connect(func():
			look.suit = "" if look.suit == k else k
			for x in only.get_children(): x.modulate = Color.WHITE if look.suit == "" or x == g else Color(1, 1, 1, 0.45)
			fill.call())
		only.add_child(g)
	fill.call()
	_frame(UI.T("Your deck, %d cards") % r.s.deck.size(), hold, 1500, 800, [find, only, b])

## Everything carried on this voyage, in the order it was found.
static func relics(r: Run) -> void:
	if App.main.modal_open(): return
	var v := UI.vbox(10)
	var ids: Array = r.s.relics.map(func(x): return [x.id, x.n])
	if r.s.get("friend", null) != null: ids.append([r.s.friend.id, 0])
	for x in ids:
		var row := UI.hbox(18)
		row.add_child(RelicIcon.make(x[0], 64, x[1]))
		row.add_child(UI.rich("[b][color=#f7ac39]%s[/color][/b]\n%s" % [UI.T(DB.relics[x[0]].name), UI.mark(UI.T(DB.relics[x[0]].text))], 26, 860))
		v.add_child(row)
	_frame(UI.T("What you carry"), v, 1000, 720)

static func pile(c: Combat, kind: String) -> void:
	var list: Array = c.s[kind].map(func(i): return {"id": c.s.cards[i].id, "up": c.s.cards[i].up})
	var known: bool = kind == "draw" and App.trial >= 0  # contracts show the real order
	var t: String = {"draw": UI.T("Draw pile, next card first") if known else UI.T("Draw pile, in no order"), "disc": UI.T("Discard pile"), "spent": UI.T("Burned this fight"), "fed": UI.T("Fed to the sun")}[kind]
	_frame(t, _grid(_sorted(list) if kind != "fed" and not known else list, Callable(), 0.86, c), 1400, 760, [suits(list)])

static func log(lines: Array) -> void:
	if App.main.modal_open(): return
	var v := UI.vbox(4)
	for i in range(lines.size() - 1, -1, -1): v.add_child(UI.rich(lines[i], 25, 780))
	if lines.is_empty(): v.add_child(UI.label(UI.T("Nothing has happened yet."), 28, UI.DIM))
	_frame(UI.T("What happened, newest first"), v, 860, 720)

static var beside := {}  ## a card laid aside to be looked at next to another
## One card, both levels, with every keyword explained.
static func inspect(id: String, up: int = 0, _c: Combat = null) -> void:
	var d: Dictionary = DB.cards[id]
	var p := UI.panel()
	var h := UI.hbox(34)
	h.add_child(CardView.make(id, up, 1.5, {"interactive": false}))
	if not d.get("token", false):
		var alt := UI.vbox(10, [UI.label(UI.T("Upgraded") if up == 0 else UI.T("Before upgrading"), 26, UI.DIM, UI.bold, {"center": true}), CardView.make(id, 1 - up, 1.06, {"interactive": false})])
		alt.alignment = BoxContainer.ALIGNMENT_CENTER
		h.add_child(alt)
	var v := UI.vbox(12)
	v.custom_minimum_size.x = 470
	var pool: String = {"shared": UI.T("Shared"), "token": UI.T("Made in battle")}.get(d.pool, "") if not DB.HEROES.has(d.pool) else DB.HEROES[d.pool].name
	v.add_child(UI.title(d.name, 44, UI.SUN, {"wrap": 470}))
	v.add_child(UI.label("%s, %s, %s" % [pool, UI.T(d.rarity.capitalize()), UI.T(DB.SUIT_NAME[d.suit])], 25, UI.DIM, UI.bold))
	var keys := Describe.keywords_in(Describe.card(d, up))
	keys.append("Feed" if not d.get("token", false) else "Burn")
	var seen := {}
	for k in keys:
		if seen.has(k) or not Describe.KEYWORDS.has(k): continue
		seen[k] = 1
		v.add_child(UI.rich("[b][color=#65d5cb]%s[/color][/b]  %s" % [UI.T(k), UI.T(Describe.KEYWORDS[k])], 24, 470))
	v.add_child(UI.spacer())
	if beside.get("id", "") == id: beside = {}
	if not beside.is_empty():
		var other := UI.vbox(10, [UI.label(UI.T("Set beside it"), 26, UI.TEAL, UI.bold, {"center": true}), CardView.make(beside.id, beside.up, 1.5 if App.main.size.x > 1700 else 1.2, {"interactive": false})])
		other.alignment = BoxContainer.ALIGNMENT_CENTER
		h.add_child(other)
		h.move_child(other, 1)
	var keep := UI.button(UI.T("Compare with another"), func():
		beside = {"id": id, "up": up}
		App.main.close_modal()
		App.main.say(UI.T("Laid aside. Open another card to see both.")))
	# Close comes first, so that the button that opened the card also puts it away again.
	v.add_child(UI.button(UI.T("Close"), func():
		beside = {}
		App.main.close_modal()))
	v.add_child(keep)
	h.add_child(v)
	p.add_child(h)
	App.main.open_modal(p)

static func tiles_text(list: Array) -> String:
	return "  ".join(list.map(func(t): return "[b]%s %s[/b]%s" % [UI.T(DB.SUIT_NAME[t.k]), ("+%d" if t.k == "T" else "%d") % t.n, " " + UI.T("(locked)") if t.lock else ""]))

## The moves as they lie on the table: stolen and stopped ones struck through.
static func live_text(list: Array) -> String:
	return "  ".join(list.map(func(t): return tiles_text([t]) if t.get("x", "") == "" else "[s][color=#8a978f]%s[/color][/s] %s" % [tiles_text([t]), UI.T("(stolen)") if t.x == "stolen" else UI.T("(stopped)")]))

static func enemy_text(c: Combat, eid: int) -> String:
	var f: Dictionary = c.foe(eid)
	var d: Dictionary = DB.enemies[f.id]
	var s := "[b][color=#f7ac39]%s[/color][/b]" % UI.T(d.name)
	if d.rule != "": s += "\n" + UI.mark(UI.T(d.rule))
	if f.hp > 0:
		var nt := c.next_tiles(eid)
		s += "\n\n" + UI.T("Next turn, as things stand:") + "\n" + (tiles_text(nt) if not nt.is_empty() else UI.T("Not here. This turn finishes it, or you."))
		if d.patterns.size() > 1 and f.phase == 0: s += "\n" + UI.T("Changes form at %d HP.") % (f.max * (60 if c.s.rank >= 10 else 50) / 100) + " " + UI.T("Until it has changed, nothing takes it below %d.") % c.hp_floor(f)
	if f.hp > 0 and Describe.keepsake(f.id) != "": s += "\n\n" + UI.T("Steal a move and you also get:") + " " + UI.mark(UI.T(Describe.keepsake(f.id)), "#ffd58a")
	if f.briar > 0: s += "\n" + UI.mark(UI.T("%d Briar. %s") % [f.briar, UI.T(Describe.KEYWORDS["Briar"])])
	if f.power > 0: s += "\n" + UI.mark(UI.T("%d Power, added to each Fang.") % f.power)
	return s

static func enemy(c: Combat, eid: int) -> void: enemy_card(c.foe(eid).id, c, eid)
## `group` is the whole battle ahead, as Run.foe_setup gives it, so the numbers are the ones that will be met.
static func enemy_card(id: String, c: Combat = null, eid: int = -1, group: Array = [], at: int = 0) -> void:
	if App.main.modal_open() and c != null: return
	if c != null and group.is_empty() and c.s.foes.size() > 1:
		group = c.s.foes
		at = eid
	var d: Dictionary = DB.enemies[id]
	var me: Dictionary = group[at] if not group.is_empty() else ({"id": id, "hp": d.hp} if c == null else c.foe(eid))
	me = me.duplicate()
	me.merge({"half": false, "trio": false, "power": 0})
	var calc: Combat = c if c != null else Combat.new()
	var p := UI.panel()
	var h := UI.hbox(30)
	var box := Control.new()
	box.custom_minimum_size = Vector2(560, 560)
	box.clip_contents = true
	var a := Actor.make(id, 400 if d.kind == "normal" else 460, -1.0)
	a.position = Vector2(280, 535)
	box.add_child(a)
	h.add_child(box)
	var v := UI.vbox(12)
	v.custom_minimum_size.x = 640
	if group.size() > 1:
		var tabs := UI.hbox(8)
		for i in group.size():
			if c != null and group[i].hp <= 0: continue
			var tb := UI.button(UI.T(DB.enemies[group[i].id].name), func():
				App.main.close_modal()
				enemy_card(group[i].id, c, i, group, i), {"size": 22, "hot": i == at})
			tabs.add_child(tb)
		v.add_child(tabs)
	v.add_child(UI.title(d.name, 50, UI.SUN, {"wrap": 640}))
	v.add_child(UI.label("%s, %d HP, %s" % [UI.T({"normal": "Traveller", "ambush": "Lies in wait", "elite": "Elite", "boss": "Regional boss", "final": "The last one"}[d.kind]), me.hp, DB.REGIONS[d.region].name], 26, UI.DIM, UI.bold))
	if d.rule != "": v.add_child(UI.rich(UI.mark(UI.T(d.rule)), 26, 640))
	var bd := DB.bond(group.map(func(g): return g.id))
	if bd != "": v.add_child(UI.rich("[color=#65d5cb][b]%s[/b][/color] %s" % [UI.T("Together:"), UI.mark(UI.T(DB.BONDS[bd]))], 25, 640))
	var live: bool = c != null and eid >= 0 and c.foe(eid).hp > 0
	if live:
		var fo := c.foe(eid)
		v.add_child(UI.rich("[color=#f7ac39][b]%s[/b][/color]  %s" % [UI.T("This turn"), live_text(fo.tiles)], 27, 640))
		var nt := c.next_tiles(eid)
		v.add_child(UI.rich("[color=#f7ac39][b]%s[/b][/color]  %s" % [UI.T("Next turn, as things stand"), tiles_text(nt) if not nt.is_empty() else UI.T("not here")], 25, 640))
		if c.hp_floor(fo) > 0: v.add_child(UI.label(UI.T("Until it has changed, nothing takes it below %d HP.") % c.hp_floor(fo), 24, UI.DIM, null, {"wrap": 640}))
	var pats: Array = me.get("moves", d.patterns)
	for ph in pats.size():
		if live and ph < c.foe(eid).phase: continue
		v.add_child(UI.label((UI.T("Its usual turns, before anything changes them") if live else UI.T("Its turns, in order")) if ph == 0 else UI.T("After it changes"), 26, UI.TEAL, UI.heavy))
		var rows: int = pats[ph].size()
		for j in rows:
			# Members of a group start at different places in their routine. List it in the order it will be seen.
			var i := posmod(j + (int(me.get("row", 0)) if c == null and ph == 0 else 0), rows)
			var now = c != null and eid >= 0 and c.foe(eid).phase == ph and posmod(c.foe(eid).row, rows) == i
			v.add_child(UI.rich("%s%d.  %s" % ["[color=#f7ac39]" + UI.T("Here") + "[/color]  " if now else "", j + 1, tiles_text(calc.tiles_for(me, i, ph))], 25, 640))
		if int(me.power) > 0 and ph == 0: v.add_child(UI.label(UI.T("Its %d Power is counted above.") % me.power, 23, UI.DIM))
	var keep := Describe.keepsake(id)
	if keep != "": v.add_child(UI.rich("[b][color=#65d5cb]%s[/color][/b]  %s" % [UI.T("Steal a move and you also get:"), UI.mark(UI.T(keep), "#ffd58a")], 25, 640))
	v.add_child(UI.spacer(6, 1))
	v.add_child(UI.button(UI.T("Close"), App.main.close_modal))
	h.add_child(v)
	p.add_child(h)
	App.main.open_modal(p)

## Pick exactly n of a list. Entries: {key, id, up}. cb gets the chosen keys.
static func choose(title: String, list: Array, n: int, cb: Callable, optional: bool, preview_up: bool = false, no_text: String = "") -> void:
	var picked := []
	var ok: Button
	var box := {}
	var click := func(v: CardView) -> void:
		var e: Dictionary = v.get_meta("entry")
		if picked.has(e.key):
			picked.erase(e.key)
			v.chosen = false
			if preview_up:
				v.up = 0
				v.refresh()
		else:
			if picked.size() >= n and n == 1:
				for o in v.get_parent().get_children():
					if o is CardView and o.chosen:
						o.chosen = false
						if preview_up:
							o.up = 0
							o.refresh()
				picked.clear()
			if picked.size() < n:
				picked.append(e.key)
				v.chosen = true
				if preview_up:
					v.up = 1
					v.refresh()
		v.queue_redraw()
		Sound.sfx("raise")
		box.ok.disabled = picked.size() != n
	ok = UI.button(UI.T("Confirm"), func():
		App.main.close_modal()
		cb.call(picked.duplicate()), {"hot": true})
	ok.disabled = true
	box["ok"] = ok
	var p := UI.panel()
	var v := UI.vbox(14)
	var top := UI.hbox(18)
	var t := UI.title(title, 46, UI.SUN)
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(t)
	if optional: top.add_child(UI.button(no_text if no_text != "" else UI.T("Cancel"), func():
		App.main.close_modal()
		if no_text != "": cb.call([])))
	top.add_child(ok)
	v.add_child(top)
	if preview_up: v.add_child(UI.label(UI.T("Select a card to see it upgraded."), 26, UI.DIM))
	var s := UI.scroll(_grid(list, click, 0.86))
	var vs: Vector2 = App.main.size
	s.custom_minimum_size = Vector2(minf(1500, vs.x - 180), minf(ceilf(list.size() / 6.0) * 330.0 + 40, vs.y - 260))
	v.add_child(s)
	p.add_child(v)
	if not optional or no_text != "": p.set_meta("locked", true)
	App.main.open_modal(p)

static func glossary() -> void:
	var v := UI.vbox(12)
	for k in Describe.KEYWORDS: v.add_child(UI.rich("[b][color=#65d5cb]%s[/color][/b]  %s" % [UI.T(k), UI.T(Describe.KEYWORDS[k])], 27, 900))
	_frame(UI.T("Words of the trade"), v, 960, 720)
