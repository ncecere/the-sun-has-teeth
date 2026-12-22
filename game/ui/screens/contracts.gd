extends Screen
## Fixed positions on paper. One right idea each, unlimited tries, hints in three steps.
var row: Control
var side: PanelContainer
var sel := 0
var rows: Array = []
var stamp: Control
var sc: ScrollContainer
func _ready() -> void:
	backdrop("stage_market_4", 0.6)
	Sound.music("island", "calm")
	var t := UI.title(UI.T("Contracts"), 60, UI.SUN)
	add_child(t)
	t.position = Vector2(48, 20)
	var sub := UI.label(UI.T("A fixed hand, a fixed enemy, a turn limit. Try as often as you like."), 27, UI.BONE)
	add_child(sub)
	sub.position = Vector2(330, 48)
	var v := UI.vbox(8)
	var l := Contracts.all()
	var last := ""
	var paid: int = l.filter(func(p): return App.profile.contracts.has(p.id)).size()
	sub.text += "   " + UI.T("Paid %d of %d.") % [paid, l.size()]
	var seat := Contracts.order()
	rows.resize(l.size())
	for i in seat:
		var p: Dictionary = l[i]
		var group: String = [UI.T("The first crossing"), UI.T("The middle crossing"), UI.T("The last crossing")][DB.REGIONS[p.region].slot]
		if group != last:
			v.add_child(UI.label(group, 26, UI.TEAL, UI.heavy))
			last = group
		var done: bool = App.profile.contracts.has(p.id)
		var b := UI.button(p.name, func(): show_one(i), {"left": true, "w": 520})
		if done:
			b.add_theme_color_override("font_color", UI.SUN)
			var mk := UI.label(UI.T("PAID"), 21, UI.REDTEXT, UI.heavy)  # stamped on the right edge, apart from the name
			mk.mouse_filter = Control.MOUSE_FILTER_IGNORE
			mk.rotation = -0.09
			b.add_child(mk)
			mk.set_anchors_and_offsets_preset(Control.PRESET_CENTER_RIGHT, Control.PRESET_MODE_MINSIZE, 20)
		b.focus_entered.connect(func(): show_one(i))
		rows[i] = b
		v.add_child(b)
	sc = UI.scroll(v)
	add_child(sc)
	side = UI.paper({"pad": [46, 30]})
	add_child(side)
	back_button(func(): App.main.go("hub"))
	show_one(int(args.get("i", _next_open())))
	layout()
func _next_open() -> int:
	var l := Contracts.all()
	for slot in 3: for i in l.size(): if DB.REGIONS[l[i].region].slot == slot and not App.profile.contracts.has(l[i].id): return i
	return 0
func first_focus() -> Control: return rows[sel] if sel < rows.size() else null
func layout() -> void:
	sc.position = Vector2(48, 118)
	sc.size = Vector2(560, size.y - 230)
	side.reset_size()
	side.position = Vector2(640, 104)
	if stamp != null:
		stamp.reset_size()
		stamp.pivot_offset = stamp.size / 2
		stamp.position = side.position + Vector2(side.size.x * 0.78, 218)
func show_one(i: int) -> void:
	if i == sel and side.get_child_count() > 0: return
	sel = i
	UI.clear(side)
	var p: Dictionary = Contracts.all()[i]
	var paid: bool = App.profile.contracts.has(p.id)
	var w := minf(1180, size.x - 750)
	var one: bool = int(p.turns) == 1
	var red := "#9c2a13"
	var v := UI.vbox(10)
	v.custom_minimum_size.x = w
	# heading, with the parties to the agreement at the right
	var tx := w - 400
	var words := UI.vbox(8, [UI.title(p.name, 54, Color("#7a1f10")), UI.label(UI.T(p.brief), 27, UI.INK, UI.ital, {"wrap": tx})])
	var terms: String = UI.T("%s, %d HP, %s, against %s. Win by the end of your %s turn.") % [DB.HEROES[p.hero].name, p.hp, [UI.T("no teeth lit"), UI.T("1 tooth lit"), UI.T("2 teeth lit")][int(p.hunger)], UI.T(" and ").join(p.foes.map(func(f): return "%s (%d HP)" % [DB.enemies[f.id].name, f.hp])), {1: UI.T("first"), 2: UI.T("second"), 3: UI.T("third")}[int(p.turns)]]
	if p.get("ready", null) != null: terms += " " + UI.T("You already hold a Memory: %s %d.") % [UI.T(DB.SUIT_NAME[p.ready.k]), int(p.ready.n)]
	words.add_child(UI.rich(UI.mark(terms, red), 26, tx, UI.INK))
	var who := Control.new()
	who.custom_minimum_size = Vector2(370, 210)
	who.clip_contents = false
	var n: int = p.foes.size()
	for k in n:
		var im := UI.img(Art.actor(p.foes[k].id), 230 if n == 1 else 170, 210 if n == 1 else 160)
		im.position = Vector2(140 if n == 1 else 120 + k * 104, 0 if n == 1 else 50 - k * 44)
		who.add_child(im)
	var me := UI.img(Art.actor(DB.HEROES[p.hero].art + "_idle"), 190, 200)
	me.position = Vector2(-20, 14)
	who.add_child(me)
	var hd := UI.hbox(20, [words, who])
	v.add_child(hd)
	var k1 := minf(0.80 if p.hand.size() < 6 else 0.66, (w - 20) / (p.hand.size() * 258.0))
	v.add_child(UI.label(UI.T("Your hand"), 24, Color("#6b4a26"), UI.heavy))
	var h := UI.hbox(8)
	for c in p.hand:
		var cv := CardView.make(c, 0, k1)
		cv.picked.connect(func(x): Piles.inspect(x.id))
		h.add_child(cv)
	v.add_child(h)
	v.add_child(UI.label(UI.T("Next turn you draw these, in this order") if not one else UI.T("Still in the draw pile, in this order"), 24, Color("#6b4a26"), UI.heavy))
	var h2 := UI.hbox(8)
	for c in p.draw:
		var cv := CardView.make(c, 0, minf(0.52, (w - 20) / (p.draw.size() * 258.0)))
		cv.picked.connect(func(x): Piles.inspect(x.id))
		h2.add_child(cv)
	var go := UI.button(UI.T("Sign it") if not paid else UI.T("Solve it again"), func(): begin(i), {"hot": true, "size": 34, "w": 270, "h": 76})
	go.size_flags_vertical = Control.SIZE_SHRINK_END
	go.name = "Sign"
	if p.draw.size() <= 5:
		h2.add_child(UI.spacer(1, maxf(10, w - p.draw.size() * 138 - 300)))
		h2.add_child(go)
		v.add_child(h2)
	else:
		v.add_child(h2)
		go.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		v.add_child(go)
	side.add_child(v)
	if stamp != null: stamp.queue_free()
	stamp = null
	if paid:
		stamp = UI.stamp(UI.T("Paid"), Color("#b3301a"), 78)
		add_child(stamp)
	layout()
	layout.call_deferred()
	if App.still(): return
	side.pivot_offset = side.size * Vector2(0.5, 0.0)
	side.rotation = 0.012
	side.modulate.a = 0.0
	var t := side.create_tween().set_parallel(true)
	t.tween_property(side, "rotation", 0.0, 0.24).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_property(side, "modulate:a", 1.0, 0.12)
	if stamp != null:
		stamp.scale = Vector2(1.7, 1.7)
		stamp.modulate.a = 0.0
		var s := stamp.create_tween()
		s.tween_interval(0.16)
		s.tween_property(stamp, "modulate:a", 0.86, 0.05)
		s.parallel().tween_property(stamp, "scale", Vector2.ONE, 0.13).set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_IN)
static func begin(i: int) -> void:
	App.begin_trial(i)
	App.main.go("combat", {"fresh": true})
