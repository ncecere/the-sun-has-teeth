extends Screen
## The island: a diorama that fills in as people are remembered.
const SPOT := {"breakwater": Vector2(0.265, 0.575), "mirror": Vector2(0.43, 0.555), "gardener": Vector2(0.575, 0.565), "astronomer": Vector2(0.752, 0.555), "puller": Vector2(0.882, 0.575)}
## Where each home stands in the painting, and how far its patch of memory reaches.
const AT := {"breakwater": Vector3(0.195, 0.47, 1.0), "mirror": Vector3(0.385, 0.45, 1.05), "gardener": Vector3(0.61, 0.46, 1.1), "astronomer": Vector3(0.815, 0.40, 0.72), "puller": Vector3(0.893, 0.47, 0.66)}
const HOME := {"breakwater": "Harbor house", "mirror": "Glass workshop", "gardener": "Walled garden", "astronomer": "Observatory", "puller": "The surgery"}
var stage: StageView
var people := {}
var signs := {}
var lights: Lights
var info: PanelContainer
func _ready() -> void:
	stage = backdrop("hub")
	Sound.music("island", "calm")
	lights = Lights.new()
	lights.host = self
	add_child(UI.full(lights))
	var p: Dictionary = App.profile
	_remember()
	for id in DB.HERO_ORDER:
		if App.demo and not id in ["breakwater", "mirror"]: continue
		if Meta.is_open(p, id, App.demo):
			var a := Actor.make(DB.HEROES[id].art, 168, 1.0 if SPOT[id].x < 0.5 else -1.0)
			if SPOT[id].x >= 0.5: a.scale.x = -1
			add_child(a)
			a.modulate = Color(1.22, 1.18, 1.14)
			a.mat.set_shader_parameter("trim", 1.5)
			a.mat.set_shader_parameter("rim", Color("#071013"))
			people[id] = a
		var b := UI.button(UI.T(HOME[id]) if Meta.is_open(p, id, App.demo) else "?", func(): _home(id), {"size": 23})
		App.tip(b, func(): return _tip(id))
		add_child(b)
		signs[id] = b
	var ti := UI.title(UI.T("The island nobody remembers") if p.wins.size() < 5 else UI.T("The island, remembered"), 56, UI.BONE)
	UI.outline(ti, 14)
	add_child(ti)
	ti.position = Vector2(48, 26)
	var n: int = p.wins.size()
	var sub := UI.label((UI.T("%d of 5 homes returned.") % n) + ("  " + UI.T("A way into the sun is open.") if Meta.secret_open(p) else "  " + UI.T("Three open the way into the sun.")), 27, UI.SUN, UI.bold)
	UI.outline(sub, 9)
	add_child(sub)
	sub.position = Vector2(50, 100)
	var bar := UI.vbox(14)
	var r1 := UI.hbox(16)
	r1.alignment = BoxContainer.ALIGNMENT_CENTER
	if App.run != null: r1.add_child(UI.button("%s  %s, %s" % [UI.T("Back to sea"), DB.HEROES[App.run.s.hero].name, DB.REGIONS[App.run.region()].name], func(): App.main.resume(), {"hot": true, "size": 32, "h": 74}))
	r1.add_child(UI.button(UI.T("Set sail"), _sail, {"hot": App.run == null, "size": 32, "h": 74, "w": 260}))
	bar.add_child(r1)
	var r2 := UI.hbox(12)
	r2.alignment = BoxContainer.ALIGNMENT_CENTER
	if not App.demo:
		r2.add_child(UI.button(UI.T("Daily voyage"), _daily))
		r2.add_child(UI.button(UI.T("Custom voyage"), func(): App.main.go("custom")))
		r2.add_child(UI.button(UI.T("Contracts"), func(): App.main.go("contracts")))
	r2.add_child(UI.button(UI.T("Codex"), func(): App.main.go("codex")))
	r2.add_child(UI.button(UI.T("Achievements"), func(): App.main.go("feats")))
	r2.add_child(UI.button(UI.T("Settings"), func(): Pause.settings()))
	r2.add_child(UI.button(UI.T("Title"), func(): App.main.go("title")))
	bar.add_child(r2)
	add_child(bar)
	UI.at(bar, Control.PRESET_CENTER_BOTTOM, Vector2(0, -34))
	back_cb = func(): App.main.go("title")
	layout()
	for m in App.new_marks:
		if m[0] == "island": App.main.toast(UI.T("On the island: %s.") % Meta.ISLAND[m[1]][m[2]].to_lower())
	App.new_marks.clear()
## Fights won paint a home back from its doorstep outward; bringing its owner home finishes it. New work is seen happening.
func _remember() -> void:
	var now := PackedVector3Array()
	var old := PackedVector3Array()
	for id in DB.HERO_ORDER:
		var a: float = 1.0 if App.profile.wins.has(id) else (Meta.step(App.profile, id) * 0.15 if Meta.is_open(App.profile, id, App.demo) else 0.0)
		now.append(Vector3(AT[id].x, AT[id].y, a * AT[id].z))
		old.append(Vector3(AT[id].x, AT[id].y, minf(a * AT[id].z, float(App.profile.get("island_seen", {}).get(id, 0.0)))))
	stage.remember(now if App.still() else old)
	var seen := {}
	for i in 5: seen[DB.HERO_ORDER[i]] = now[i].z
	if App.profile.get("island_seen", {}) == seen: return
	App.profile["island_seen"] = seen
	App.save_profile()
	if App.still(): return
	var t := create_tween()
	t.tween_interval(0.5)
	t.tween_method(func(u: float):
		var m := PackedVector3Array()
		for i in 5: m.append(old[i].lerp(now[i], u))
		stage.remember(m), 0.0, 1.0, 1.8).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	Sound.sfx("relic")
func first_focus() -> Control:
	for c in find_children("*", "Button", true, false): if c.text.begins_with(UI.T("Back to sea")) or c.text == UI.T("Set sail"): return c
	return null
func layout() -> void:
	for id in signs:
		var s: Vector2 = SPOT[id]
		var x := size.x * 0.5 + (s.x - 0.5) * size.y * 16.0 / 9.0
		if people.has(id): people[id].position = Vector2(x, size.y * s.y + 52)
		signs[id].reset_size()
		signs[id].position = Vector2(x - signs[id].size.x / 2, size.y * s.y + 58)
func _tip(id: String) -> String:
	var p: Dictionary = App.profile
	if not Meta.is_open(p, id, App.demo): return "[b]%s[/b]\n%s" % [UI.T("Someone you have not met"), UI.T(Meta.how_to_open(id))]
	var h := Meta.hero(p, id)
	var st := Meta.step(p, id)
	var s := "[b][color=#f7ac39]%s[/color][/b]\n%s" % [DB.HEROES[id].name, UI.T("Voyages finished: %d. Highest rank open: %d.") % [h.wins, h.rank]]
	if st < 5: s += "\n" + UI.T("%d more fights won brings: %s, and two new cards.") % [Meta.STEPS[st] - h.credits, Meta.ISLAND[id][st].to_lower()]
	return s
## A home and the person it belongs to. The house comes back from the left as fights are won.
func _home(id: String) -> void:
	var p: Dictionary = App.profile
	var h: Dictionary = DB.HEROES[id]
	var open := Meta.is_open(p, id, App.demo)
	var box := UI.paper({"pad": [54, 44]})
	var v := UI.vbox(12)
	v.custom_minimum_size.x = 1180
	var pic := HomePic.new()
	pic.at = Vector2(AT[id].x, AT[id].y)
	var st := Meta.step(p, id) if open else 0
	pic.back = (1.0 if p.wins.has(id) else st * 0.18) if open else 0.0
	v.add_child(pic)
	if open:
		var a := Actor.make(h.art, 268, 1.0)
		a.position = Vector2(150, 288)
		pic.add_child(a)
	else:
		v.add_child(UI.title(UI.T("An empty doorway"), 48, UI.RED))
		v.add_child(UI.label(UI.T(Meta.how_to_open(id)), 28, UI.INK))
	if open:
		var head := UI.hbox(24)
		head.add_child(UI.title("%s, %s" % [h.name, h.title], 48, UI.RED))
		var cnt := UI.label(UI.T("%d fights won as %s") % [Meta.hero(p, id).credits, h.name], 26, UI.INK, UI.bold)
		cnt.size_flags_vertical = Control.SIZE_SHRINK_END
		head.add_child(cnt)
		v.add_child(head)
		var tab := Meta.mastery_table()
		var row := UI.hbox(14)
		for i in 5:
			var on := i < st
			var col := UI.vbox(6)
			col.custom_minimum_size.x = 225
			var name := UI.label(UI.T(Meta.ISLAND[id][i]) if on or i == st else UI.T("Something not here yet"), 24, UI.INK if on else Color(UI.INK, 0.55), UI.heavy, {"wrap": 225})
			name.custom_minimum_size.y = UI.fs(60)
			col.add_child(UI.label(("%d" if on else UI.T("at %d fights")) % Meta.STEPS[i], 24, UI.RED if on else Color(UI.INK, 0.5), UI.head))
			col.add_child(name)
			var pair := UI.hbox(6)
			for c in tab[id].slice(i * 2, i * 2 + 2):
				var cv := CardView.make(c, 0, 0.43)
				cv.picked.connect(func(x): Piles.inspect(x.id))
				if not on: cv.modulate = Color(0.55, 0.52, 0.5, 0.75)
				pair.add_child(cv)
			col.add_child(pair)
			row.add_child(col)
		v.add_child(row)
		v.add_child(UI.label(UI.T("Cards on this list join your drafts at each step. They are different, not stronger."), 24, UI.INK, null, {"wrap": 1100}))
	v.add_child(UI.button(UI.T("Close"), App.main.close_modal))
	box.add_child(v)
	App.main.open_modal(box)

## A strip of the island painting around one house: as it is now, and as it was, meeting at a burning seam.
class HomePic extends Control:
	var at := Vector2(0.5, 0.5)
	var back := 0.0
	var shown := 0.0
	var clock := 0.0
	func _ready() -> void:
		custom_minimum_size = Vector2(1180, 300)
		clip_contents = true
		texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		if App.still(): shown = back
		else: create_tween().tween_property(self, "shown", back, 1.1).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT).set_delay(0.2)
	func _process(dt: float) -> void:
		if not App.still(): clock += dt
		queue_redraw()
	func _draw() -> void:
		var full := Art.scene("hub")
		var ruin := Art.scene("hub_ruin")
		if full == null or ruin == null: return
		var ts := full.get_size()
		var w := ts.x * 0.46
		var r := Rect2(clampf(at.x * ts.x - w * 0.5, 0, ts.x - w), 0, w, w * size.y / size.x)
		r.position.y = clampf(at.y * ts.y - r.size.y * 0.55, 0, ts.y - r.size.y)
		var k := ruin.get_size() / ts
		draw_texture_rect_region(ruin, Rect2(Vector2.ZERO, size), Rect2(r.position * k, r.size * k), Color(0.78, 0.84, 0.86))
		var x := size.x * shown
		if x > 1:
			# a torn edge, not a ruled one
			var top := PackedVector2Array()
			for i in 13: top.append(Vector2(clampf(x + sin(i * 2.3) * 14 + sin(i * 5.1 + clock * 1.5) * 4, 3.0, size.x) if shown < 0.999 else size.x, size.y * i / 12.0))
			var q := PackedVector2Array([Vector2.ZERO])
			q.append_array(top)
			q.append(Vector2(0, size.y))
			var uv := PackedVector2Array()
			for v in q: uv.append((r.position + v / size * r.size) / ts)
			draw_colored_polygon(q, Color.WHITE, uv, full)
			if shown < 0.999:
				draw_polyline(top, Color(UI.SUN, 0.35), 16)
				draw_polyline(top, UI.SUN, 5)
		draw_rect(Rect2(Vector2.ZERO, size), UI.INK, false, 7)

func _sail() -> void:
	if App.run != null: App.main.ask(UI.T("Leave the voyage at sea?"), UI.T("%s is still out there. A new voyage replaces that one.") % DB.HEROES[App.run.s.hero].name, UI.T("New voyage"), func(): App.main.go("heroes"), UI.T("Go back"), true)
	else: App.main.go("heroes")
func _daily() -> void:
	var d := Meta.daily()
	var best: int = App.profile.daily.get(d.seed, 0)
	var m: Array = Run.MODS[d.mods[0]]
	App.main.ask(UI.T("Daily voyage"), UI.T("%s as %s, rank %d.\n%s: %s\n\nEvery card is in the draft pool. Seed %s.\n%s") % [d.seed.substr(0, 10), DB.HEROES[d.hero].name, d.rank, m[0], m[1], d.seed, UI.T("Your best today: %d.") % best if best > 0 else UI.T("No score yet today. Scores stay on this computer.")] + ("\n\n" + UI.T("This replaces your voyage at sea.") if App.run != null else ""), UI.T("Sail"), func():
		App.sail(d, func(): App.main.go("chart", {"fresh": true})))
class Lights extends Control:
	var host
	var clock := 0.0
	func _ready() -> void: mouse_filter = Control.MOUSE_FILTER_IGNORE
	func _process(dt: float) -> void:
		if not App.still(): clock += dt
		queue_redraw()
	func _draw() -> void:
		var p: Dictionary = App.profile
		for id in host.SPOT:
			var s: Vector2 = host.SPOT[id]
			var c := Vector2(size.x * 0.5 + (s.x - 0.5) * size.y * 16.0 / 9.0, size.y * s.y)
			var won: bool = p.wins.has(id)
			var st := Meta.step(p, id)
			if not won: # still half forgotten
				for i in 5: draw_circle(c + Vector2(0, -40), 150 - i * 26, Color(0.02, 0.07, 0.09, 0.10))
			for i in st:
				var q := c + Vector2(-86 + i * 43, 12 + 9 * sin(i * 2.0))
				var f := 0.8 + 0.2 * sin(clock * (4.0 + i) + i * 2.0)
				draw_circle(q, 22 * f, Color(1, 0.6, 0.2, 0.18))
				draw_circle(q, 5, Color(1, 0.86, 0.5, f))
			if won:
				for i in 4: draw_circle(c + Vector2(0, -60), 130 - i * 28, Color(1, 0.62, 0.25, 0.045 + 0.012 * sin(clock * 1.7 + s.x * 9)))
				# chimney smoke
				for i in 7:
					var u := fmod(clock * 0.16 + i / 7.0, 1.0)
					draw_circle(c + Vector2(22 + sin(u * 5 + i) * 14 + u * 40, -118 - u * 130), 5 + u * 17, Color(0.85, 0.85, 0.78, 0.17 * (1 - u)))
