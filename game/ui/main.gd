extends Control
## Screen host: transitions, modals, tooltips, toasts and focus memory.
const SCREENS := {"title": "title", "slots": "slots", "hub": "hub", "heroes": "heroes", "chart": "chart", "combat": "combat", "reward": "reward", "shop": "shop", "refuge": "refuge", "story": "story", "bargain": "bargain", "gate": "gate", "end": "end", "codex": "codex", "feats": "feats", "contracts": "contracts", "custom": "custom", "credits": "credits", "intro": "intro"}
var holder: Control
var modals: Control
var tips: Control
var toasts: VBoxContainer
var note: PanelContainer
var jaws: Jaws
var screen: Control
var current := ""
var going := false
var tip_for: Control = null
var tip_box: PanelContainer
var tip_wait := 0.0
var fps: Label
var focus_stack: Array = []

func _ready() -> void:
	App.main = self
	UI.full(self)
	theme = UI.theme
	holder = Control.new()
	add_child(UI.full(holder))
	modals = Control.new()
	modals.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(UI.full(modals))
	tips = Control.new()
	tips.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tips.z_index = 200
	modals.z_index = 150  # over the hand and everything thrown across the stage
	add_child(UI.full(tips))
	toasts = UI.vbox(10)
	toasts.mouse_filter = Control.MOUSE_FILTER_IGNORE
	toasts.z_index = 190
	toasts.alignment = BoxContainer.ALIGNMENT_END
	add_child(toasts)
	toasts.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	toasts.offset_left = 30
	toasts.offset_top = 104
	toasts.offset_right = -30
	toasts.offset_bottom = -112  # above the Back button
	jaws = Jaws.new()
	jaws.z_index = 180
	add_child(UI.full(jaws))
	fps = UI.label("", 20, UI.TEAL)
	fps.position = Vector2(8, 4)
	fps.z_index = 210
	add_child(fps)
	App.toast.connect(toast)
	App.settings_changed.connect(func(): theme = UI.theme)
	get_viewport().size_changed.connect(func(): if screen != null and screen.has_method("layout"): screen.layout())
	var args := OS.get_cmdline_user_args()
	if args.has("--smoke"): smoke.call_deferred()
	if args.has("--shots") and ResourceLoader.exists("res://game/dev/tour.gd"):
		var t: Node = load("res://game/dev/tour.gd").new()
		add_child(t)
		return
	if args.has("--check") and ResourceLoader.exists("res://game/dev/check.gd"):
		var t: Node = load("res://game/dev/check.gd").new()
		add_child(t)
		return
	show_screen("title" if App.settings.intro_seen else "intro")
	if App.save_note != "": toast(App.save_note)

func show_screen(name: String, args: Dictionary = {}) -> void:
	close_all()
	hide_tip(tip_for)
	if screen != null:
		holder.remove_child(screen)
		screen.queue_free()
		Art.trim()
	current = name
	screen = load("res://game/ui/screens/%s.gd" % SCREENS[name]).new()
	screen.set("args", args)
	holder.add_child(UI.full(screen))
	# A chart keeps its stops at the bottom and the hero page its buttons: there, notices go where nothing can be pressed.
	var high := name in ["chart", "heroes"]
	toasts.alignment = BoxContainer.ALIGNMENT_BEGIN if high else BoxContainer.ALIGNMENT_END
	toasts.offset_top = 104 if name != "heroes" else 150
	toasts.offset_bottom = -112
	if not name in ["combat", "shop", "reward", "contracts"]: flush_toasts.call_deferred()
	else:
		for p in toasts.get_children():  # one still up steps back in line
			if p.has_meta("note"): held_toasts.append(p.get_meta("note"))
			p.queue_free()
	focus_first.call_deferred()

func go(name: String, args: Dictionary = {}) -> void:
	if going: return
	if App.still() or App.t(1) == 0:
		show_screen(name, args)
		return
	going = true
	Sound.sfx("page")
	await jaws.shut()
	show_screen(name, args)
	await get_tree().process_frame
	going = false
	await jaws.part()

## The screen that matches the voyage's current phase.
func resume(args: Dictionary = {}) -> void:
	if App.run == null:
		go("hub")
		return
	go({"map": "chart", "combat": "combat", "reward": "reward", "shop": "shop", "refuge": "refuge", "story": "story", "bargain": "bargain", "gate": "gate", "over": "end"}[App.run.s.phase], args)

# ---------------------------------------------------------------- focus
func focus_first() -> void:
	if screen == null or not is_instance_valid(screen): return
	var host: Node = modals.get_child(-1) if modals.get_child_count() > 0 else screen
	if host.has_method("first_focus"):
		var c = host.first_focus()
		if usable(c):
			c.grab_focus()
			if not App.pad and c is Button: pass
			return
	var f := _find(host)
	if f == null: return
	f.grab_focus()
## Focus only ever goes to something that is there, visible and can be pressed.
func usable(c) -> bool: return c != null and is_instance_valid(c) and c is Control and c.is_inside_tree() and not c.is_queued_for_deletion() and c.is_visible_in_tree() and c.focus_mode != Control.FOCUS_NONE and not (c is BaseButton and c.disabled)
func _find(n: Node) -> Control:
	for c in n.get_children():
		if c is Control:
			if not c.visible or c is Screen.Vitals: continue
			if c.focus_mode == Control.FOCUS_ALL and not (c is BaseButton and c.disabled) and not c is ScrollContainer: return c
		var r := _find(c)
		if r != null: return r
	return null
func prompts_changed() -> void:
	if screen != null and screen.has_method("prompts"): screen.prompts()
	if App.pad and get_viewport().gui_get_focus_owner() == null: focus_first()
func pad_lost() -> void:
	toast(UI.T("Controller disconnected. The game is waiting for you."))
	if screen != null and screen.has_method("pause") and modals.get_child_count() == 0: screen.pause()

# ---------------------------------------------------------------- modals
func open_modal(m: Control, dim: float = 0.72) -> Control:
	focus_stack.append(get_viewport().gui_get_focus_owner())
	hide_tip(tip_for)
	var shell := Modal.new()
	shell.inner = m
	shell.dim = dim
	modals.add_child(UI.full(shell))
	focus_first.call_deferred()
	return shell
func close_modal() -> void:
	if modals.get_child_count() == 0: return
	var m := modals.get_child(-1)
	modals.remove_child(m)
	m.queue_free()
	hide_tip(tip_for)
	Sound.sfx("back")
	var f = focus_stack.pop_back()
	if usable(f): f.grab_focus()
	else: focus_first.call_deferred()
func close_all() -> void:
	focus_stack = []
	UI.clear(modals)
func modal_open() -> bool: return modals.get_child_count() > 0

class Modal extends Control:
	var inner: Control
	var dim := 0.72
	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_STOP
		var b := ColorRect.new()
		b.color = Color(0.01, 0.045, 0.055, dim)
		add_child(UI.full(b))
		var c := CenterContainer.new()
		add_child(UI.full(c))
		c.add_child(inner)
		if App.t(1) > 0 and not App.still():
			modulate.a = 0
			create_tween().tween_property(self, "modulate:a", 1.0, 0.12)
	func first_focus() -> Control:
		return inner.first_focus() if inner.has_method("first_focus") else null
	func _unhandled_input(e: InputEvent) -> void:
		if get_parent().get_child(-1) != self: return
		if e.is_action_pressed("menu") or e.is_action_pressed("ui_cancel"):
			get_viewport().set_input_as_handled()
			if not inner.has_meta("locked"): App.main.close_modal()

func ask(title: String, body: String, yes: String, cb: Callable, no: String = "Cancel", danger: bool = false) -> void:
	var p := UI.panel()
	var v := UI.vbox(18, [UI.title(title, 44, UI.SUN), UI.label(body, 27, UI.BONE, null, {"wrap": 720})])
	var row := UI.hbox(16)
	row.alignment = BoxContainer.ALIGNMENT_END
	row.add_child(UI.button(UI.T(no), close_modal))
	row.add_child(UI.button(UI.T(yes), func():
		close_modal()
		cb.call(), {"hot": not danger, "danger": danger}))
	v.add_child(row)
	p.add_child(v)
	open_modal(p)

# ---------------------------------------------------------------- toasts and tips
var held_toasts: Array = []
func flush_toasts() -> void:
	var l := held_toasts
	held_toasts = []
	for x in l: toast(x[0], x[1])
## Low on the left, clear of titles and buttons, on every calm screen. During a fight or at a counter they wait, so nothing covers the board or the goods.
var notices: Array = []  ## the last few, for anyone who looked away
func toast(text: String, icon: Texture2D = null) -> void:
	if notices.is_empty() or notices[0] != text: notices.push_front(text)
	if notices.size() > 12: notices.pop_back()
	if current in ["combat", "shop", "reward", "contracts"] and not text.begins_with("Controller") and not text.contains("save"):
		held_toasts.append([text, icon])
		return
	if toasts.get_child_count() > 3: toasts.get_child(0).queue_free()
	var p := UI.panel({"pad": [24, 12], "edge": UI.SUN, "fill": Color("#061417")})
	var h := UI.hbox(14)
	if icon != null: h.add_child(UI.img(icon, 52, 52))
	h.add_child(UI.label(text, 26, UI.BONE, null, {"wrap": 430 if text.length() > 34 else 0}))
	p.add_child(h)
	p.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN if current != "chart" else Control.SIZE_SHRINK_END
	toasts.add_child(p)
	p.set_meta("note", [text, icon])
	var t := p.create_tween()
	if not App.still():
		p.modulate.a = 0
		t.tween_property(p, "modulate:a", 1.0, 0.15)
	t.tween_interval(2.4 + text.length() * 0.028)
	t.tween_property(p, "modulate:a", 0.0, 0.3)
	t.tween_callback(p.queue_free)

## A short reply to something the player just tried. Only the newest one shows.
func say(text: String) -> void:
	if note != null and is_instance_valid(note): note.queue_free()
	note = UI.panel({"pad": [26, 12], "edge": UI.SUN, "fill": Color("#061417")})
	note.mouse_filter = Control.MOUSE_FILTER_IGNORE
	note.add_child(UI.label(text, 28, UI.BONE, UI.bold))
	tips.add_child(note)
	note.reset_size()
	note.position = Vector2(size.x / 2 - note.size.x / 2, size.y * 0.56)
	var t := note.create_tween()
	t.tween_interval(1.5 + text.length() * 0.025)
	t.tween_property(note, "modulate:a", 0.0, 0.25)
	t.tween_callback(note.queue_free)

func show_tip(c: Control) -> void:
	if not is_instance_valid(c) or not c.has_meta("tip"): return
	hide_tip(tip_for)
	tip_for = c
	tip_wait = 0.16
func hide_tip(c: Variant) -> void:
	if c == null or tip_for != c: return
	tip_for = null
	if tip_box != null:
		tip_box.queue_free()
		tip_box = null
func _process(dt: float) -> void:
	fps.text = "%d fps" % Engine.get_frames_per_second() if App.settings.show_fps else ""
	if App.run != null and App.run.s.phase != "over": App.run.s["played_s"] = float(App.run.s.get("played_s", 0)) + minf(dt, 0.25)
	_pin_tick(dt)
	if tip_for == null or tip_box != null: return
	if not is_instance_valid(tip_for) or not tip_for.is_visible_in_tree():
		tip_for = null
		return
	tip_wait -= dt
	if tip_wait > 0: return
	var src = tip_for.get_meta("tip")
	var s: String = src.call() if src is Callable else src
	if s == "": return
	tip_box = PanelContainer.new()
	tip_box.add_theme_stylebox_override("panel", CutBox.make(Color("#061417"), UI.SUN, {"pad": [20, 13], "width": 2.5}))
	tip_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tip_box.add_child(UI.rich(s, 24, clampf(s.length() * 6.4, 170, 470)))
	tips.add_child(tip_box)
	tip_box.reset_size()
	_place_tip.call_deferred()
## A note kept on screen while you look at something else. It is the live tip, read again as things change.
var pinned: Control = null
var pin_box: PanelContainer
var pin_wait := 0.0
func toggle_pin(c: Control = null) -> void:
	var src: Control = c if c != null else tip_for
	var same := src == null or src == pinned
	if pin_box != null: pin_box.queue_free()
	pin_box = null
	pinned = null
	Sound.sfx("page")
	if same or not src.has_meta("tip"): return
	pinned = src
	pin_box = PanelContainer.new()
	pin_box.add_theme_stylebox_override("panel", CutBox.make(Color("#061417"), UI.TEAL, {"pad": [18, 12], "width": 2.5}))
	pin_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var v := UI.vbox(4)
	v.add_child(UI.label(UI.T("Pinned") + "  [%s]" % App.key_name("pin"), 19, UI.TEAL, UI.heavy))
	v.add_child(UI.rich("", 22, 360))
	pin_box.add_child(v)
	tips.add_child(pin_box)
	pin_wait = 0.0
	hide_tip(tip_for)
func _pin_tick(dt: float) -> void:
	if pin_box == null: return
	if not is_instance_valid(pinned) or not pinned.is_inside_tree():
		pin_box.queue_free()
		pin_box = null
		pinned = null
		return
	pin_wait -= dt
	if pin_wait > 0: return
	pin_wait = 0.3
	var src = pinned.get_meta("tip")
	var s: String = src.call() if src is Callable else src
	pin_box.get_child(0).get_child(1).text = s
	pin_box.reset_size()
	var room := get_viewport_rect().size
	pin_box.position = Vector2(24, clampf(room.y * 0.34, 8, maxf(8, room.y - pin_box.size.y - 8)))
func _place_tip() -> void:
	if tip_box == null or tip_for == null or not is_instance_valid(tip_for): return
	tip_box.reset_size()
	var r := tip_for.get_global_rect()
	var v := get_viewport_rect().size
	var s := tip_box.size
	var p := Vector2(r.get_center().x - s.x / 2, r.position.y - s.y - 14)
	if p.y < 8: p.y = r.end.y + 14
	if p.y + s.y > v.y - 8: p = Vector2(r.end.x + 14, r.get_center().y - s.y / 2)
	if p.x + s.x > v.x - 8 and p.y > r.position.y and p.y < r.end.y: p.x = r.position.x - s.x - 14
	tip_box.position = p.clamp(Vector2(8, 8), (v - s - Vector2(8, 8)).max(Vector2(8, 8)))

## Package check: open every kind of place once, report, leave. Run with a throwaway --save-root.
func smoke() -> void:
	var t0 := Time.get_ticks_msec()
	App.settings.intro_seen = true
	for x in ["title", "hub", "heroes", "codex", "feats", "credits"]:
		show_screen(x)
		await get_tree().create_timer(0.25).timeout
	App.new_run({"hero": "breakwater", "seed": "smoke", "classic": true})
	var n := 0
	while App.run.s.phase != "over" and n < 4000:
		App.act(Bot.choose(App.run, "greedy", n))
		n += 1
		if n % 40 == 0:
			show_screen({"map": "chart", "combat": "combat", "reward": "reward", "shop": "shop", "refuge": "refuge", "story": "story", "bargain": "bargain", "gate": "gate", "over": "end"}[App.run.s.phase], {"fresh": false})
			await get_tree().process_frame
	show_screen("end")
	await get_tree().create_timer(0.3).timeout
	print("SMOKE %s demo=%s cards=%d enemies=%d missing_art=%d voyage=%s moves=%d boot_ms=%d total_ms=%d" % [ProjectSettings.get_setting("application/config/version"), App.demo, DB.card_list.size(), DB.enemy_list.size(), Art.warned.size(), App.run.s.result, n, t0, Time.get_ticks_msec() - t0])
	get_tree().quit()

## The transition is the title joke: the screen is bitten shut, then opens on the next place.
class Jaws extends Control:
	var v := 0.0
	func _ready() -> void: mouse_filter = Control.MOUSE_FILTER_IGNORE
	func _set_v(x: float) -> void:
		v = x
		queue_redraw()
	func shut() -> void:
		mouse_filter = Control.MOUSE_FILTER_STOP
		var t := create_tween()
		t.tween_method(_set_v, 0.0, 1.0, App.t(0.2)).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		await t.finished
	func part() -> void:
		var t := create_tween()
		t.tween_method(_set_v, 1.0, 0.0, App.t(0.28)).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		await t.finished
	func _draw() -> void:
		if v <= 0: return
		var top := Art.prop("jaw_upper")
		var low := Art.prop("jaw_lower")
		if top != null and low != null:
			# Two painted rows. Shut, they pass each other in the middle and the dark behind them closes too.
			var w := size.x * 1.04
			var hu := w * top.get_height() / top.get_width()
			var hl := w * low.get_height() / low.get_width()
			var yu := lerpf(-hu - 20, size.y * 0.5 - hu * 0.62, v)
			var yl := lerpf(size.y + 20, size.y * 0.5 - hl * 0.38, v)
			var dark := smoothstep(0.72, 1.0, v)
			if dark > 0: draw_rect(Rect2(-5, -5, size.x + 10, size.y + 10), Color(UI.INK, dark))
			if yu > -10: draw_rect(Rect2(-5, -5, size.x + 10, yu + 30), Color("#3a0d10"))
			if yl + hl < size.y + 10: draw_rect(Rect2(-5, yl + hl - 25, size.x + 10, size.y - yl - hl + 35), Color("#3a0d10"))
			draw_texture_rect(top, Rect2(-size.x * 0.02, yu, w, hu), false)
			draw_texture_rect(low, Rect2(-size.x * 0.02, yl, w, hl), false)
			return
		var n := maxi(9, int(round(size.x / 170.0)))
		var w := size.x / n
		var long := w * 1.25
		for side in 2:
			# Gum line of this jaw; shut, each tooth reaches the other gum and the rows lock together.
			var gum := lerpf(-long * 1.25, size.y * 0.5 - long * 0.5, v)
			var f := func(q: Vector2) -> Vector2: return q if side == 0 else Vector2(q.x, size.y - q.y)
			draw_rect(Rect2(-5, -5 if side == 0 else size.y - gum, size.x + 10, maxf(0.0, gum + 5)), UI.INK)
			for i in range(-1, n + 1):
				var x := (i + (0.5 if side == 0 else 1.0)) * w
				var l := long * (1.0 + 0.16 * sin(i * 2.3 + side) * (1.0 - v))
				var lean := w * 0.1 * sin(i * 1.7 + side * 2.0) * (1.0 - v)
				var pts := PackedVector2Array()
				for k in 7:
					var a := k / 6.0
					pts.append(f.call(Vector2(x - w * 0.56 * (1.0 - pow(a, 1.45)) + lean * a, gum - 2 + l * a)))
				for k in range(5, -1, -1):
					var a := k / 6.0
					pts.append(f.call(Vector2(x + w * 0.56 * (1.0 - pow(a, 1.45)) + lean * a, gum - 2 + l * a)))
				draw_colored_polygon(pts, Color("#f4e3bd"))
				for k in 3:  # cut-paper engraving on the shaded side
					var x0 := x + w * (0.40 - k * 0.11)
					draw_line(f.call(Vector2(x0, gum + 4)), f.call(Vector2(lerpf(x0, x + lean, 0.55), gum + l * (0.62 - k * 0.1))), Color("#b9763a"), 4.0 - k, true)
				draw_polyline(pts, UI.INK, 7, true)
			var y0: Vector2 = f.call(Vector2(-5, gum))
			draw_line(y0, Vector2(size.x + 5, y0.y), UI.SUN, 10)
			draw_line(y0 + Vector2(0, -9 if side == 0 else 9), Vector2(size.x + 5, y0.y + (-9 if side == 0 else 9)), Color("#c2371d"), 9)
