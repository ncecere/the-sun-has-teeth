extends Node
## Settings, profile slots, the current voyage, input map, tooltips. Autoloaded as App.
signal settings_changed
signal toast(text: String, icon: Texture2D)
const FAREWELL := {"somebodys_dog": "Somebody's Dog hears a whistle a long way off, and goes.", "the_patient_snail": "The Patient Snail stops for the night. It would like it noted that it won.", "the_unpaid_gull": "The Unpaid Gull hands in its notice, in person, twice.",
	"the_spare_shadow": "The Spare Shadow has seen somebody it knows. It lifts its hat.", "the_smallest_ferry": "The Smallest Ferry has reached its stop. All ashore."}

const SPEEDS := ["Normal", "Double", "Instant"]
const DEFAULTS := {"master": 80, "music": 70, "sfx": 85, "ambience": 70, "mode": 0, "res": 0, "vsync": true, "fps": 0, "speed": 0, "text_scale": 1.0, "shake": true, "reduced_motion": false, "reduced_flash": false,
	"high_contrast": false, "palette": 0, "large_cursor": false, "confirm_feed": true, "end_warn": true, "hold_end": false, "hints": true, "keys": {}, "locale": "en", "slot": 1, "mute_blur": true, "show_fps": false, "intro_seen": false, "setup_seen": false}
const RES := [Vector2i(0, 0), Vector2i(1280, 720), Vector2i(1280, 800), Vector2i(1600, 900), Vector2i(1920, 1080), Vector2i(2560, 1080), Vector2i(2560, 1440), Vector2i(3440, 1440), Vector2i(3840, 2160)]
## action: [label, default keys, default pad buttons]
const KEYS := {
	"feed": ["Feed the selected card", [KEY_F], [JOY_BUTTON_X]],
	"inspect": ["Inspect", [KEY_I], [JOY_BUTTON_Y]],
	"end_turn": ["End turn", [KEY_SPACE], []],
	"zone_next": ["Next zone", [KEY_TAB], [JOY_BUTTON_RIGHT_SHOULDER]],
	"zone_prev": ["Previous zone", [KEY_QUOTELEFT], [JOY_BUTTON_LEFT_SHOULDER]],
	"menu": ["Back or pause", [KEY_ESCAPE], [JOY_BUTTON_B, JOY_BUTTON_START]],
	"memory": ["Play the ready Memory", [KEY_M], [JOY_BUTTON_LEFT_STICK]],
	"piles": ["Open your deck", [KEY_D], [JOY_BUTTON_BACK]],
	"pin": ["Pin a note, or put it away", [KEY_P], []],
	"log": ["Combat log", [KEY_L], [JOY_BUTTON_RIGHT_STICK]],
	"fast": ["Change speed", [KEY_S], []],
}
var settings := DEFAULTS.duplicate(true)
var profile := {}
var run: Run = null
var nav := false  ## steering by keyboard or controller
var pad := false  ## last input came from a controller
var demo := false
var root := "user://full"
var demo_root := ""
var save_note := ""
var main: Node = null
var trial := -1  ## index of the contract being tried; the real voyage waits in `held`
var held: Run = null
var new_marks: Array = []  ## things unlocked since the hub was last seen

func _init() -> void:
	DB.load_all()
	demo = OS.has_feature("demo") or OS.get_cmdline_user_args().has("--demo")
	if demo: root = "user://demo"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--save-root="): root = a.trim_prefix("--save-root=")
	var s := Store.read(settings_path())
	for k in s.data:
		if DEFAULTS.has(k) and typeof(s.data[k]) in [typeof(DEFAULTS[k]), TYPE_INT, TYPE_FLOAT]: settings[k] = s.data[k]
	settings.text_scale = clampf(float(settings.text_scale), 1.0, 1.5) if float(settings.text_scale) <= 2.0 else float(settings.text_scale) / 100.0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	bind_keys()
	UI.setup()
	apply()
	load_slot(int(settings.slot))
	Input.joy_connection_changed.connect(func(_d, on): if not on and pad and main != null: main.pad_lost())

## Settings are shared by the demo and the full game. A test root keeps its own.
func settings_path() -> String: return "user://settings.json" if root in ["user://full", "user://demo"] else root + "/settings.json"
func save_settings() -> void:
	var d := settings.duplicate(true)
	d.text_scale = int(round(settings.text_scale * 100))
	Store.save(settings_path(), d)

func apply() -> void:
	var w := get_window()
	if DisplayServer.get_name() != "headless" and not OS.get_cmdline_user_args().has("--shots"):
		match int(settings.mode):
			0:
				if w.mode != Window.MODE_WINDOWED: w.mode = Window.MODE_WINDOWED
				w.borderless = false
				var r: Vector2i = RES[clampi(int(settings.res), 0, RES.size() - 1)]
				if r.x > 0 and w.size != r: w.size = r
			1: w.mode = Window.MODE_FULLSCREEN
			2: w.mode = Window.MODE_EXCLUSIVE_FULLSCREEN
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if settings.vsync else DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = [0, 30, 60, 120, 144, 240][clampi(int(settings.fps), 0, 5)]
	TranslationServer.pseudolocalization_enabled = settings.locale == "pseudo"
	Sound.volumes()
	_cursor()
	settings_changed.emit()

func set_opt(k: String, v: Variant) -> void:
	settings[k] = v
	if k in ["text_scale", "high_contrast", "palette"]: UI.rebuild()
	apply()
	save_settings()

func _cursor() -> void:
	if DisplayServer.get_name() == "headless": return
	var t := Art.ui("cursor")
	if t == null: return
	var im := t.get_image()
	if im == null: return
	if im.is_compressed(): im.decompress()
	var s := 72 if settings.large_cursor else 40
	im = im.duplicate()
	im.resize(int(s * im.get_width() / float(im.get_height())), s, Image.INTERPOLATE_LANCZOS)
	Input.set_custom_mouse_cursor(ImageTexture.create_from_image(im), Input.CURSOR_ARROW, Vector2(2, 2))

# ---------------------------------------------------------------- timing
func t(sec: float) -> float: return 0.0 if int(settings.speed) == 2 else (sec * 0.5 if int(settings.speed) == 1 else sec)
func still() -> bool: return settings.reduced_motion

# ---------------------------------------------------------------- input
func bind_keys() -> void:
	for a in KEYS:
		if not InputMap.has_action(a): InputMap.add_action(a)
		InputMap.action_erase_events(a)
		var ks: Array = [int(settings.keys[a])] if settings.keys.has(a) else KEYS[a][1]
		for k in ks:
			var e := InputEventKey.new()
			e.keycode = k as Key
			InputMap.action_add_event(a, e)
		var bs: Array = [int(settings.keys["pad_" + a])] if settings.keys.has("pad_" + a) else KEYS[a][2]
		for b in bs:
			var j := InputEventJoypadButton.new()
			j.device = -1
			j.button_index = b as JoyButton
			InputMap.action_add_event(a, j)
	# Godot's built-in interface actions do not promise controller events, so bind them here for every device.
	for x in [["ui_accept", JOY_BUTTON_A, -1, 0.0], ["ui_cancel", JOY_BUTTON_B, -1, 0.0], ["ui_up", JOY_BUTTON_DPAD_UP, JOY_AXIS_LEFT_Y, -1.0], ["ui_down", JOY_BUTTON_DPAD_DOWN, JOY_AXIS_LEFT_Y, 1.0], ["ui_left", JOY_BUTTON_DPAD_LEFT, JOY_AXIS_LEFT_X, -1.0], ["ui_right", JOY_BUTTON_DPAD_RIGHT, JOY_AXIS_LEFT_X, 1.0]]:
		for e in InputMap.action_get_events(x[0]): if e is InputEventJoypadButton or e is InputEventJoypadMotion: InputMap.action_erase_event(x[0], e)
		var j := InputEventJoypadButton.new()
		j.device = -1
		j.button_index = x[1]
		InputMap.action_add_event(x[0], j)
		if x[2] >= 0:
			var m := InputEventJoypadMotion.new()
			m.device = -1
			m.axis = x[2]
			m.axis_value = x[3]
			InputMap.action_add_event(x[0], m)
	# Space is End Turn. Take it off the default accept action so it never doubles as a click.
	for e in InputMap.action_get_events("ui_accept"):
		if e is InputEventKey and e.keycode == KEY_SPACE: InputMap.action_erase_event("ui_accept", e)
	for pair in [["ui_focus_next", KEY_TAB], ["ui_focus_prev", KEY_TAB]]:
		InputMap.action_erase_events(pair[0])

func key_name(a: String) -> String:
	for e in InputMap.action_get_events(a):
		if pad and e is InputEventJoypadButton:
			return {JOY_BUTTON_A: "A", JOY_BUTTON_B: "B", JOY_BUTTON_X: "X", JOY_BUTTON_Y: "Y", JOY_BUTTON_LEFT_SHOULDER: "LB", JOY_BUTTON_RIGHT_SHOULDER: "RB", JOY_BUTTON_START: "Start", JOY_BUTTON_BACK: "View", JOY_BUTTON_LEFT_STICK: "L3", JOY_BUTTON_RIGHT_STICK: "R3"}.get(e.button_index, "Pad %d" % e.button_index)
		if not pad and e is InputEventKey: return OS.get_keycode_string(e.keycode)
	if a == "end_turn" and pad: return "RT"
	return "-"

func _input(e: InputEvent) -> void:
	var was := pad
	if e is InputEventMouseButton or (e is InputEventMouseMotion and e.relative.length() > 3): nav = false
	elif (e is InputEventKey or e is InputEventJoypadButton) and e.pressed: nav = true
	if e is InputEventJoypadButton or (e is InputEventJoypadMotion and absf(e.axis_value) > 0.5): pad = true
	elif e is InputEventKey or e is InputEventMouseButton or (e is InputEventMouseMotion and e.relative.length() > 3): pad = false
	if was != pad:
		Input.mouse_mode = Input.MOUSE_MODE_HIDDEN if pad else Input.MOUSE_MODE_VISIBLE
		if main != null: main.prompts_changed()
	# While the jaws close on a screen its voyage may already have moved on: a press must not reach the old buttons.
	if main != null and main.going and not e is InputEventMouseMotion: get_viewport().set_input_as_handled()

# ---------------------------------------------------------------- tooltips
## Text may be a String or a Callable returning one. Shown on hover and on keyboard focus.
func tip(c: Control, text: Variant) -> void:
	c.set_meta("tip", text)
	if c.mouse_filter == Control.MOUSE_FILTER_IGNORE: c.mouse_filter = Control.MOUSE_FILTER_PASS
	if c.has_meta("tip_on"): return
	c.set_meta("tip_on", true)
	c.mouse_entered.connect(func(): if main != null: main.show_tip(c))
	c.mouse_exited.connect(func(): if main != null: main.hide_tip(c))
	c.focus_entered.connect(func(): if main != null and nav: main.show_tip(c))
	c.focus_exited.connect(func(): if main != null: main.hide_tip(c))
	c.tree_exiting.connect(func(): if main != null: main.hide_tip(c))

# ---------------------------------------------------------------- slots
func slot_dir(i: int) -> String: return "%s/slot%d" % [root, i]
static func fresh_profile() -> Dictionary:
	return {"name": "", "made": 0, "fights": 0, "attempts": 0, "heroes": {}, "unlocked": ["breakwater"], "practice": false, "wins": {}, "endings": [], "finals": [], "secret_tries": 0, "ach": {}, "seen": {"cards": {}, "enemies": {}, "relics": {}, "events": {}},
		"history": [], "contracts": {}, "daily": {}, "tutorial": 0, "letters": [], "totals": {}, "credited": [], "assisted_wins": 0, "reached_boss": false, "reached_orchard": false, "hub_seen": []}

func peek(i: int) -> Dictionary:
	var p := Store.read(slot_dir(i) + "/profile.json")
	var r := Store.read(slot_dir(i) + "/run.json")
	return {"profile": p.data, "state": p.state, "run": r.data, "run_state": r.state}

func load_slot(i: int) -> void:
	unsaved_end = false
	settings.slot = i
	trial = -1
	held = null
	save_note = ""
	var p := Store.read(slot_dir(i) + "/profile.json")
	profile = fresh_profile()
	profile.merge(p.data, true)
	if p.state == "recovered": save_note = "This save was damaged, so the last good copy was loaded. The damaged file was kept."
	elif p.state == "broken": save_note = "This save could not be read and there was no backup. The damaged file was kept beside a new profile."
	run = null
	var r := Store.read(slot_dir(i) + "/run.json")
	if not r.data.is_empty() and r.data.get("phase", "over") != "over" and r.data.get("content", -1) != DB.CONTENT_VERSION:
		# Never finish a voyage under rules it did not start with. The file is kept, the mastery already counted.
		if _set_aside(i, r.data): save_note = "Your voyage began under an earlier version of the rules, so it cannot be continued. Everything it earned is kept."
		else: save_note = "Your voyage began under an earlier version of the rules, so it cannot be continued. It could not be moved aside and was left where it is."
	elif profile.credited.has("end#%s" % r.data.get("id", "-")): Store.erase(slot_dir(i) + "/run.json")  # it ended, and the logbook has it
	elif not r.data.is_empty() and r.data.get("content", -1) == DB.CONTENT_VERSION and r.data.get("phase", "over") != "over":
		run = Run.load_state(r.data)
		if r.state == "recovered": save_note = "The current voyage was damaged and restored from its last good step."

## Keeps a voyage from an older version under its own name.
func _set_aside(i: int, data: Dictionary) -> bool: return Store.move(slot_dir(i) + "/run.json", slot_dir(i) + "/run.v%s.json" % data.get("content", 0))

## The demo keeps its own logbooks. Returns the matching one if it holds anything not yet brought over.
func demo_logbook() -> Dictionary:
	if demo or profile.get("demo_import", 0) == 1: return {}
	var p := Store.read((demo_root if demo_root != "" else ("user://demo" if root == "user://full" else root + "_demo")) + "/slot%d/profile.json" % int(settings.slot))
	if p.data.is_empty() or int(p.data.get("fights", 0)) == 0: return {}
	var d := fresh_profile()
	d.merge(p.data, true)
	return d
func bring_demo() -> void:
	var d := demo_logbook()
	if d.is_empty(): return
	Meta.import_demo(profile, d)
	save_profile()

var unsaved_end := false  ## a finished voyage whose ending is not in the logbook on disk yet
func save_profile() -> bool:
	if profile.made == 0: profile.made = int(Time.get_unix_time_from_system())
	if not Store.save(slot_dir(int(settings.slot)) + "/profile.json", profile):
		_save_failed()
		return false
	if unsaved_end:
		unsaved_end = false
		Store.erase(slot_dir(int(settings.slot)) + "/run.json")
	return true

func save_run() -> void:
	if run == null or trial >= 0: return
	if not Store.save(slot_dir(int(settings.slot)) + "/run.json", run.s): _save_failed()

func _save_failed() -> void:
	toast.emit(Store.last_error if Store.last_error != "" else "Saving failed.", null)

func erase_slot(i: int) -> void:
	for f in ["profile.json", "run.json"]: Store.erase(slot_dir(i) + "/" + f)
	if i == int(settings.slot): load_slot(i)

func clear_run() -> void:
	run = null
	if unsaved_end: save_profile()  # one more try. If it fails, the last step before the end stays on disk
	else: Store.erase(slot_dir(int(settings.slot)) + "/run.json")

# ---------------------------------------------------------------- voyages
## False when something older is still not safe on disk. A new voyage never takes the place of that.
func new_run(o: Dictionary) -> bool:
	o["demo"] = demo
	if unsaved_end and not save_profile(): return false
	var left: Dictionary = Store.read(slot_dir(int(settings.slot)) + "/run.json").data
	if not left.is_empty() and left.get("content", -1) != DB.CONTENT_VERSION and not _set_aside(int(settings.slot), left): return false
	if not o.has("locked"): o["locked"] = Meta.locked(profile)
	if not o.has("secret"): o["secret"] = Meta.secret_open(profile)
	run = Run.create(o)
	run.s["id"] = "%d-%s" % [int(Time.get_unix_time_from_system() * 1000), run.s.seed]
	run.s["started"] = int(Time.get_unix_time_from_system())
	run.s["played_s"] = 0
	save_run()
	return true
## Every button that starts a voyage comes through here.
func sail(o: Dictionary, then: Callable) -> void:
	if new_run(o): then.call()
	else: main.ask.call_deferred(tr("The last voyage is not safe yet"), tr("Its file could not be written, so a new voyage would take its place. Free some room on the disk and try again."), tr("Try again"), func(): sail(o, then), tr("Not now"))

## The only door into the rules for the UI. Saves after every accepted step.
func act(cmd: Dictionary) -> String:
	if run == null: return "No voyage."
	var before: String = run.s.phase
	if trial >= 0:
		var x := run.fight.do(cmd.cmd) if cmd.t == "combat" else ""
		if x != "": Sound.sfx("error")
		return x
	var fights: int = run.s.stats.wins
	var pal = run.s.get("friend", null)
	var pal_id: String = pal.id if pal != null else ""
	var e := run.do(cmd)
	if e != "":
		Sound.sfx("error")
		return e
	Meta.watch(profile, run, before)
	if run.s.stats.wins > fights: Meta.credit_win(profile, run)
	pal = run.s.get("friend", null)
	if pal_id != "" and (pal == null or pal.id != pal_id): toast.emit(tr(FAREWELL.get(pal_id, "")), Art.relic(pal_id))
	if run.s.phase == "over":
		Meta.finish(profile, run)
		unsaved_end = true  # the run stays on disk, one step short of its end, until the logbook has been written and read back
		save_profile()
	else:
		save_run()
		if run.s.stats.wins > fights: save_profile()
	return ""

## Contracts borrow the battle screen. The voyage at sea is set aside in memory and never touched on disk.
func begin_trial(i: int) -> void:
	if trial < 0: held = run
	trial = i
	var p: Dictionary = Contracts.all()[i]
	run = Run.create({"hero": p.hero, "seed": "contract", "regions": [p.region]})
	run.fight = Contracts.build(p)
	run.s.combat = run.fight.s
	run.s.phase = "combat"
	run.s["fight_info"] = {"foes": p.foes.map(func(f): return f.id), "kind": run.fight.s.kind, "stage": p.stage, "reward": ""}
	run.s.stats.fights = 9
func end_trial() -> void:
	if trial < 0: return
	trial = -1
	run = held
	held = null
func solved(i: int) -> void:
	var id: String = Contracts.all()[i].id
	profile.contracts[id] = int(profile.contracts.get(id, 0)) + 1
	Meta.give(profile, "contract1")
	if profile.contracts.size() >= Contracts.all().size(): Meta.give(profile, "contract12")
	save_profile()

func _exit_tree() -> void: Art.cache.clear()
func quit() -> void:
	save_settings()
	get_tree().quit()
func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		save_settings()
	elif what == NOTIFICATION_APPLICATION_FOCUS_OUT and settings.mute_blur: AudioServer.set_bus_mute(0, true)
	elif what == NOTIFICATION_APPLICATION_FOCUS_IN: AudioServer.set_bus_mute(0, false)
