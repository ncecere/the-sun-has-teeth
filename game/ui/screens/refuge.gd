extends Screen
## Where each refuge keeps its fire, as a fraction of the screen, and what the place is like.
const FIRE := {"salt": Vector2(0.5, 0.5), "market": Vector2(0.83, 0.42), "orchard": Vector2(0.77, 0.48), "marsh": Vector2(0.77, 0.42), "noon": Vector2(0.86, 0.46), "under": Vector2(0.75, 0.48)}
const PLACE := {"salt": "A fire on the shingle", "market": "A stove above the drop", "orchard": "The potting shed", "marsh": "A paper boat, tied up", "noon": "The quiet balcony", "under": "The rib room"}
var fire := Vector2(0.5, 0.5)
var row: HBoxContainer
var fx: Fx
var clock := 0.0
var place: Label
func _ready() -> void:
	var reg: String = run().region()
	backdrop("refuge" if reg == "salt" else "refuge_" + reg)
	fire = FIRE.get(reg, FIRE.salt)
	Sound.sfx("fire")
	Sound.music(run().region(), "hush")
	vitals()
	row = UI.hbox(28)
	add_child(row)
	fx = Fx.new()
	add_child(fx)
	back_cb = func(): Pause.open()
	build(true)
func _process(dt: float) -> void:
	clock += dt
	if clock > 0.5 and not App.still():
		clock = 0
		fx.embers(Vector2(size.x * fire.x, size.y * fire.y), Vector2(size.x * 0.03, 14), 3)
func layout() -> void:
	if place == null:
		place = UI.outline(UI.title(UI.T(PLACE.get(run().region(), PLACE.salt)), 58, UI.BONE), 14)
		add_child(place)
	place.position = Vector2(46, 118)
	row.reset_size()
	row.position = Vector2((size.x - row.size.x) / 2, size.y - row.size.y - 60)
func build(first: bool = false) -> void:
	UI.clear(row)
	var s: Dictionary = run().s
	if s.flags.has("rested"):
		var p := UI.panel()
		p.add_child(UI.vbox(16, [UI.title(UI.T("The fire burns down"), 46, UI.SUN, {"center": true}), UI.button(UI.T("Back to the road"), _leave, {"hot": true, "w": 420})]))
		row.add_child(p)
	else:
		var gain := mini(run().rest_amount(), s.max_hp - s.hp)
		_opt(UI.T("Sleep"), UI.T("Heal %d HP. You will have %d of %d.") % [gain, s.hp + gain, s.max_hp], gain <= 0, UI.T("You are already well."), func(): _rest({"what": "heal"}, "heal"))
		var ups := []
		for c in s.deck: if Run.mendable(c): ups.append({"key": c.iid, "id": c.id, "up": 0})
		_opt(UI.T("Mend"), UI.T("Upgrade one card for good."), ups.is_empty(), UI.T("Every card is upgraded."), func(): Piles.choose(UI.T("Upgrade which card?"), ups, 1, func(ids): _rest({"what": "upgrade", "iid": ids[0]}, "unlock"), true, true))
		_opt(UI.T("Cover the fire"), UI.T("Put out every lit tooth, and draw 1 extra card at the start of your next fight."), false, "", func(): _rest({"what": "cool"}, "expire"))
	layout()
	if first: deal(row.get_children())
	App.main.focus_first.call_deferred()
func _opt(name: String, text: String, off: bool, why: String, cb: Callable) -> void:
	var p := UI.panel()
	var v := UI.vbox(12, [UI.title(name, 44, UI.SUN, {"center": true}), UI.rich("[center]" + UI.mark(text) + "[/center]", 27, 380), UI.spacer()])
	v.custom_minimum_size = Vector2(390, 240)
	var b := UI.button(name if not off else why, cb, {"hot": not off})
	b.disabled = off
	v.add_child(b)
	p.add_child(v)
	row.add_child(p)
func _rest(cmd: Dictionary, snd: String) -> void:
	cmd["t"] = "rest"
	var e := App.act(cmd)
	if e != "":
		App.main.say(e)
		return
	Sound.sfx(snd)
	fx.embers(Vector2(size.x * fire.x, size.y * fire.y), Vector2(150, 70), 60)
	build(true)
func _leave() -> void:
	App.act({"t": "leave"})
	App.main.resume()
