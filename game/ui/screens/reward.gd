extends Screen
var row: HBoxContainer
var top: VBoxContainer
var bottom: HBoxContainer
var hero: Actor
var chosen := -1  ## nothing joins the deck until Take is pressed
var take_b: Button
var stage: StageView
func _ready() -> void:
	stage = backdrop(args.get("bg", run().s.get("fight_info", {}).get("stage", "reward")), 0.5)
	Sound.music(run().region(), "calm")
	hero = Actor.make(DB.HEROES[run().s.hero].art, 560, 1.0)
	add_child(hero)
	hero.idle = "win" if hero.key("win") != hero.key("idle") else "idle"
	hero.pose = ""
	hero.set_pose("idle")
	vitals()
	top = UI.vbox(6)
	add_child(top)
	row = UI.hbox(34)
	add_child(row)
	bottom = UI.hbox(16)
	add_child(bottom)
	back_cb = func(): Pause.open()
	build(true)
	if args.get("from_fight", false):
		Sound.sfx("gold")
func layout() -> void:
	hero.position = Vector2(size.x * 0.13, stage.floor_px() + 14)
	for x in [[top, 0.135], [row, 0.0], [bottom, 0.0]]: x[0].reset_size()
	top.position = Vector2(size.x * 0.58 - top.size.x / 2, 118)
	row.position = Vector2(size.x * 0.58 - row.size.x / 2, 118 + top.size.y + 26)
	bottom.position = Vector2(size.x * 0.58 - bottom.size.x / 2, minf(size.y - 100, row.position.y + row.size.y + 26))
func build(first: bool = false) -> void:
	for c in [top, row, bottom]: UI.clear(c)
	var r: Dictionary = run().s.reward
	var relics: bool = not r.relics.is_empty()
	var t := UI.title(UI.T("Take one relic") if relics else (UI.T("Take a card, or keep your deck lean") if not r.done else UI.T("Onward")), 54, UI.BONE, {"center": true})
	UI.outline(t, 12)
	top.add_child(t)
	var gl := UI.label(UI.T("+%d gold") % r.gold, 32, UI.SUN, UI.heavy, {"center": true})
	UI.outline(gl, 8)
	top.add_child(gl)
	if relics:
		for i in r.relics.size(): row.add_child(Picks.relic_card(r.relics[i], UI.T("Take it"), func():
			App.act({"t": "take_relic", "i": i})
			Sound.sfx("relic")
			build(true)))
	elif not r.done:
		for i in r.cards.size():
			var c: Dictionary = r.cards[i]
			if c.get("gone", false): continue
			var v := UI.vbox(10)
			var cv := CardView.make(c.id, c.up, 1.22)
			cv.picked.connect(func(_x): _choose(i))
			cv.set_meta("i", i)
			cv.chosen = chosen == i
			cv.inspected.connect(func(_x): Piles.inspect(c.id, c.up))
			v.add_child(cv)
			var own: int = run().count(c.id)
			v.add_child(UI.outline(UI.label(UI.T("You own %d") % own if own > 0 else UI.T("New to your deck"), 25, UI.SUN if own > 0 else UI.TEAL, UI.bold, {"center": true}), 7))
			v.add_child(UI.button(UI.T("Inspect"), func(): Piles.inspect(c.id, c.up), {"size": 23}))
			row.add_child(v)
		take_b = UI.button(UI.T("Take a card"), func(): if chosen >= 0: _take(chosen), {"hot": true, "size": 30, "w": 330})
		bottom.add_child(take_b)
		_say_take()
		var some: bool = r.cards.any(func(x): return x.get("gone", false))
		var sg: int = 0 if some or run().has_mod("rare_air") else 5 + run().stat("skip_gold")
		bottom.add_child(UI.button(UI.T("Skip, take %d gold") % sg if sg > 0 else (UI.T("That is enough") if some else UI.T("Skip")), func():
			App.act({"t": "skip"})
			Sound.sfx("gold" if sg > 0 else "back")
			if run().s.pick != null: Picks.run_pick(func(): build(true))
			else: _on()))
		bottom.add_child(UI.button(UI.T("Your deck, %d cards") % run().s.deck.size(), func(): Piles.deck(run())))
		var s := UI.panel({"pad": [18, 8]})
		s.add_child(Piles.suits(run().s.deck))
		bottom.add_child(s)
	if r.done and not relics:
		_on()
		return
	layout()
	if first: deal(row.get_children(), Vector2(0, 120), 0.08)
	App.main.focus_first.call_deferred()
## First press picks a card up, the second or the Take button keeps it. Another press elsewhere changes your mind.
func _choose(i: int) -> void:
	if run().s.reward == null: return
	if chosen == i:
		_take(i)
		return
	chosen = i
	Sound.sfx("raise")
	for c in row.find_children("*", "", true, false):
		if not c is CardView: continue
		var on: bool = c.get_meta("i") == i
		c.chosen = on
		c.pivot_offset = c.size * Vector2(0.5, 1.0)
		c.queue_redraw()
		if App.still(): continue
		var t: Tween = c.create_tween()
		t.tween_property(c, "scale", Vector2.ONE * (1.05 if on else 0.97), 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_say_take()
func _say_take() -> void:
	take_b.disabled = chosen < 0
	var c = run().s.reward.cards[chosen] if chosen >= 0 else null
	take_b.text = UI.T("Choose a card") if c == null else UI.T("Take %s") % (UI.T(DB.cards[c.id].name) + ("+" if c.up == 1 else ""))
	bottom.reset_size()
	layout()
func first_focus() -> Control:
	for c in row.find_children("*", "", true, false): if c is CardView or c is Button: return c
	return null
func _take(i: int) -> void:
	if App.act({"t": "take", "i": i}) != "": return
	chosen = -1
	Sound.sfx("confirm")
	hero.act_pose("feed", 0.4, Color(UI.SUN, 0.6))
	var v: Control = null
	for c in row.find_children("*", "", true, false): if c is CardView and c.id == run().s.reward.cards[i].id: v = c
	if v != null and App.t(1) > 0 and not App.still():
		var g := v.global_position
		if App.nav: take_b.grab_focus()  # somewhere to stand while the card flies; it does nothing until a card is chosen
		v.get_parent().queue_free()
		var vv := CardView.make(v.id, v.up, 1.22, {"interactive": false})
		add_child(vv)
		vv.position = g
		vv.pivot_offset = vv.size / 2
		var t := vv.create_tween().set_parallel(true)
		t.tween_property(vv, "position", Vector2(size.x - 230, -120), App.t(0.36)).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		t.tween_property(vv, "scale", Vector2(0.15, 0.15), App.t(0.36)).set_ease(Tween.EASE_IN)
		t.tween_property(vv, "rotation", 0.7, App.t(0.36))
		await t.finished
		vv.queue_free()
	build(false)
func _on() -> void:
	if run().s.reward == null: return
	if App.act({"t": "leave"}) == "": App.main.resume()
