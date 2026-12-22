extends Screen
var logo: TextureRect
var clock := 0.0
func _ready() -> void:
	backdrop("title")
	Sound.music("title", "calm")
	var fx := Fx.new()
	add_child(fx)
	logo = UI.img(Art.ui("logo"), 760, 520)
	add_child(logo)
	var v := UI.vbox(10)
	add_child(v)
	v.name = "Menu"
	if App.run != null:
		var s: Dictionary = App.run.s
		v.add_child(UI.button("%s  %s, %s" % [UI.T("Continue"), DB.HEROES[s.hero].name, DB.REGIONS[App.run.region()].name], func(): App.main.resume(), {"hot": true, "w": 470, "size": 30}))
	var blank: bool = App.run == null and int(App.profile.attempts) == 0
	if blank: v.add_child(UI.button(UI.T("Begin voyage"), begin, {"hot": true, "w": 470, "size": 34}))
	v.add_child(UI.button(UI.T("The island"), func(): App.main.go("hub"), {"hot": App.run == null and not blank, "w": 470, "size": 30 if not blank else 27}))
	v.add_child(UI.button("%s  %d" % [UI.T("Save slot"), int(App.settings.slot)], func(): App.main.go("slots"), {"w": 470}))
	v.add_child(UI.button(UI.T("Settings"), func(): Pause.settings()))
	v.add_child(UI.button(UI.T("Credits"), func(): App.main.go("credits", {"back": "title"})))
	v.add_child(UI.button(UI.T("Quit"), func(): App.quit()))
	var ver := UI.label("%s %s%s" % [UI.T("Version"), ProjectSettings.get_setting("application/config/version"), UI.T("  Demo") if App.demo else ""], 21, UI.DIM)
	add_child(ver)
	ver.reset_size()
	ver.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	UI.at(ver, Control.PRESET_BOTTOM_RIGHT, Vector2(-64, -18))
	layout()
	if not App.demo_logbook().is_empty() and not App.profile.has("demo_asked"): _offer.call_deferred()
	deal(v.get_children(), Vector2(-80, 0), 0.05)
## Straight to the first crab. Everything else can be found afterwards.
static func begin() -> void:
	App.sail({"hero": "breakwater", "seed": load("res://game/ui/screens/heroes.gd")._word_seed(), "rank": 0, "tutorial": true, "classic": true}, func():
		App.act({"t": "travel", "node": App.run.next_nodes()[0].id})
		App.main.resume({"fresh": true}))
## Once per logbook. Saying no leaves a button on the logbook page.
func _offer() -> void:
	App.profile["demo_asked"] = 1
	App.save_profile()
	bring()
static func bring() -> void:
	App.main.ask(UI.T("Bring your demo logbook?"), UI.T("%s\nThis adds to Logbook %d and takes nothing away. The demo keeps its own copy.") % [Meta.demo_summary(App.demo_logbook()), int(App.settings.slot)], UI.T("Bring it"), func():
		App.bring_demo()
		App.main.toast(UI.T("Your demo logbook is aboard."))
		if App.main.current == "slots": App.main.screen.build(), UI.T("Not now"))
func layout() -> void:
	var k := minf(1.0, size.y / 1080.0)
	logo.size = Vector2(760, 520) * k
	logo.position = Vector2(size.x * 0.05, size.y * 0.045)
	var v: Control = get_node("Menu")
	v.position = Vector2(size.x * 0.05 + 40, size.y * 0.045 + logo.size.y + 14)
func _process(dt: float) -> void:
	if App.still(): return
	clock += dt
	logo.pivot_offset = logo.size / 2
	logo.rotation = sin(clock * 0.5) * 0.006
	logo.scale = Vector2.ONE * (1.0 + sin(clock * 0.8) * 0.006)
