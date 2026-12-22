class_name Pause
## Pause menu and the settings book.
static func open() -> void:
	if App.main.modal_open(): return
	var p := UI.panel()
	var v := UI.vbox(12, [UI.title(UI.T("Paused"), 58, UI.SUN, {"center": true})])
	if App.run != null and App.trial < 0:
		var s: Dictionary = App.run.s
		v.add_child(UI.label("%s, rank %d" % [DB.HEROES[s.hero].name, s.rank], 26, UI.DIM, UI.bold, {"center": true}))
		v.add_child(UI.label(UI.T("Seed %s") % s.seed, 24, UI.DIM, null, {"center": true}))
	v.add_child(UI.button(UI.T("Return"), App.main.close_modal, {"w": 440, "hot": true}))
	v.add_child(UI.button(UI.T("Settings"), func(): settings()))
	v.add_child(UI.button(UI.T("Words of the trade"), func(): Piles.glossary()))
	if not App.main.notices.is_empty(): v.add_child(UI.button(UI.T("Recent notices"), func():
		var q := UI.panel()
		var w := UI.vbox(12, [UI.title(UI.T("Recent notices"), 46, UI.SUN)])
		for x in App.main.notices: w.add_child(UI.label("-  " + x, 26, UI.BONE, null, {"wrap": 900}))
		w.add_child(UI.button(UI.T("Close"), App.main.close_modal))
		q.add_child(w)
		App.main.open_modal(q)))
	if App.trial >= 0:
		v.add_child(UI.button(UI.T("Start over"), func(): App.main.screen._trial_again()))
		v.add_child(UI.button(UI.T("Leave this contract"), func(): App.main.screen._trial_leave()))
	elif App.run != null and App.run.s.phase != "over":
		v.add_child(UI.button(UI.T("Save and go to the island"), func(): App.main.go("hub")))
		v.add_child(UI.button(UI.T("Abandon voyage"), func(): App.main.ask(UI.T("Abandon this voyage?"), UI.T("The run ends here. It will not count as an attempt."), UI.T("Abandon"), func():
			App.act({"t": "abandon"})
			App.main.go("end"), UI.T("Keep going"), true), {"danger": true}))
	v.add_child(UI.button(UI.T("Quit to desktop"), func(): App.quit()))
	p.add_child(v)
	App.main.open_modal(p)

static func settings() -> void:
	var b := Book.new()
	App.main.open_modal(b)

## Shown once, before anything moves or makes a noise.
static func first() -> void:
	var b := Book.new()
	b.first = true
	App.main.open_modal(b)

class Book extends PanelContainer:
	var first := false
	var tabs := ["Play", "Look", "Sound", "Controls"]
	var tab := 0
	var body: VBoxContainer
	var bar: HBoxContainer
	var listening := ""
	var listen_b: Button
	func _ready() -> void: build()
	func first_focus() -> Control: return find_child("Begin", true, false) if first else bar.get_child(tab)
	func build() -> void:
		UI.clear(self)
		if first:
			_first()
			return
		var v := UI.vbox(16)
		var top := UI.hbox(14, [UI.title(UI.T("Settings"), 52, UI.SUN), UI.spacer(1, 30)])
		bar = UI.hbox(8)
		for i in tabs.size():
			var b := UI.button(UI.T(tabs[i]), func():
				tab = i
				build()
				bar.get_child(tab).grab_focus())
			if i == tab: b.add_theme_color_override("font_color", UI.SUN)
			bar.add_child(b)
		top.add_child(bar)
		var sp := UI.spacer()
		top.add_child(sp)
		top.add_child(UI.button(UI.T("Close"), App.main.close_modal))
		v.add_child(top)
		body = UI.vbox(12)
		var s := UI.scroll(body)
		s.custom_minimum_size = Vector2(minf(1120, App.main.size.x - 160), minf(700, App.main.size.y - 260))
		v.add_child(s)
		add_child(v)
		match tab:
			0:
				pick("Animation speed", "speed", App.SPEEDS, "Instant shows results at once. Nothing is skipped in the rules.")
				check("Confirm each Feed", "confirm_feed", "Shows what you lose and gain before you commit. A lethal Feed always asks.")
				check("Warn about unused plays", "end_warn", "Asks before ending a turn with a ready Memory or a deadly forecast.")
				check("Coaching hints", "hints", "Short notes in your first fights.")
				check("Hold to end turn (controller)", "hold_end", "Hold the right trigger instead of tapping it.")
				check("Mute when in the background", "mute_blur", "")
			1:
				pick("Text size", "text_scale", ["100%", "115%", "130%", "150%"], "", [1.0, 1.15, 1.3, 1.5])
				check("High contrast", "high_contrast", "Solid black panels and bright edges.")
				pick("Suit colors", "palette", ["Red, teal, gold", "Pink, blue, yellow"], "Suits always keep their own shape and name.")
				check("Reduced motion", "reduced_motion", "Stops drifting scenery, breathing figures and parallax.")
				check("Softer flashes", "reduced_flash", "")
				check("Screen shake", "shake", "")
				check("Large pointer", "large_cursor", "")
				pick("Window", "mode", ["Window", "Borderless", "Fullscreen"], "")
				pick("Window size", "res", App.RES.map(func(r): return "%d x %d" % [r.x, r.y] if r.x > 0 else "As is"), "")
				check("Vertical sync", "vsync", "")
				pick("Frame limit", "fps", ["None", "30", "60", "120", "144", "240"], "")
				check("Show frame rate", "show_fps", "")
				if OS.is_debug_build(): pick("Language", "locale", ["English", "Stretched test text"], "The second option is a layout test for translators.", ["en", "pseudo"])
			2:
				for x in [["Everything", "master"], ["Music", "music"], ["Ambience", "ambience"], ["Effects", "sfx"]]: slide(x[0], x[1])
				body.add_child(UI.label(UI.T("Every sound cue also has a picture or a word. The game is fully playable in silence."), 25, UI.DIM, null, {"wrap": 1000}))
			3:
				body.add_child(UI.label(UI.T("Select an action, then press a key or a controller button."), 25, UI.DIM))
				for a in App.KEYS: rebind(a)
				body.add_child(UI.rich(UI.T("Fixed: number keys pick a card, arrows move, Enter confirms. On a controller the D-pad moves, A confirms and the right trigger ends the turn."), 24, 1000, UI.DIM))
				body.add_child(UI.button(UI.T("Restore default controls"), func():
					App.settings.keys = {}
					App.bind_keys()
					App.save_settings()
					build()))
	func _first() -> void:
		var v := UI.vbox(18, [UI.title(UI.T("Before you sail"), 52, UI.SUN), UI.label(UI.T("Four things worth setting now. All of them, and more, are in Settings later."), 26, UI.DIM, null, {"wrap": 1000})])
		body = UI.vbox(14)
		body.custom_minimum_size.x = 1040
		pick("Text size", "text_scale", ["100%", "115%", "130%", "150%"], "", [1.0, 1.15, 1.3, 1.5])
		check("Reduced motion", "reduced_motion", "Stops drifting scenery, breathing figures and parallax.")
		check("Softer flashes", "reduced_flash", "")
		slide("Volume", "master")
		v.add_child(body)
		var go := UI.button(UI.T("Begin"), App.main.close_modal, {"hot": true, "size": 32, "h": 70})
		go.name = "Begin"
		v.add_child(go)
		add_child(v)
	func line(name: String, note: String, ctl: Control) -> void:
		var h := UI.hbox(20)
		var l := UI.vbox(0, [UI.label(UI.T(name), 28, UI.BONE, UI.bold)])
		if note != "": l.add_child(UI.label(UI.T(note), 22, UI.DIM, null, {"wrap": 600}))
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		h.add_child(l)
		ctl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		h.add_child(ctl)
		body.add_child(h)
	func check(name: String, key: String, note: String) -> void:
		var b := UI.button("", func(): pass, {"w": 150})
		var paint := func():
			b.text = UI.T("On") if App.settings[key] else UI.T("Off")
			b.add_theme_color_override("font_color", UI.SUN if App.settings[key] else UI.DIM)
		b.pressed.connect(func():
			App.set_opt(key, not App.settings[key])
			paint.call())
		paint.call()
		line(name, note, b)
	func pick(name: String, key: String, names: Array, note: String, vals: Array = []) -> void:
		if vals.is_empty(): vals = range(names.size())
		var b := UI.button("", func(): pass, {"w": 330})
		var at := func() -> int:
			for i in vals.size():
				if str(vals[i]) == str(App.settings[key]) or (vals[i] is float and is_equal_approx(vals[i], float(App.settings[key]))): return i
			return 0
		var paint := func(): b.text = "<  %s  >" % UI.T(names[at.call()])
		var turn := func(d: int):
			App.set_opt(key, vals[posmod(at.call() + d, vals.size())])
			if key in ["text_scale", "high_contrast"]:
				var idx := b.get_parent().get_index()
				build()
				_refocus.call_deferred(idx)
			else: paint.call()
		b.pressed.connect(func(): turn.call(1))
		b.gui_input.connect(func(e):
			if e.is_action_pressed("ui_left"):
				turn.call(-1)
				b.accept_event()
			elif e.is_action_pressed("ui_right"):
				turn.call(1)
				b.accept_event())
		paint.call()
		line(name, note, b)
	func _refocus(i: int) -> void:
		if i < body.get_child_count(): body.get_child(i).get_child(1).grab_focus()
	func slide(name: String, key: String) -> void:
		var h := UI.hbox(14)
		var s := HSlider.new()
		s.custom_minimum_size = Vector2(400, 40)
		s.max_value = 100
		s.step = 5
		s.value = App.settings[key]
		var l := UI.label(str(App.settings[key]), 28, UI.SUN, UI.heavy, {"right": true})
		l.custom_minimum_size.x = 60
		s.value_changed.connect(func(v):
			App.settings[key] = int(v)
			l.text = str(int(v))
			Sound.volumes()
			if key != "music": Sound.sfx("guard"))
		s.drag_ended.connect(func(_x): App.save_settings())
		s.focus_exited.connect(func(): App.save_settings())
		h.add_child(s)
		h.add_child(l)
		line(name, "", h)
	func rebind(a: String) -> void:
		var h := UI.hbox(10)
		for pad in [false, true]:
			var was := App.pad
			App.pad = pad
			var b := UI.button(App.key_name(a), func(): pass, {"w": 170})
			App.pad = was
			b.pressed.connect(func():
				listening = ("pad_" if pad else "") + a
				listen_b = b
				b.text = UI.T("Press..."))
			h.add_child(b)
		line(App.KEYS[a][0], "", h)
	func _input(e: InputEvent) -> void:
		if listening == "": return
		var is_pad := listening.begins_with("pad_")
		var code := -1
		if e is InputEventKey and e.pressed:
			if e.keycode == KEY_ESCAPE and listening != "menu":
				listening = ""
				build()
				get_viewport().set_input_as_handled()
				return
			if not is_pad: code = e.keycode
		elif e is InputEventJoypadButton and e.pressed and is_pad: code = e.button_index
		if code < 0: return
		get_viewport().set_input_as_handled()
		if not is_pad and code in [KEY_ENTER, KEY_UP, KEY_DOWN, KEY_LEFT, KEY_RIGHT] or is_pad and code == JOY_BUTTON_A:
			App.toast.emit(UI.T("That one is reserved for moving and confirming."), null)
			return
		# swap with whatever used it
		for o in App.KEYS:
			var ok = ("pad_" if is_pad else "") + o
			var cur: int = int(App.settings.keys.get(ok, (App.KEYS[o][2] if is_pad else App.KEYS[o][1]).front() if not (App.KEYS[o][2] if is_pad else App.KEYS[o][1]).is_empty() else -1))
			if cur == code and ok != listening:
				App.settings.keys[ok] = int(App.settings.keys.get(listening, (App.KEYS[listening.trim_prefix("pad_")][2] if is_pad else App.KEYS[listening][1]).front() if not (App.KEYS[listening.trim_prefix("pad_")][2] if is_pad else App.KEYS[listening.trim_prefix("pad_")][1]).is_empty() else KEY_NONE))
		App.settings.keys[listening] = code
		listening = ""
		App.bind_keys()
		App.save_settings()
		build()
