extends Screen
## Who sails, at what rank, with what help.
var pick := "breakwater"
var rank := 0
var stage: StageView
var figure: Actor
var side: PanelContainer
var tabs: HBoxContainer
var assist := {"hp": false, "draw": false, "hunger": false}
var seed_e: LineEdit
var fx: Fx
var satchel := false  ## the second starting deck
var more := false  ## rank, help and seeds stay folded away until asked for
func _ready() -> void:
	stage = backdrop("stage_salt_3", 0.12)
	Sound.music("island", "calm")
	pick = args.get("hero", "breakwater")
	if pick == "breakwater" and App.profile.history.size() > 0 and Meta.is_open(App.profile, App.profile.history[0].hero, App.demo): pick = App.profile.history[0].hero
	var t := UI.title(UI.T("Who will you guide?"), 60)
	UI.outline(t, 14)
	add_child(t)
	t.position = Vector2(48, 24)
	tabs = UI.hbox(12 if UI.fs(100) <= 115 else 6)
	add_child(tabs)
	side = UI.panel({"pad": [32, 22]})
	add_child(side)
	fx = Fx.new()
	fx.z_index = 5
	add_child(fx)
	back_button(func(): App.main.go("hub"))
	choose(pick)
var meet: Button
func layout() -> void:
	if figure != null: figure.position = Vector2(size.x * 0.24, stage.floor_px() + 22)
	tabs.reset_size()
	tabs.position = Vector2(176, size.y - 104)
	side.reset_size()
	var k := minf(1.0, (size.y - 40) / side.size.y)  # the largest text still fits the page
	side.scale = Vector2(k, k)
	side.position = Vector2(size.x - side.size.x * k - 44, maxf(20, (size.y - side.size.y * k) / 2))
	var room := (side.position.x - 14 - tabs.position.x) / maxf(1.0, tabs.size.x)
	tabs.scale = Vector2.ONE * minf(1.0, room)
	if meet != null:
		var after := tabs.position.x + tabs.size.x * tabs.scale.x + 10
		meet.position = Vector2(after, size.y - 104) if after + meet.size.x < side.position.x - 10 else Vector2(48, size.y - 104 - meet.size.y - 14)
func choose(id: String) -> void:
	if id != pick: satchel = false
	pick = id
	var open := Meta.is_open(App.profile, id, App.demo)
	rank = clampi(rank, 0, Meta.hero(App.profile, id).rank)
	if figure != null: figure.queue_free()
	figure = Actor.make(DB.HEROES[id].art, 640, 1.0)
	add_child(figure)
	move_child(figure, 1)
	if not open: figure.modulate = Color(0.04, 0.09, 0.1)
	else:
		figure.enter(0.0, 160)
		get_tree().create_timer(0.5).timeout.connect(func(): if is_instance_valid(figure) and figure.id == DB.HEROES[id].art: figure.act_pose("cast" if randf() < 0.5 else "win", 0.7))
	_tabs()
	_side(open)
	layout.call_deferred()
func _tabs() -> void:
	UI.clear(tabs)
	if meet != null: meet.queue_free()
	meet = null
	for id in DB.HERO_ORDER:
		if App.demo and not id in ["breakwater", "mirror"]: continue
		var on := Meta.is_open(App.profile, id, App.demo)
		var b := UI.button(DB.HEROES[id].name if on else "?", func():
			choose(id)
			for x in tabs.get_children(): if x.text == DB.HEROES[id].name: x.grab_focus(), {"size": 30 if UI.fs(100) <= 115 else 25, "hot": id == pick, "w": 130 if UI.fs(100) <= 115 else 100})
		if not on: App.tip(b, UI.T(Meta.how_to_open(id)))
		tabs.add_child(b)
	if not App.profile.practice and not App.demo and App.profile.unlocked.size() < 5:
		var b := UI.button(UI.T("Meet everyone"), func(): App.main.ask(UI.T("Open every pilgrim for practice?"), UI.T("All five can sail at once. Your campaign record does not change, and the usual milestones still count."), UI.T("Open them"), func():
			App.profile.practice = true
			App.save_profile()
			choose(pick)), {"size": 25})
		meet = b  # a row of its own, so that nothing has to shrink
		add_child(b)
func _side(open: bool) -> void:
	UI.clear(side)
	var h: Dictionary = DB.HEROES[pick]
	var newcomer: bool = App.profile.attempts == 0 and not more  # the first time, only who they are and how to begin
	var v := UI.vbox(9)
	v.custom_minimum_size.x = 800
	side.add_child(v)
	if not open:
		v.add_child(UI.title(UI.T("Not yet met"), 56, UI.SUN))
		v.add_child(UI.label(UI.T(Meta.how_to_open(pick)), 30))
		return
	var top := UI.hbox(18, [UI.title("%s %s" % [h.name, h.title], 54, UI.SUN)])
	v.add_child(top)
	v.add_child(UI.label("%s,  %d HP" % [UI.T(h.tag), h.hp], 27, UI.TEAL, UI.heavy))
	v.add_child(UI.rich("[i]\"%s\"[/i]" % UI.T(h.quote), 29, 780, UI.BONE))
	if not more: v.add_child(UI.label(UI.T(h.bio), 25, UI.DIM, null, {"wrap": 780}))
	v.add_child(UI.rich(UI.mark(UI.T(h.passive), "#ffc55e"), 27, 780))
	if not newcomer: for w in h.ways: v.add_child(UI.label("-  " + UI.T(w), 24, UI.BONE))
	var row := UI.hbox(8)
	var deck := DB.starter(pick, satchel)
	var own := deck.filter(func(i): return DB.cards[i].pool == pick)
	for id in own if not satchel else DB.SATCHELS[pick]["in"]:
		var c := CardView.make(id, 0, 0.7 if row.get_child_count() + own.size() < 4 or satchel else 0.56)
		c.picked.connect(func(x): Piles.inspect(x.id))
		row.add_child(c)
	var dv := UI.vbox(8)
	dv.add_child(UI.label(UI.T("Starts with these %d and %d cards everyone carries.") % [own.size(), deck.size() - own.size()] if not satchel else UI.T(DB.SATCHELS[pick].text), 24, UI.DIM, null, {"wrap": 380}))
	if not newcomer: dv.add_child(UI.button(UI.T("See the starting deck"), func(): Piles._frame(UI.T("Starting deck"), Piles._grid(Piles._sorted(deck.map(func(i): return {"id": i, "up": 0})), Callable()), 1400, 700), {"size": 24}))
	if not App.demo and App.profile.wins.has(pick):
		var home: bool = App.profile.wins.has(pick)
		var sb := UI.button(UI.T("Satchel: %s") % (UI.T(DB.SATCHELS[pick].name) if satchel else UI.T("the usual")), func():
			satchel = not satchel
			choose(pick)
			(func(): for b in side.find_children("*", "Button", true, false): if b.text.begins_with(UI.T("Satchel: %s").get_slice("%", 0)): b.grab_focus()).call_deferred(), {"size": 24})
		sb.disabled = not home
		App.tip(sb, func(): return UI.T("A second starting deck. Bring %s home once to open it.") % h.name if not home else "[b]%s[/b]\n%s" % [UI.T(DB.SATCHELS[pick].name), UI.T(DB.SATCHELS[pick].text)])
		dv.add_child(sb)
	var mx: int = Meta.hero(App.profile, pick).rank
	var rb := UI.hbox(8)
	rb.add_child(UI.label(UI.T("Rank"), 28, UI.BONE, UI.heavy))
	var rl := UI.label(str(rank), 40, UI.SUN, UI.head, {"center": true})
	rl.custom_minimum_size.x = 50
	var note := UI.label("", 23, UI.DIM, null, {"wrap": 390})
	var paint := func():
		rl.text = str(rank)
		note.text = UI.T(Meta.RANKS[rank]) + (" " + UI.T("Earlier ranks also apply.") if rank > 1 else "") if mx > 0 else UI.T("Finish a voyage as %s to open rank 1.") % h.name
	rb.add_child(UI.button("-", func():
		rank = maxi(0, rank - 1)
		paint.call(), {"w": 56}))
	rb.add_child(rl)
	rb.add_child(UI.button("+", func():
		rank = mini(mx, rank + 1)
		paint.call(), {"w": 56}))
	paint.call()
	if more or mx > 0:
		dv.add_child(rb)
		dv.add_child(note)
	if not more: dv.add_child(UI.button(UI.T("Help, seeds and ranks"), func():
		more = true
		choose(pick), {"size": 24}))
	row.add_child(dv)
	v.add_child(row)
	var ar := UI.hbox(8)
	ar.add_child(UI.label(UI.T("Help"), 26, UI.BONE, UI.heavy))
	for a in [["hp", "+15 HP", "Start with 15 more HP."], ["draw", "+1 draw", "Draw one more card on the first turn of each fight."], ["hunger", "Soft bite", "The third Feed costs 2 less HP."]]:
		var b := UI.button("", func(): pass, {"size": 23})
		var p2 := func():
			b.text = ("[x] " if assist[a[0]] else "[ ] ") + UI.T(a[1])
			b.add_theme_color_override("font_color", UI.SUN if assist[a[0]] else UI.BONE)
		b.pressed.connect(func():
			assist[a[0]] = not assist[a[0]]
			p2.call())
		p2.call()
		App.tip(b, UI.T(a[2]) + " " + UI.T("Story and unlocks still count. The record notes the help."))
		ar.add_child(b)
	seed_e = LineEdit.new()
	seed_e.placeholder_text = UI.T("Seed (optional)")
	seed_e.custom_minimum_size.x = 210
	seed_e.max_length = 24
	ar.add_child(seed_e)
	if more: v.add_child(ar)
	else: seed_e.queue_free()
	var go := UI.button(UI.T("Sail with %s") % h.name, _go, {"hot": true, "size": 34, "h": 72})
	v.add_child(go)
	go.name = "Go"
func first_focus() -> Control: return side.find_child("Go", true, false)
func _go() -> void:
	var s := seed_e.text.strip_edges() if more else ""
	if s == "": s = _word_seed()
	var first: bool = App.profile.attempts == 0 and App.profile.fights == 0 and pick == "breakwater"
	App.sail({"hero": pick, "seed": s, "rank": rank, "assist": assist.duplicate(), "satchel": satchel, "tutorial": first, "classic": App.demo or App.profile.wins.is_empty() and App.profile.attempts == 0}, func(): App.main.go("chart", {"fresh": true}))
## Seeds people can read to each other.
static func _word_seed() -> String:
	var a := ["salt", "ivory", "paper", "amber", "rope", "tide", "ember", "moth", "gull", "bone", "glass", "ink", "thorn", "noon", "sail", "crab"]
	return "%s-%s-%d" % [a[randi() % a.size()], a[randi() % a.size()], randi_range(100, 9999)]
