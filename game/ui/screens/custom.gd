extends Screen
var pick := "breakwater"
var rank := 0
var mods: Array = []
var regs := ["salt", "orchard", "noon"]
var seed_e: LineEdit
var box: PanelContainer
func _ready() -> void:
	backdrop("stage_salt_3", 0.6)
	Sound.music("island", "calm")
	box = UI.panel({"pad": [34, 18]})
	add_child(box)
	back_button(func(): App.main.go("hub"))
	build()
func layout() -> void:
	box.reset_size()
	box.position = ((size - box.size) / 2 - Vector2(0, 30)).max(Vector2(20, 12))
func _row(list: Array, cur: Variant, cb: Callable) -> HFlowContainer:
	var h := HFlowContainer.new()
	h.custom_minimum_size.x = 1000
	for x in list:
		var on: bool = (x[0] in cur) if cur is Array else x[0] == cur
		var b := UI.button(UI.T(x[1]), func():
			cb.call(x[0])
			build(), {"size": 25})
		if on:
			b.add_theme_color_override("font_color", UI.INK)
			b.add_theme_color_override("font_hover_color", UI.INK)
			b.add_theme_color_override("font_focus_color", UI.INK)
			b.add_theme_stylebox_override("normal", CutBox.make(UI.SUN, UI.INK, {"pad": [26, 11], "width": 3.0, "rough": 3.0, "notch": 9.0}))
			b.add_theme_stylebox_override("hover", CutBox.make(Color("#ffc55e"), UI.INK, {"pad": [26, 11], "width": 3.0, "rough": 3.0, "notch": 9.0}))
		var pic: Texture2D = Art.actor(DB.HEROES[x[0]].art + "_idle") if x[0] is String and DB.HEROES.has(x[0]) else (Art.scene(DB.REGIONS[x[0]].stages[1]) if x[0] is String and DB.REGIONS.has(x[0]) else null)
		if pic != null:
			var face: bool = DB.HEROES.has(x[0])
			b.text = ""
			b.custom_minimum_size = Vector2(150, 132) if face else Vector2(330, 92)
			var im := UI.img(pic, 150 if face else 316, 100 if face else 78, TextureRect.STRETCH_KEEP_ASPECT_CENTERED if face else TextureRect.STRETCH_KEEP_ASPECT_COVERED)
			im.clip_contents = true
			im.position = Vector2(0, 4) if face else Vector2(7, 7)
			im.modulate = Color.WHITE if on else (Color(0.62, 0.68, 0.7) if face else Color(0.5, 0.55, 0.58))
			b.add_child(im)
			var band := ColorRect.new()
			band.color = Color(UI.INK, 0.82)
			band.mouse_filter = Control.MOUSE_FILTER_IGNORE
			band.size = Vector2(b.custom_minimum_size.x - 14, 32)
			band.position = Vector2(7, b.custom_minimum_size.y - 39)
			b.add_child(band)
			var nl := UI.outline(UI.label(UI.T(x[1]), 25, UI.BONE, UI.heavy, {"center": true}), 9)
			b.add_child(nl)
			nl.size = Vector2(b.custom_minimum_size.x, 34)
			nl.position = Vector2(0, b.custom_minimum_size.y - 38)
		if x.size() > 2: App.tip(b, UI.T(x[2]))
		b.name = "c_%s" % str(x[0])
		h.add_child(b)
	return h
func build() -> void:
	var f := get_viewport().gui_get_focus_owner()
	var keep: String = String(f.name) if f != null else ""
	var sd := seed_e.text if seed_e != null and is_instance_valid(seed_e) else ""
	UI.clear(box)
	var g := UI.grid(2, 10)
	g.add_theme_constant_override("h_separation", 26)
	var add := func(name: String, c: Control):
		var l := UI.label(UI.T(name), 28, UI.TEAL, UI.heavy)
		l.custom_minimum_size.x = 170
		g.add_child(l)
		g.add_child(c)
	add.call("Pilgrim", _row(DB.HERO_ORDER.filter(func(h): return Meta.is_open(App.profile, h)).map(func(h): return [h, DB.HEROES[h].name, DB.HEROES[h].passive]), pick, func(x): pick = x))
	add.call("Rank", _row(range(0, 11).map(func(i): return [i, str(i), Meta.RANKS[i]]), rank, func(x): rank = x))
	add.call("First region", _row([["salt", "Salt Roads"], ["market", "The Hanging Market"]], regs[0], func(x): regs[0] = x))
	add.call("Second", _row([["orchard", "Orchard of Glass"], ["marsh", "The Paper Marsh"]], regs[1], func(x): regs[1] = x))
	add.call("Third", _row([["noon", "Palace of Noon"], ["under", "The Night Underneath"]], regs[2], func(x): regs[2] = x))
	add.call("Rules", _row(Run.MODS.keys().map(func(k): return [k, Run.MODS[k][0], Run.MODS[k][1]]), mods, func(x): if mods.has(x): mods.erase(x) else: mods.append(x)))
	seed_e = LineEdit.new()
	seed_e.placeholder_text = UI.T("Leave empty for a new one")
	seed_e.text = sd
	seed_e.custom_minimum_size.x = 420
	add.call("Seed", UI.hbox(0, [seed_e]))
	var v := UI.vbox(18, [UI.title(UI.T("Custom voyage"), 56, UI.SUN), g])
	var txt := []
	for m in mods: txt.append("[b]%s.[/b] %s" % [UI.T(Run.MODS[m][0]), UI.T(Run.MODS[m][1])])
	v.add_child(UI.rich("  ".join(txt) if not txt.is_empty() else UI.T("No special rules. Fights still count toward mastery, but custom voyages do not open ranks."), 25, 1180, UI.DIM))
	var go := UI.button(UI.T("Sail"), _go, {"hot": true, "size": 34, "w": 280})
	go.size_flags_horizontal = Control.SIZE_SHRINK_END
	v.add_child(go)
	box.add_child(v)
	layout.call_deferred()
	if keep != "":
		var c = box.find_child(keep, true, false)
		if c is Control: c.grab_focus.call_deferred()
func _go() -> void:
	var s := seed_e.text.strip_edges()
	if s == "": s = load("res://game/ui/screens/heroes.gd")._word_seed()
	var start := func():
		App.sail({"hero": pick, "seed": s, "rank": rank, "mods": mods.duplicate(), "mode": "custom", "regions": regs.duplicate()}, func(): App.main.go("chart", {"fresh": true}))
	if App.run != null: App.main.ask(UI.T("Leave the voyage at sea?"), UI.T("This replaces the voyage you have under way."), UI.T("Sail"), start, UI.T("Go back"), true)
	else: start.call()
