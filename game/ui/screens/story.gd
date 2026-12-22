extends Screen
var paper: PanelContainer
var pic: TextureRect
var frame: Panel
var clock := 0.0
func _ready() -> void:
	backdrop(DB.REGIONS[run().region()].chart, 0.72)
	Sound.music(run().region(), "calm")
	frame = Panel.new()
	frame.add_theme_stylebox_override("panel", CutBox.make(UI.INK, Color("#a8622a"), {"width": 6.0, "rough": 9.0, "notch": 26.0, "shadow": Vector2(0, 14)}))
	add_child(frame)
	var clip := Control.new()
	clip.clip_contents = true
	clip.name = "Clip"
	add_child(clip)
	pic = UI.img(Art.event(run().s.story.id), 900, 600, TextureRect.STRETCH_KEEP_ASPECT_COVERED)
	clip.add_child(pic)
	paper = UI.panel({"fill": UI.PAPER, "edge": UI.INK, "pad": [42, 32], "notch": 22.0})
	add_child(paper)
	vitals()
	back_cb = func(): Pause.open()
	build(true)
func layout() -> void:
	var w := minf(size.x * 0.46, 880)
	frame.position = Vector2(50, 150)
	frame.size = Vector2(w, w * 0.72)
	var c: Control = get_node("Clip")
	c.position = frame.position + Vector2(14, 14)
	c.size = frame.size - Vector2(28, 28)
	paper.reset_size()
	paper.position = Vector2(frame.position.x + w + 26, maxf(112, (size.y - paper.size.y) * 0.5 + 40))
func _process(dt: float) -> void:
	if not App.still(): clock += dt
	var c: Control = get_node("Clip")
	# a slow drift across the picture
	pic.size = c.size * 1.08
	pic.position = -c.size * 0.04 + Vector2(sin(clock * 0.11), cos(clock * 0.09)) * c.size * 0.035
func build(first: bool = false) -> void:
	UI.clear(paper)
	var st: Dictionary = run().s.story
	var e: Dictionary = DB.events[st.id]
	var w := size.x - minf(size.x * 0.46, 880) - 50 - 26 - 40 - 90
	w = minf(w, 860)
	var v := UI.vbox(14)
	paper.add_child(v)
	v.add_child(UI.title(UI.T(e.name), 54, Color("#8f2413")))
	if st.result != "":
		v.add_child(UI.label(UI.T(st.result), 30, UI.INK, UI.body, {"wrap": w}))
		if st.reveal: v.add_child(UI.rich(UI.T("[b]%s[/b] waits at the end of this road. Its first turns: %s") % [run().boss_ahead().name, "; ".join(run().boss_ahead().patterns[0].map(func(r): return Piles.tiles_text(r)))], 25, w, UI.INK))
		v.add_child(UI.button(UI.T("Go on"), func():
			App.act({"t": "leave"})
			App.main.resume(), {"hot": true}))
	else:
		v.add_child(UI.label(UI.T(e.text), 29, UI.INK, UI.body, {"wrap": w}))
		for i in e.options.size():
			var o: Dictionary = e.options[i]
			var why := run().req_ok(o)
			_choice(v, w, UI.T(o.label), App.run.option_text(o) if why == "" else UI.T(why), why != "", func(): _opt(i))
		if st.basic_heal: _choice(v, w, UI.T("Sit a while"), UI.T("Heal %d HP.") % ceili(run().s.max_hp * 0.1), false, func(): _opt(-2))
		_choice(v, w, UI.T("Walk on"), UI.T("Nothing happens."), false, func(): _opt(-1))
		var d := UI.button(UI.T("Look closer"), func():
			App.main.ask(UI.T(e.name), UI.T(e.detail), UI.T("Go back"), func(): pass, UI.T("Close")), {"size": 23})
		d.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		v.add_child(d)
	layout.call_deferred()
	if first: deal([paper], Vector2(60, 0))
	App.main.focus_first.call_deferred()
func _choice(v: VBoxContainer, w: float, name: String, cost: String, off: bool, cb: Callable) -> void:
	var b := UI.button("", cb)
	b.disabled = off
	var h := UI.vbox(0, [UI.label(name, 29, UI.BONE if not off else Color("#7f8f86"), UI.heavy), UI.rich(UI.mark(cost, "#ffc55e") if not off else cost, 24, w - 70, UI.BONE if not off else Color("#9aa79f"))])
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(h)
	h.position = Vector2(26, 9)
	h.resized.connect(func(): b.custom_minimum_size = Vector2(w, h.size.y + 20))
	b.custom_minimum_size = Vector2(w, 88)
	v.add_child(b)
func _opt(i: int) -> void:
	var e := App.act({"t": "option", "i": i})
	if e != "":
		App.main.say(e)
		return
	Sound.sfx("page")
	if run().s.phase == "combat":
		App.main.resume({"fresh": true})
		return
	Picks.run_pick(func(): build(true))
