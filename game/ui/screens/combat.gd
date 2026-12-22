extends Screen
## The battle. Submits commands to the rules, then acts out the event list. The rules never wait for the show.
const HERO_H := 430.0
const SPOTS := {1: [0.745], 2: [0.63, 0.845], 3: [0.61, 0.755, 0.9]}
## Enemies that act from where they stand, and what they throw.
const THROWS := {"ink_bailiff": "paper", "lens_bearer": "light", "page_of_suns": "star", "blind_cartographer": "paper", "glassblower": "glass", "envelope_bat": "paper", "coal_angel": "ink", "soot_moth": "ink", "postmistress": "paper", "drowned_librarian": "paper", "auctioneer": "coin", "debt_collector": "coin", "weather_seller": "light", "horizon_engine": "light", "the_dry_fleet": "spear", "bark_witch": "thorn", "granny_graft": "thorn", "unsent_letter": "paper", "the_noon_regent": "light", "blot_toad": "ink", "moth_broker": "coin", "candle_thief": "light", "ink_tide": "ink", "the_bride_of_thorns": "thorn", "net_widow": "net", "starved_comet": "star"}
## What each enemy's blow leaves on you. Anything not named here cuts.
const MARKS := {"tithe_crab": "crush", "net_widow": "claws", "kelp_hound": "bite", "ink_bailiff": "splash", "splinter_ray": "pierce", "salt_giant": "crush", "rope_mother": "lash", "longshore_judge": "crush", "keel_eater": "bite", "the_city_that_swims": "splash", "the_dry_fleet": "pierce",
	"toll_gull": "pierce", "kite_eel": "bite", "barrel_saint": "crush", "moth_broker": "claws", "stilt_walker": "pierce", "pocket_choir": "lash", "grandfather_winch": "crush", "auctioneer": "crush", "debt_collector": "crush", "weather_seller": "sparks",
	"glass_locust": "claws", "bark_witch": "lash", "shard_stag": "pierce", "soot_moth": "splash", "grave_hen": "claws", "glassblower": "sparks", "granny_graft": "lash", "the_bride_of_thorns": "lash", "the_glasshouse_wolf": "bite",
	"blot_toad": "splash", "quill_boar": "pierce", "reed_ferryman": "crush", "wax_sentinel": "sparks", "wet_accountant": "splash", "postmistress": "lash", "drowned_librarian": "crush", "unsent_letter": "claws", "ink_tide": "splash",
	"brass_mantis": "claws", "starved_comet": "sparks", "gold_usher": "crush", "dark_matron": "lash", "page_of_suns": "sparks", "lens_bearer": "sparks", "matchbox_king": "sparks", "ninefold_lion": "claws", "horizon_engine": "crush", "the_noon_regent": "sparks", "the_last_shadow": "claws",
	"candle_thief": "sparks", "star_louse": "bite", "moon_calf": "crush", "well_keeper": "crush", "coal_angel": "sparks", "lidless": "lash", "sleepless": "claws", "excavator": "crush", "upside_down_king": "crush", "mother_of_tides": "splash", "the_first_hunger": "bite"}
const HERO_MARK := {"breakwater": "pierce", "mirror": "claws", "gardener": "slash", "astronomer": "sparks", "puller": "crush"}
## How each boss's body gets from its first form to its second.
const CHANGE := {"the_city_that_swims": "sink", "the_dry_fleet": "drop", "debt_collector": "swell", "weather_seller": "drop", "the_bride_of_thorns": "close", "the_glasshouse_wolf": "leap", "unsent_letter": "fold", "ink_tide": "sink", "the_noon_regent": "swell", "the_last_shadow": "dark", "upside_down_king": "flip", "mother_of_tides": "sink", "the_first_hunger": "swell"}
## How each boss arrives, and what the world does when it changes.
const ARRIVE := {"the_city_that_swims": "rise", "the_dry_fleet": "sky", "debt_collector": "stomp", "weather_seller": "sky", "the_bride_of_thorns": "grow", "the_glasshouse_wolf": "leap", "unsent_letter": "unfold", "ink_tide": "rise", "the_noon_regent": "light", "the_last_shadow": "dark", "upside_down_king": "sky", "mother_of_tides": "rise", "the_first_hunger": "maw"}
var c: Combat
var stage: StageView
var world: Node2D
var fx: Fx
var sun: SunMouth
var hero: Actor
var foes: Array[Actor] = []
var plates: Array[FoePlate] = []
var tiles := {}            ## eid -> Array[IntentTile]
var tile_layer: Control
var hud: Control
var hand_layer: Control
var cards := {}            ## iid -> CardView shown in hand
var order: Array = []
var disp := {}             ## numbers on screen, which may trail the rules by a beat
var sel := ""
var aiming := false
var mem_sel := false
var prop := {}             ## proposed feed {eid, ord}
var pre := {}              ## preview of whatever is under consideration
var dragging := false
var press_at := Vector2.ZERO
var pressed_card: CardView = null
var queue: Array = []
var playing := false
var rush := false
var skip := false
var over := false
var log_lines: Array = []
var hero_plate: HeroPlate
var mem_slot: MemorySlot
var sockets: SunMouth.Sockets
var end_b: Button
var spark_w: SparkDial
var pile_w := {}
var act_bar: HBoxContainer
var confirm_box: PanelContainer
var banner: Label
var banner_t: Tween
var rule_box: PanelContainer
var shades: Array[Sprite2D] = []
var still_l: PanelContainer
var turn_l: Label
var hint_box: PanelContainer
var hint_text: Label
var hint_seen := {}
var aim: AimLine
var friend: Actor  ## walking along for a few fights
const FRIEND_H := {"somebodys_dog": 165.0, "the_patient_snail": 175.0, "the_unpaid_gull": 150.0, "the_spare_shadow": 280.0, "the_smallest_ferry": 120.0}
var relic_row: HFlowContainer
var loss := 0
var dies := false            ## not the same as losing all of it: something may heal in between
var gain := 0  ## HP the turn gives back when nothing worse happens
var unsure := false  ## a card is waiting for another choice
var falls: Array = []       ## enemies that will not live to act
var strug := false          ## choosing whom to strike bare-handed
var strug_b: Button
var state_box: StateRow
var _mark_now := ""         ## whose blow the next hits are, when a Memory lands them
var calls: Array = []       ## rule call-outs waiting for their lane
var big := 1.0             ## HUD scale for large text
var seen := -1             ## the last turn whose hand and moves have really been laid out
var seen_at := 0
var home_x := 0.0          ## where your traveller stands; a Feed question makes them step forward, out from behind it
var step_t: Tween
var hold := 0.0
var last_focus_card := ""

func _ready() -> void:
	c = App.run.fight
	if c == null:
		App.main.resume.call_deferred()
		return
	var info: Dictionary = App.run.s.fight_info
	stage = backdrop(info.stage, 0.0, true)
	world = Node2D.new()
	add_child(world)
	sun = SunMouth.new()
	world.add_child(sun)
	hero = Actor.make(DB.HEROES[c.s.hero].art, HERO_H, 1.0)
	world.add_child(hero)
	if App.trial < 0 and App.run.s.get("friend", null) != null:
		var fid: String = App.run.s.friend.id
		friend = Actor.make(fid, FRIEND_H.get(fid, 150.0), 1.0)
		world.add_child(friend)
	var dim := GradientTexture2D.new()
	dim.gradient = Gradient.new()
	dim.gradient.colors = PackedColorArray([Color(UI.INK, 0.62), Color(UI.INK, 0.42), Color(UI.INK, 0.0)])
	dim.gradient.offsets = PackedFloat32Array([0.0, 0.55, 1.0])
	dim.fill = GradientTexture2D.FILL_RADIAL
	dim.fill_from = Vector2(0.5, 0.5)
	dim.fill_to = Vector2(1.0, 0.5)
	dim.width = 128
	dim.height = 128
	for f in c.s.foes:  # a pool of shade, so pale edges read against a busy sky
		var sh := Sprite2D.new()
		sh.texture = dim
		sh.modulate.a = 0.0 if f.hp <= 0 else (1.0 if c.s.foes.size() > 1 or c.s.kind in ["boss", "final"] else 0.6)
		world.add_child(sh)
		shades.append(sh)
	var fit := 1.0  # painted widths, spears and all, have to share the right half of the floor
	if c.s.foes.size() == 3:
		var wide := 0.0
		for f in c.s.foes:
			var ai := Art.actor_info(f.id if Art.has("actors/%s.webp" % f.id) else f.id + "_idle")
			if not ai.is_empty(): wide += float(ai.w) / float(ai.h) * (350.0 if DB.enemies[f.id].kind == "normal" else 370.0) * 0.84
		if wide > 0: fit = clampf(get_viewport_rect().size.x * 0.56 / wide, 0.8, 1.0)
	for f in c.s.foes:
		var kind: String = DB.enemies[f.id].kind
		var h: float = fit * {"normal": 350.0, "ambush": 370.0, "elite": 420.0, "boss": 520.0, "final": 560.0}[kind] * ((0.84 if get_viewport_rect().size.aspect() > 1.7 else 0.74) if c.s.foes.size() == 3 else 1.0)
		var a := Actor.make(f.id, h, -1.0)
		foes.append(a)
		world.add_child(a)
	fx = Fx.new()
	low = Fx.new()  # the big stage effects, behind every plate and number, and never over the hand or the buttons
	low_box = Control.new()
	low_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	low_box.clip_contents = true
	add_child(low_box)
	low_box.add_child(low)
	hud = Control.new()
	hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(UI.full(hud))
	tile_layer = Control.new()
	tile_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.add_child(UI.full(tile_layer))
	tile_layer.z_index = 1  # over the settled thread
	_build_hud()
	hand_layer = Control.new()
	hand_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(UI.full(hand_layer))
	aim = AimLine.new()
	aim.host = self
	add_child(UI.full(aim))
	fx.z_index = 60
	add_child(fx)
	_build_popups()
	for f in c.s.foes:
		var a: Actor = foes[f.eid]
		if f.phase == 1 and a.key("phase2") != a.key("idle"):
			a.idle = "phase2"
			a.pose = ""
			a.set_pose("idle")
		if f.hp <= 0: a.visible = false
	layout()
	disp = _snap(c)
	var fresh: bool = args.get("fresh", false) and c.s.turn == 1 and c.s.actions == 0
	_sync(disp, fresh)
	hero.preload_poses(["step", "strike", "block", "cast", "feed", "hurt", "windup", "recover", "throw"])
	for a in foes: a.preload_poses(["strike", "hurt", "windup", "guard"])
	stage.rage = 1.0 if c.s.foes.any(func(f): return f.phase == 1) else 0.0
	stage.teeth = float(c.s.hunger)
	var boss: bool = c.s.kind in ["boss", "final"]
	var tune := "byway" if hash(c.s.foes[0].id) % 2 == 1 else "fight"  # who you meet decides which of the two tunes you hear
	Sound.music(App.run.region(), ("turned" if c.s.foes.any(func(f): return f.phase == 1) else "boss") if boss else ("elite" if c.s.kind == "elite" else tune), c.s.foes[0].id if boss else ("hunt" if c.s.kind == "elite" else ("byway" if tune == "byway" else "")))
	if fresh: _entrance(boss)
	else: _after()

func _entrance(boss: bool) -> void:
	hero.enter(0.05)
	if friend != null: friend.enter(0.3)
	for i in foes.size():
		var id: String = c.s.foes[i].id
		if ARRIVE.has(id): _arrive_boss(foes[i], ARRIVE[id])
		else: foes[i].enter(0.18 + i * 0.12, 280)
	Sound.sfx("boss" if boss else ("phase" if c.s.kind == "elite" else "turn"))
	if boss or c.s.kind == "elite":
		var d: Dictionary = DB.enemies[c.s.foes[0].id]
		_banner(d.name, 1.3)
		if not boss: stage.shake(5)
	_after()

## Each boss enters its own way. `again` replays the world half of it when the boss changes form.
func _arrive_boss(a: Actor, how: String, again: bool = false) -> void:
	if App.still() or App.t(1) == 0: return
	if not again: a.arrive(how, 0.2)
	var base := a.position
	var t := create_tween()
	t.tween_interval(0.25 if not again else 0.05)
	t.tween_callback(_arrive_fx.bind(base, how))
	t.tween_interval(0.12)
	t.tween_callback(func(): stage.shake(9))
func _arrive_fx(base: Vector2, how: String) -> void:
	match how:
		"rise":
			for i in 4: fx.add({"k": "wave", "p": base + Vector2(-120 + i * 70, 10 - i * 14), "s": 460.0 + i * 60, "life": 0.9, "c": UI.TEAL if i % 2 == 0 else UI.BONE, "delay": i * 0.1})
			fx.scraps(base + Vector2(0, -60), [UI.TEAL, UI.BONE, Color("#0d2e35")], 30, 700)
		"sky":
			fx.ring(base, UI.BONE, 420, 0.7)
			fx.scraps(base + Vector2(0, -10), [UI.BONE, Color("#8a5a34"), UI.INK], 26, 520)
			stage.lightning = 0.8
		"stomp":
			fx.coins(base + Vector2(0, -300), 26)
			fx.ring(base, UI.SUN, 360, 0.6)
		"grow": fx.thorns(base, 14); fx.thorns(base + Vector2(-190, 0), 9); fx.thorns(base + Vector2(170, 0), 9)
		"leap":
			fx.shards(base + Vector2(0, -240), 30)
			fx.slash(base + Vector2(-60, -220), -1.0, UI.BONE, 340)
		"unfold": for i in 9: fx.shot("paper", base + Vector2(randf_range(-420, 420), -620), base + Vector2(randf_range(-90, 90), randf_range(-420, -80)), 0.5 + i * 0.05)
		"light":
			stage.lightning = 1.0
			fx.compass(base + Vector2(0, -300), UI.SUN, 330)
		"dark":
			stage.darken(0.7, 0.1)
			get_tree().create_timer(0.45).timeout.connect(func(): if is_inside_tree(): stage.darken(0.0, 0.8))
		"maw":
			fx.ring(base + Vector2(0, -260), UI.RED, 520, 0.9)
			fx.embers(base + Vector2(0, -200), Vector2(260, 260), 60)

# ---------------------------------------------------------------- building
func _build_hud() -> void:
	hero_plate = HeroPlate.new()
	hero_plate.host = self
	hud.add_child(hero_plate)
	relic_row = HFlowContainer.new()
	relic_row.add_theme_constant_override("h_separation", 6)
	hud.add_child(relic_row)
	for r in c.s.relics: relic_row.add_child(RelicIcon.make(r, 74))
	sockets = SunMouth.Sockets.new()
	sockets.sun = sun
	hud.add_child(sockets)
	App.tip(sockets, func(): return UI.mark(UI.T(Describe.KEYWORDS["Hunger"]).replace("5 HP", "%d HP" % c.bite_cost()), "#f7ac39"))
	var tr := UI.hbox(10)
	turn_l = UI.label("", 27, UI.BONE, UI.heavy)
	var tag := UI.panel({"pad": [16, 6], "notch": 8.0, "fill": Color(UI.INK, 0.86), "edge": Color(0, 0, 0, 0)})
	tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tag.add_child(turn_l)
	tr.add_child(tag)
	tr.add_child(UI.button(UI.T("Log"), func(): Piles.log(log_lines), {"size": 23}))
	tr.add_child(UI.button(UI.T("Menu"), pause, {"size": 23}))
	hud.add_child(tr)
	tr.set_meta("tr", 1)
	hud.set_meta("tr", tr)
	for f in c.s.foes:
		var p := FoePlate.new()
		p.z_index = 1  # over the thread of a settled theft
		p.host = self
		p.eid = f.eid
		plates.append(p)
		hud.add_child(p)
		tiles[f.eid] = []
	# elite and boss rules stay on screen for the whole fight
	var txt := UI.T(DB.enemies[c.s.foes[0].id].rule) if c.s.foes.size() == 1 else UI.T(DB.BONDS.get(c.bond(), ""))
	var wide: bool = c.s.kind != "normal"
	rule_box = PanelContainer.new()
	rule_box.add_theme_stylebox_override("panel", CutBox.make(Color(0.02, 0.085, 0.1, 0.9), Color("#a8622a"), {"pad": [18, 11], "width": 2.5}))
	rule_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var dot := txt.find(".")
	state_box = StateRow.new()
	state_box.host = self
	if txt != "": rule_box.add_child(UI.vbox(6, [UI.rich("[b][color=#f7ac39]%s[/color][/b] %s" % [txt.substr(0, dot + 1), UI.mark(txt.substr(dot + 1).strip_edges(), "#ffe4b1")], 23 if wide else 21, 430 if wide else 330), state_box]))
	rule_box.visible = txt != ""
	hud.add_child(rule_box)
	# bottom left: draw pile, Spark, Memory
	for k in ["draw", "disc", "spent", "fed"]:
		var b := PileButton.new()
		b.host = self
		b.kind = k
		pile_w[k] = b
		hud.add_child(b)
	spark_w = SparkDial.new()
	spark_w.host = self
	hud.add_child(spark_w)
	App.tip(spark_w, func(): return "[b]%s[/b]\n%s" % [UI.T("Spark"), UI.T(Describe.KEYWORDS["Spark"])])
	mem_slot = MemorySlot.new()
	mem_slot.host = self
	hud.add_child(mem_slot)
	end_b = UI.button(UI.T("End turn"), end_turn, {"hot": true, "size": 31, "w": 210, "h": 78})
	App.tip(end_b, func(): return UI.T("Enemies act, left to right.") + " [b](%s)[/b]" % App.key_name("end_turn"))
	hud.add_child(end_b)
	strug_b = UI.button(UI.T("Struggle: 4 damage"), struggle, {"size": 24, "w": 230, "h": 56})
	strug_b.visible = false
	App.tip(strug_b, func(): return UI.T("You have no cards left to draw. Once a turn, strike with your bare hands."))
	hud.add_child(strug_b)
	# what waits for a turn that ends without a Feed
	still_l = UI.panel({"pad": [10, 3], "notch": 7.0, "fill": Color(0.02, 0.085, 0.1, 0.94), "edge": UI.TEAL})
	still_l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	still_l.visible = false
	still_l.add_child(UI.rich("", 19, 330))
	hud.add_child(still_l)
	if App.trial >= 0: _trial_strip()

func _build_popups() -> void:
	act_bar = UI.hbox(10)
	act_bar.visible = false
	act_bar.z_index = 70
	add_child(act_bar)
	confirm_box = UI.panel({"edge": UI.SUN, "fill": Color("#061417"), "pad": [26, 18]})
	confirm_box.visible = false
	confirm_box.z_index = 75
	add_child(confirm_box)
	banner = UI.title("", 92, UI.BONE, {"center": true})
	UI.outline(banner, 22)
	banner.modulate.a = 0
	banner.z_index = 72
	add_child(banner)
	hint_box = UI.panel({"edge": UI.TEAL, "fill": Color("#061417"), "pad": [24, 16]})
	hint_box.visible = false
	hint_box.z_index = 74
	hint_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hint_text = UI.label("", 27, UI.BONE, UI.bold, {"wrap": 470})
	hint_box.add_child(hint_text)
	add_child(hint_box)

func layout() -> void:
	if hud == null: return
	var W := size.x
	var H := size.y
	var fy := stage.floor_px()
	big = clampf(UI.fs(100) / 100.0, 1.0, 1.2)
	low_box.size = Vector2(W, fy + 60)
	fx.keep_off = _tile_boxes
	home_x = W * (0.21 if W / H < 2.1 else 0.325)  # on a very wide window, clear of the question panel
	hero.position = Vector2(home_x, fy + 14)
	if not prop.is_empty(): _hero_step(true)
	if friend != null: friend.position = Vector2(W * 0.075, fy + 34)
	var n := foes.size()
	for i in n: foes[i].position = Vector2(W * (0.70 if n == 1 and c.s.kind == "normal" else SPOTS[n][i]), fy + 14)
	if n > 1: _spread(W)
	for i in n: if i < shades.size():
		var d: Rect2 = foes[i].hit_rect()
		shades[i].position = d.get_center() + Vector2(0, d.size.y * 0.06)
		shades[i].scale = d.size * 1.55 / 128.0
	sun.position = Vector2(W * 0.5, 122)
	sockets.size = Vector2(196, 62)
	sockets.position = Vector2(W * 0.5 - 98, 250)
	hero_plate.position = Vector2(30, 22)
	hero_plate.size = Vector2(460, 190)
	hero_plate.scale = Vector2(big, big)
	relic_row.position = Vector2(34, 28 + 184 * big)
	relic_row.size = Vector2(400, 120)
	var tr: Control = hud.get_meta("tr")
	tr.reset_size()
	tr.position = Vector2(W - tr.get_combined_minimum_size().x - 28, 20)
	rule_box.reset_size()
	rule_box.position = Vector2(W - rule_box.get_combined_minimum_size().x - 28, 88)
	for p in plates:
		var a: Actor = foes[p.eid]
		p.size = Vector2(460 if DB.enemies[c.s.foes[p.eid].id].kind in ["boss", "final"] else (360 if DB.enemies[c.s.foes[p.eid].id].kind == "elite" else (300 if n < 3 else 236)), 74)
		var pk := big if n < 3 else 1.0
		p.scale = Vector2(pk, pk)
		p.position = Vector2(clampf(_mid(p.eid) - p.size.x * pk / 2, 10, W - p.size.x * pk - 10), fy + (10 if big < 1.1 else 4))
		p.home = p.position
		p.full = pk
	_place_tiles()
	pile_w.draw.position = Vector2(30, H - 122 * big)
	spark_w.size = Vector2(150, 150)
	spark_w.position = Vector2(140 + 20 * (big - 1), H - 172)
	mem_slot.size = Vector2(262, 150)
	mem_slot.scale = Vector2(big, big)
	mem_slot.position = Vector2(30, H - 180 - 150 * big)
	end_b.size = Vector2(230, 82)
	end_b.position = Vector2(W - 262, H - 262)
	strug_b.size = Vector2(230, 56)
	strug_b.position = end_b.position - Vector2(0, 66)
	layout_still()
	var at := 0
	for k in ["disc", "spent", "fed"]:
		at += 1
		pile_w[k].position = Vector2(W - 26 - 98 * big * at, H - 122 * big)
	for k in pile_w: pile_w[k].scale = Vector2(big, big)
	banner.size = Vector2(W, 130)
	banner.position = Vector2(0, fy - 128)
	_fan(true)

## Groups stand by what is painted, wings and antlers included: nobody off the edge, and the overlap shared out evenly.
func _spread(W: float) -> void:
	var from := W * (0.5 if foes.size() < 3 else 0.42)
	var to := W - 10.0
	var total := 0.0
	var box := []
	for a in foes:
		var r := a.hit_rect()
		box.append([a.position.x - r.position.x, r.size.x])
		total += r.size.x
	var gap := minf(24.0, (to - from - total) / maxf(1.0, foes.size() - 1))
	var x := to - total - gap * (foes.size() - 1) if gap >= 24.0 else from
	if gap >= 24.0: x = lerpf(from, x, 0.6)
	for i in foes.size():
		foes[i].position.x = x + box[i][0]
		x += box[i][1] + gap
	# plates and moves hang over the middle of the painting, and never over each other
	var need := 0.0
	for i in foes.size(): need = maxf(need, maxf(316.0 if foes.size() < 3 else 246.0, c.s.foes[i].tiles.size() * 118.0 * (1.0 if foes.size() < 3 else 0.86) + 10.0))
	mids = []
	for i in foes.size(): mids.append(maxf(foes[i].hit_rect().get_center().x, mids[-1] + need if i > 0 else 0.0))
	var most := W - need / 2 - 6
	for i in range(foes.size() - 1, -1, -1):
		mids[i] = minf(mids[i], most)
		most = mids[i] - need
var mids := []
func _tile_boxes() -> Array:
	var out := []
	for eid in tiles: for t in tiles[eid]: out.append(Rect2(t.position, t.size * t.scale).grow_individual(-6, -10, -6, 48))  # and the name of the rule under them
	return out
func _mid(eid: int) -> float: return mids[eid] if eid < mids.size() else foes[eid].position.x

## The companion does its bit where you can see it.
func _friend_act() -> void:
	match friend.id:
		"somebodys_dog", "the_spare_shadow":
			var to := size.x * 0.5
			for f in foes:
				if f.dead or not f.visible: continue
				to = f.position.x
				break
			friend.attack(maxf(200, to - friend.position.x - 150))
			await wait(0.19)
		"the_unpaid_gull":
			friend.act_pose("strike", 0.6)
			Sound.sfx("page")
			await wait(0.12)
		_:
			friend.act_pose("strike", 0.8, Color(UI.TEAL, 0.5))
			fx.ring(friend.position - Vector2(0, 70), UI.TEAL, 90, 0.5)
			await wait(0.12)

func _place_tiles() -> void:
	var groups := []
	for eid in tiles:
		var a: Actor = foes[eid]
		var list: Array = tiles[eid]
		var z := 1.0 if c.s.foes.size() < 3 else 0.86
		var step := 118.0 * z
		var w := list.size() * step
		var r := a.hit_rect()
		var x := _mid(eid) - w / 2
		var top: float = r.position.y - 134
		if rule_box.visible:
			var low := rule_box.position.y + rule_box.size.y + 8
			if c.s.foes.size() == 1: x = minf(x, rule_box.position.x - w - 6)
			elif top < low and x + w > rule_box.position.x - 6:  # under the rule when that is a small step, beside it otherwise
				if low - top < 90: top = low
				else: x = minf(x, rule_box.position.x - w - 6)
		if top < 70:
			# Tall ones keep their faces: the moves hang beside the head, not over it.
			x = maxf(r.position.x - w + 40, home_x + 190)
			top = clampf(r.position.y + r.size.y * 0.2, 322, maxf(322, stage.floor_px() - 236))
		else:
			top = maxf(top, 92)
			var teeth := Rect2(sockets.position, sockets.size).grow_individual(12, 0, 30 if App.settings.text_scale > 1.15 else 12, 0)
			if top < teeth.end.y and x < teeth.end.x:  # never behind the teeth: under them if the head is low enough, beside them otherwise
				if c.s.foes.size() > 1 and x + w > teeth.position.x and r.position.y > teeth.end.y + IntentTile.SIZE.y * z * 0.6: top = teeth.end.y + 12
				else: x = teeth.end.x
		if not list.is_empty(): groups.append({"list": list, "x": x, "y": top, "w": w, "h": IntentTile.SIZE.y * z + 40})
	# Two enemies never share a spot: whoever stands further right makes room, then everybody moves back inside the edge.
	groups.sort_custom(func(a, b): return a.x < b.x)
	for i in groups.size(): for j in i: if _same_height(groups[i], groups[j]): groups[i].x = maxf(groups[i].x, groups[j].x + groups[j].w + 8)
	for i in range(groups.size() - 1, -1, -1):
		var g: Dictionary = groups[i]
		var under: bool = not rule_box.visible or g.y >= rule_box.position.y + rule_box.size.y
		g.x = minf(g.x, (size.x if under else rule_box.position.x) - g.w - 6)
		for j in range(i + 1, groups.size()): if _same_height(g, groups[j]): g.x = minf(g.x, groups[j].x - g.w - 8)
	for g in groups:  # no room left beside the teeth: under them after all
		if g.y < sockets.position.y + sockets.size.y + 12 and g.x < sockets.position.x + sockets.size.x + 6 and g.x + g.w > sockets.position.x: g.y = sockets.position.y + sockets.size.y + 12
	for g in groups:
		var z := 1.0 if c.s.foes.size() < 3 else 0.86
		for i in g.list.size():
			g.list[i].scale = Vector2(z, z)
			g.list[i].position = Vector2(g.x + i * 118.0 * z, g.y) - IntentTile.SIZE * (1.0 - z) / 2
func _same_height(a: Dictionary, b: Dictionary) -> bool: return a.y < b.y + b.h and b.y < a.y + a.h
## A box this wide, centred unless that would cover the enemy's moves.
func _clear_x(w: float) -> float:
	var x := size.x * 0.5 - w / 2
	for eid in tiles: for t in tiles[eid]: if t.position.y + IntentTile.SIZE.y > 316: x = minf(x, t.position.x - w - 18)
	return maxf(x, 24)

# ---------------------------------------------------------------- state mirroring
func _snap(cc: Combat) -> Dictionary: return cc.s.duplicate(true)

## Jump every visible number to a known state.
func _sync(s: Dictionary, fresh: bool = false) -> void:
	disp = s.duplicate(true)
	sun.lit = s.hunger
	for f in s.foes: _set_tiles(f, fresh)
	_sync_hand(s)
	_refresh()

func _set_tiles(f: Dictionary, fresh: bool) -> void:
	var list: Array = tiles[f.eid]
	while list.size() > f.tiles.size(): list.pop_back().queue_free()
	while list.size() < f.tiles.size():
		var t := IntentTile.new()
		t.eid = f.eid
		t.ord = list.size()
		t.chosen.connect(_tile_clicked)
		App.tip(t, func(): return _tile_tip(t))
		tile_layer.add_child(t)
		list.append(t)
		fresh = true
	for i in list.size():
		list[i].tag = UI.T("Broadside") if f.flag.get("broad", -1) == i else ""
		if f.has("id") and i == 0 and c.trait_of(f, "rope") and c.s.plays.size() < c.trait_n(f): list[i].tag = UI.T("Roped off")
		if list[i].tag == "" and c.any_feeds() and list[i].state == "" and not list[i].lock: list[i].tag = UI.T("Any card")
		list[i].set_tile(f.tiles[i], fresh)
	_place_tiles()

## Some cards may be fed against any suit. The first one in hand that could take this move, or "".
func _odd_donor(t: IntentTile) -> String:
	for i in c.s.hand: if c.def(i).suit != c.feeds_on(t.k) and c.feed_error(i, t.eid, t.ord) == "": return i
	return ""

func _tile_tip(t: IntentTile) -> String:
	var s := "[b][color=#f7ac39]%s %s[/color][/b]\n%s" % [UI.T(DB.SUIT_NAME[t.k]), str(t.n) if t.k != "T" else "+%d" % t.n, UI.mark(t.plain())]
	if t.state == "stolen": return s + "\n" + UI.T("Stolen. It will not happen.")
	if t.state != "": return s
	if t.lock: return s + "\n" + UI.T("Stitched shut. This move cannot be stolen.")
	var f: Dictionary = c.foe(t.eid)
	if c.trait_of(f, "rope") and t.ord == 0 and c.s.plays.size() < c.trait_n(f): return s + "\n" + UI.T("Roped off until you have made %d plays this turn, Memories included. You have made %d.") % [c.trait_n(f), c.s.plays.size()]
	if c.trait_of(f, "wary") and not c.any_feeds() and f.flag.get("wary", "") == c.feeds_on(t.k): s += "\n" + UI.T("It fell for a %s card last time, and will not do so again this turn.") % DB.SUIT_NAME[c.feeds_on(t.k)]
	var giver: String = sel if sel != "" and c.feed_error(sel, t.eid, t.ord) == "" else ""
	var m := c.to_memory(t.k, t.n, giver, c.foe(t.eid).id)
	var lead: String = UI.T("Any card from your deck steals it right now:") if c.any_feeds() else UI.T("Steal it with a %s card:") % DB.SUIT_NAME[c.feeds_on(t.k)]
	if not c.any_feeds():
		var odd := _odd_donor(t)
		if giver != "": lead = UI.T("%s can steal it:") % UI.T(c.def(giver).name)
		elif odd != "": lead = UI.T("Steal it with a %s card, or with %s:") % [DB.SUIT_NAME[c.feeds_on(t.k)], UI.T(c.def(odd).name)]
	s += "\n\n" + lead + "\n" + UI.mark(IntentTile.reward(m.k, c.mem_total(m)), "#65d5cb") + _extra(m)
	var cap: int = c.to_memory(t.k, t.n, "", c.foe(t.eid).id).n
	if m.has("small"): s += " " + (UI.T("This card is printed at 0: half the move, rounded up, and no keepsake.") if cap >= t.n else UI.T("This card is printed at 0: half of the %d a Memory can hold, rounded up, and no keepsake.") % cap)
	elif m.n < t.n: s += " " + UI.T("(Memories of this suit stop at %d.)") % m.n
	if giver == "" and c.s.hand.any(func(i): return c.small_meal(i)): s += "\n" + UI.T("Fed with a card printed at 0: half the stolen part, rounded up, and no keepsake.")
	if not m.has("small") and Describe.keepsake(m.get("from", "")) != "": s += "\n" + UI.mark(UI.T(Describe.keepsake(m.from)), "#ffd58a")
	return s

## Says so when something of yours makes a Memory hit harder than the move that was stolen.
func _extra(m: Dictionary) -> String:
	var more := c.mem_total(m) - int(m.n)
	return "  " + UI.T("(%d stolen, %d yours)") % [m.n, more] if more > 0 else ""

func _sync_hand(s: Dictionary) -> void:
	for i in cards.keys():
		if not s.hand.has(i): _drop(i)
	order = s.hand.duplicate()
	for i in order: if not cards.has(i): _add_card(i, s, pile_w.draw.position + Vector2(40, 40))
	_fan()

func _add_card(iid: String, s: Dictionary, from: Vector2) -> CardView:
	var d: Dictionary = s.cards[iid]
	var v := CardView.make(d.id, d.up, 1.0, {"iid": iid})
	v.combat = c
	v.pivot_offset = CardView.BASE * Vector2(0.5, 1)
	v.position = from - CardView.BASE * Vector2(0.5, 1)
	v.scale = Vector2(0.3, 0.3)
	v.rotation = -0.5
	v.picked.connect(_card_pressed)
	v.inspected.connect(func(x): Piles.inspect(x.id, x.up, c))
	v.focus_entered.connect(func():
		last_focus_card = iid
		_fan())
	v.focus_exited.connect(_peeked)
	v.mouse_entered.connect(_peeked)
	v.mouse_exited.connect(_peeked)
	hand_layer.add_child(v)
	cards[iid] = v
	return v

func _drop(iid: String) -> void:
	if not cards.has(iid): return
	var v: CardView = cards[iid]
	cards.erase(iid)
	if not v.is_queued_for_deletion() and not v.has_meta("flying"): v.queue_free()

func _peeked() -> void:
	_fan()
	_refresh.call_deferred()
var peek := 0
## Targets for every hand card. _process eases toward them, so hands never fight their own tweens.
func _fan(snap: bool = false) -> void:
	var n := order.size()
	if n == 0: return
	var W := size.x
	var H := size.y
	var large := UI.fs(100) > 115  # large text: bigger cards, more overlap, and clear of the wider piles
	var room := W - 2 * (372.0 if n < 6 else 312.0) if not large else W - 730.0
	var mid := W / 2 - (30.0 if large else 0.0)
	var step := minf(216.0 if not large else 240.0, (room - 250.0) / maxf(1.0, n - 1))
	var rest := clampf(step / 236.0, 0.82, 0.92) if not large else clampf(step / 205.0, 0.72, 1.0)  # never so big that a neighbour covers the words
	var show_w := step
	var hot := -1
	var fed_s := 9.0
	for i in n:
		if cards.has(order[i]) and (cards[order[i]].hot or order[i] == sel): hot = i
	# With large text a full hand cannot all be read at once, so one card always stands forward, the last one looked at.
	if hot >= 0: peek = hot
	elif large and n >= 7 and not playing and not mem_sel: hot = clampi(peek, 0, n - 1)
	for i in n:
		if not cards.has(order[i]): continue
		var v: CardView = cards[order[i]]
		if v.has_meta("fed"):
			v.z_index = 60
			continue
		var o := i - (n - 1) / 2.0
		var x := mid + o * step
		var fed: bool = order[i] == sel and not prop.is_empty()  # on its way to the sun: out in front, and small enough to leave the question readable
		var lift: bool = order[i] == sel or ((v.hot or (i == hot and large and n >= 7)) and prop.is_empty())
		if hot >= 0 and large and n >= 7:  # the raised card gets its whole width, and the rest share what is left evenly
			var full := CardView.BASE.x * (1.32 if prop.is_empty() else 1.07)
			var part := (room - full - (CardView.BASE.x * rest if hot < n - 1 else 0.0)) / maxf(1.0, n - (2 if hot < n - 1 else 1))
			x = mid - room / 2 + part * (i if i <= hot else i - 1) + (full if i > hot else 0.0) + (full if lift else CardView.BASE.x * rest) / 2
			show_w = part
		elif hot >= 0 and not lift: x += signf(i - hot) * maxf(0.0, ((CardView.BASE.x * (1.05 if not prop.is_empty() else 1.2) + CardView.BASE.x * rest) * 0.5 - step) + 6) / maxf(1.0, absf(i - hot) * 0.8)
		var y := H + ((2 if n < 6 else -8) if not large else (2 if n < 6 else -34)) + absf(o) * absf(o) * (3.5 if n < 6 else 1.8)
		var sc := rest
		var ro := o * 0.03
		if lift:
			y = H - 14
			sc = 1.05 if order[i] == sel and (aiming or fed) else (1.32 if order[i] != sel or large else 1.28)  # picked up: a little smaller, so its target stays in sight above it
			ro = 0.0
			if fed or aiming and order[i] == sel:
				if _under_plates(x, y) < sc: y = H + 2  # sit as low as the rest, to be drawn as large as there is room for
				sc = minf(sc, _under_plates(x, y))
				fed_s = sc
		v.tab = show_w / sc if large and n >= 6 and not lift and i < n - 1 else 0.0  # what its neighbour leaves in sight
		if mem_sel: y += 60
		if large and n < 7 and not lift: sc *= 0.89  # clear of the enemies' names
		v.dest = {"p": Vector2(x, y), "s": sc, "r": ro}
		v.z_index = (42 if order[i] == sel else 40) if lift else i + 2
		if i > 0 and cards.has(order[i - 1]) and cards[order[i - 1]].tab > 0.0: _tab(cards[order[i - 1]], v)
		if snap and v.settled: _ease_card(v, 1.0)
	for i in order: if i != sel and cards.has(i) and cards[i].dest.get("s", 0.0) > fed_s and not cards[i].has_meta("fed"):  # the card being decided on is never the smallest in the hand
		cards[i].dest.s = fed_s
		if snap and cards[i].settled: _ease_card(cards[i], 1.0)
	_front_plates()

## A raised card may stand in front of an enemy, but never of its name, health and what the card would do to it: those come forward over the picture.
func _front_plates() -> void:
	for p in plates:
		p.position = p.home
		p.scale = Vector2(p.full, p.full)
		var r := Rect2(p.position, p.size * p.scale)
		var over := false
		for i in order: if cards.has(i) and cards[i].z_index >= 40 and not cards[i].dest.is_empty():
			var d: Dictionary = cards[i].dest
			if r.intersects(Rect2(d.p - CardView.BASE * d.s * Vector2(0.5, 1), CardView.BASE * d.s)):
				over = true
				p.position.y = maxf(p.home.y, d.p.y - CardView.BASE.y * d.s + 54.0 * d.s)  # onto the picture, below the card's own name
				if p.full > 1.1:  # large print: no wider than the card it lies on, or it would cover the next card's name
					var wide: float = CardView.BASE.x * d.s
					var k: float = clampf(wide / p.size.x, 1.0, p.full)
					p.scale = Vector2(k, k)
					p.position.x = clampf(p.home.x, d.p.x - wide / 2, maxf(d.p.x - wide / 2, d.p.x + wide / 2 - p.size.x * k))
		p.over = over
		p.z_index = 44 if over else 1
		p.mouse_filter = Control.MOUSE_FILTER_IGNORE if over else Control.MOUSE_FILTER_STOP  # the card underneath keeps the pointer

## The largest a raised card can be without covering the name and health of whoever stands above it.
func _under_plates(x: float, y: float) -> float:
	var low := 0.0
	for p in plates:
		var r := Rect2(p.home, p.size * p.full)
		if not c.s.foes[p.eid].hp <= 0 and absf(r.get_center().x - x) < r.size.x / 2 + CardView.BASE.x * 0.525: low = maxf(low, r.end.y)
	return 9.0 if low == 0.0 else maxf(0.6, (y - low - 4) / CardView.BASE.y)

func _ease_card(v: CardView, a: float) -> void:
	var d := v.dest
	v.position = v.position.lerp(d.p - CardView.BASE * Vector2(0.5, 1), a)
	v.scale = v.scale.lerp(Vector2.ONE * d.s, a)
	v.rotation = lerpf(v.rotation, d.r, a)
	v.settled = true

## How much of a card its right-hand neighbour really leaves in sight.
func _tab(a: CardView, b: CardView) -> void:
	if a.dest.is_empty() or b.dest.is_empty(): return
	var w := CardView.BASE.x
	a.tab = maxf(40.0, (b.dest.p.x - w * b.dest.s / 2 - a.dest.p.x + w * a.dest.s / 2) / a.dest.s)
func _process(dt: float) -> void:
	if c == null: return
	end_b.disabled = _busy() or not _open() or not prop.is_empty()  # every frame, so it can never be left dark on a turn that is waiting for you
	var rate := 1.0 if App.t(1) == 0 or App.still() else 1.0 - exp(-dt * (26.0 if int(App.settings.speed) == 0 else 44.0))
	for i in cards:
		var v: CardView = cards[i]
		if v.has_meta("flying") or v.dest.is_empty(): continue
		if dragging and i == sel:
			v.position = v.position.lerp(get_global_mouse_position() - CardView.BASE * Vector2(0.5, 0.62), 1.0 - exp(-dt * 30))
			v.scale = v.scale.lerp(Vector2.ONE * 0.8, rate)
			v.rotation = lerpf(v.rotation, 0.0, rate)
		else: _ease_card(v, rate)
	if pressed_card != null and not dragging and get_global_mouse_position().distance_to(press_at) > 26 and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		dragging = true
		aiming = true
		_bar()
	if Input.is_joy_button_pressed(0, JOY_BUTTON_A) == false and App.pad:
		var held := Input.get_joy_axis(0, JOY_AXIS_TRIGGER_RIGHT) > 0.6
		hold = hold + dt if held else 0.0
		var need := 0.45 if App.settings.hold_end else 0.02
		if held and hold >= need and hold - dt < need: end_turn()
	if act_bar.visible and cards.has(sel): _place_bar()
	end_b.modulate.a = lerpf(end_b.modulate.a, 0.6 if playing and not end_b.disabled else 1.0, 1.0 - exp(-dt * 14.0))  # it still works, but something is being shown first
	stage.weather.modulate.a = 1.0

const SIDE := ["guard", "res", "relic", "orbit"]
var swing := false
func wait(t: float) -> void:
	var left := App.t(t)
	while left > 0 and not rush and not swing and is_inside_tree():
		await get_tree().process_frame
		left -= get_process_delta_time()

# ---------------------------------------------------------------- choosing
func _busy() -> bool: return over or c == null or c.s.over != ""

func _card_pressed(v: CardView) -> void:
	if _busy(): return
	if playing: rush = true
	if c.s.pick != null: return
	if not c.s.hand.has(v.iid): return
	if sel == v.iid and not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		try_play()
		return
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		pressed_card = v
		press_at = get_global_mouse_position()
		if sel == v.iid:
			v.set_meta("again", true)
			return
	select(v.iid)

func select(iid: String) -> void:
	if iid == sel and not aiming: return
	cancel(false)
	sel = iid
	if cards.has(iid):
		cards[iid].chosen = true
		if not cards[iid].has_focus(): cards[iid].grab_focus()
	Sound.sfx("raise")
	_bar()
	_refresh()
	_fan()

func cancel(sound: bool = true) -> void:
	if sel != "" and cards.has(sel):
		cards[sel].chosen = false
		cards[sel].queue_redraw()
	if sound and (sel != "" or mem_sel or not prop.is_empty()): Sound.sfx("back")
	sel = ""
	aiming = false
	mem_sel = false
	strug = false
	dragging = false
	pressed_card = null
	prop = {}
	pre = {}
	confirm_box.visible = false
	act_bar.visible = false
	_hero_step(false)
	hero_plate.modulate.a = 1.0
	_refresh()
	_fan()

## The Play / Feed choice that sits over a selected card.
func _bar() -> void:
	UI.clear(act_bar)
	act_bar.visible = sel != "" and prop.is_empty() and not dragging
	if not act_bar.visible: return
	var e := c.play_error(sel, _first_target())
	var pb := UI.button("%s  [%s]" % [UI.T("Play"), "A" if App.pad else "Enter"], try_play, {"size": 25, "hot": e == ""})
	pb.disabled = e != ""
	pb.focus_mode = Control.FOCUS_NONE
	if e != "": App.tip(pb, e)
	act_bar.add_child(pb)
	var fe := feed_reason()
	var fb := UI.button("%s  [%s]" % [UI.T("Feed"), App.key_name("feed")], propose_first, {"size": 25})
	fb.disabled = fe != ""
	fb.focus_mode = Control.FOCUS_NONE
	App.tip(fb, fe if fe != "" else UI.T("Give this card to the sun for the rest of the fight. Cancel one matching move and play it yourself next turn."))
	act_bar.add_child(fb)
	_place_bar()
func _place_bar() -> void:
	act_bar.reset_size()
	var v: CardView = cards[sel]
	var y := v.position.y + CardView.BASE.y * (1.0 - v.scale.y) - act_bar.size.y - 14
	act_bar.position = Vector2(clampf(v.position.x + CardView.BASE.x / 2 - act_bar.size.x / 2, 20, size.x - act_bar.size.x - 20), y)

func _first_target() -> int:
	var l := c.living()
	return l[0].eid if not l.is_empty() else -1

func feed_reason() -> String:
	if sel == "": return UI.T("Choose a card first.")
	var why := ""
	for f in c.living():
		for o in f.tiles.size():
			var e := c.feed_error(sel, f.eid, o)
			if e == "": return ""
			if why == "" or not e.begins_with("Needs"): why = e
	return why

func try_play() -> void:
	if sel == "" or _busy(): return
	var d := c.def(sel)
	if d.target == "enemy":
		if c.play_error(sel, _first_target()) != "":
			_nope(c.play_error(sel, _first_target()))
			return
		var l := c.living()
		if l.size() == 1: play_on(l[0].eid)
		else:
			aiming = true
			act_bar.visible = false
			_say(UI.T("Choose an enemy."))
			plates[l[0].eid].grab_focus()
			_refresh()
			_fan()
	else: play_on(-1)

func play_on(eid: int) -> void:
	if sel == "": return
	var target := eid if c.def(sel).target == "enemy" else -1
	var e := c.play_error(sel, target)
	if e != "":
		_nope(e)
		return
	submit({"t": "play", "iid": sel, "target": target})

func propose_first() -> void:
	if sel == "": return
	var why := feed_reason()
	if why != "":
		_nope(why)
		return
	var options := []
	for f in c.living():
		for o in f.tiles.size():
			if c.feed_error(sel, f.eid, o) == "": options.append([f.eid, o])
	var i := 0
	if not prop.is_empty(): i = (options.find([prop.eid, prop.ord]) + 1) % options.size()
	propose(options[i][0], options[i][1], options.size() == 1)

func _tile_clicked(t: IntentTile) -> void:
	if _busy(): return
	if playing: rush = true
	if mem_sel:
		play_memory(t.eid)
		return
	if sel == "":
		var odd := _odd_donor(t)
		if t.lock: _say(UI.T("Stitched shut. This move cannot be stolen."))
		elif c.any_feeds(): _say(UI.T("Any card from your deck can cancel this move right now. Select one first."))
		elif odd != "": _say(UI.T("Select a %s card first, or %s. It can cancel this move.") % [DB.SUIT_NAME[c.feeds_on(t.k)], UI.T(c.def(odd).name)])
		else: _say(UI.T("Select a %s card first. It can cancel this move.") % DB.SUIT_NAME[c.feeds_on(t.k)])
		return
	var e := c.feed_error(sel, t.eid, t.ord)
	if e != "":
		_nope(e)
		return
	if not prop.is_empty() and prop.eid == t.eid and prop.ord == t.ord: commit_feed()
	else: propose(t.eid, t.ord)

## `sure` is false when a shortcut picked the move for the player: then it is always shown first.
func propose(eid: int, ord: int, sure: bool = true) -> void:
	prop = {"eid": eid, "ord": ord}
	dragging = false
	aiming = false
	pre = c.preview({"t": "feed", "iid": sel, "eid": eid, "ord": ord})
	var lethal: bool = pre.over == "loss"
	if not App.settings.confirm_feed and not lethal and sure:
		commit_feed()
		return
	Sound.sfx("raise")
	act_bar.visible = false
	UI.clear(confirm_box)
	var t: Dictionary = c.foe(eid).tiles[ord]
	var m := c.to_memory(t.k, t.n, sel, c.foe(eid).id)
	var v := UI.vbox(8)
	var back: bool = c.trait_of(c.foe(eid), "cling") and not c.foe(eid).flag.has("cling")  # this one hands the card straight back
	var wide := UI.fs(100) > 115  # large print: broader and briefer, so the Memory and the hand stay in sight
	var ww := 520.0 if not wide else 790.0
	for e in tiles: for tt in tiles[e]: ww = minf(ww, tt.position.x - 24 - 70)  # it stops short of the first enemy's moves, however low they hang
	ww = maxf(minf(ww, sockets.position.x - 24 - 70), 430.0)
	var tight := wide and ww < 640.0
	v.add_child(UI.title(UI.T("Feed %s to the sun?") % DB.cards[c.s.cards[sel].id].name, 36, UI.SUN, {"wrap": ww}))
	var mine := UI.rich(_standing(), 23, ww, UI.DIM)  # it may cover your plate, and then it carries what the plate says
	v.add_child(mine)
	mine.visible = false
	v.add_child(UI.rich("[b]%s[/b]  %s" % [UI.T("Now"), UI.T("%s %s from %s will not happen.") % [DB.SUIT_NAME[t.k], ("+%d" if t.k == "T" else "%d") % t.n, DB.enemies[c.foe(eid).id].name]], 23, ww))
	v.add_child(UI.rich("[b]%s[/b]  %s%s" % [UI.T("Next turn"), UI.mark(IntentTile.reward(m.k, c.mem_total(m)).replace(UI.T(", next turn"), ""), "#65d5cb") + _extra(m), "  " + UI.T("A Memory can hold %d at most.") % m.n if m.n < t.n and not m.has("small") else ""], 23, ww))
	if Describe.keepsake(m.get("from", "")) != "" and not m.has("small"): v.add_child(UI.rich("[b]%s[/b]  %s" % [UI.T("Keepsake"), UI.mark(UI.T(Describe.keepsake(m.from)), "#ffd58a")], 23, ww))
	if m.has("small"): v.add_child(UI.rich("[b]%s[/b]  %s" % [UI.T("Small meal"), UI.T("Printed at 0, so it buys half the move, rounded up, and no keepsake.") if c.to_memory(t.k, t.n, "", c.foe(eid).id).n >= t.n else UI.T("Printed at 0, so it buys half of the %d a Memory can hold, rounded up, and no keepsake.") % c.to_memory(t.k, t.n, "", c.foe(eid).id).n], 23, ww, UI.REDTEXT))
	if pre.get("taken_back", false): v.add_child(UI.rich("[b]%s[/b]  %s" % [UI.T("Careful"), UI.T("%s takes this Memory back if a hit of its own gets through your Guard. As things stand, it will.") % DB.enemies[c.foe(int(pre.thief)).id].name], 23, ww, UI.REDTEXT))
	if back: v.add_child(UI.rich("[b]%s[/b]  %s" % [UI.T("The card"), UI.T("comes straight back to your discard pile. This enemy only lets that happen once.") if not wide else UI.T("comes straight back to your discard pile, this once.")], 23, ww, UI.TEAL))
	elif not tight and App.profile.get("fights", 0) < (6 if not wide else 3): v.add_child(UI.rich("[b]%s[/b]  %s" % [UI.T("The card"), UI.T("leaves your deck until this fight ends, then comes back.")], 23, ww))
	var blows := Bot.attacks_left(c) - 1  # everyone learns this once, and it should not be by standing there for ten turns
	if Bot.is_attack(c, sel) and not back and (blows <= 0 or blows == 1 and c.living().reduce(func(n, f): return n + f.hp, 0) > 25): v.add_child(UI.rich("[b]%s[/b]  %s" % [UI.T("Careful"), UI.T("That leaves you no Fang cards for the rest of this fight, only the ones you steal.") if blows <= 0 else UI.T("That leaves you one Fang card for the rest of this fight.")], 23, ww, UI.REDTEXT))
	# Told from what will really happen, not from counting: some cards cool the sun as they go in.
	var h: int = 3 if pre.bite else int(pre.hunger)
	var ht: String
	if pre.bite: ht = UI.T("Third tooth. The sun bites, straight through Guard, and all three go out.")
	elif h <= c.s.hunger: ht = UI.T("This one is engraved. It cools the sun first, so %d of 3 teeth stay lit.") % h
	elif not tight and App.profile.get("fights", 0) < (6 if not wide else 3): ht = UI.T("Tooth %d of 3. The third costs %d HP, straight through Guard. Lit teeth stay lit after the fight.") % [h, c.bite_cost()]
	else: ht = UI.T("Tooth %d of 3. The third costs %d HP.") % [h, c.bite_cost()]
	v.add_child(UI.rich("[b]%s[/b]  %s" % [UI.T("Hunger"), ht], 23, ww, UI.REDTEXT if h >= 3 else UI.BONE))
	var given: Array = c.s.get("still", []).map(func(q): return Describe.effect(q.fx, q.up, {"id": "", "pool": ""}, [q.fx], 0))
	if not given.is_empty(): v.add_child(UI.rich("[b]%s[/b]  %s" % [UI.T("You give up"), " ".join(given)], 23, ww, UI.REDTEXT))
	for l in pre.get("lost", []): v.add_child(UI.rich("[b]%s[/b]  %s" % [UI.T("You pay"), UI.T("%d HP now. %s") % [l[0], UI.T(l[1])]], 23, ww, UI.REDTEXT))
	if not lethal: v.add_child(_cost_strip(int(c.forecast().left), int(pre.left), ww))
	if lethal: v.add_child(UI.label(UI.T("This will kill you."), 32, UI.REDTEXT, UI.heavy))
	var row := UI.hbox(12)
	var y := UI.button(("%s  [%s]" % [UI.T("Feed it") if not lethal else UI.T("Feed it anyway"), "A" if App.pad else "Enter"]), commit_feed, {"hot": not lethal, "danger": lethal, "size": 26})
	var n := UI.button("%s  [%s]" % [UI.T("Keep it"), App.key_name("menu")], cancel, {"size": 26})
	row.add_child(y)
	row.add_child(n)
	v.add_child(row)
	confirm_box.add_child(v)
	confirm_box.visible = true
	confirm_box.reset_size()
	var cm := confirm_box.get_combined_minimum_size()
	# On the left, under your own plate: the teeth, the enemy and the card itself stay in sight beside it.
	# Never over the Memory slot: a long question moves up over your plate, which it repeats, and only then shrinks.
	var under := mem_slot.position.y - 44
	if under - cm.y < 28 + 178 * big - 4:
		mine.visible = true
		confirm_box.reset_size()
		cm = confirm_box.get_combined_minimum_size()
	var k := clampf((under - 16) / cm.y, 0.6, 1.0)
	confirm_box.scale = Vector2(k, k)
	confirm_box.position = Vector2(24, clampf(under - cm.y * k, 16, 28 + 190 * big))
	_hero_step(true)
	hero_plate.modulate.a = 0.0 if mine.visible else 1.0  # the question has the same numbers in it
	_fan()
	if App.pad or not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT): (y if not lethal else n).grab_focus()
	_refresh()

## Your own plate in one line.
func _standing() -> String:
	var out := ["[b]%s[/b]" % DB.HEROES[c.s.hero].name, UI.T("[b]%d / %d[/b] HP") % [c.s.hp, c.s.max_hp], UI.T("[b]%d[/b] Guard") % c.s.guard]
	match c.s.hero:
		"breakwater": out.append(UI.T("[b]%d[/b] Surge") % c.s.surge)
		"mirror": out.append(UI.T("[b]%d[/b] Facets") % c.s.facet)
		"puller": out.append(UI.T("[b]%d[/b] Ivory") % c.s.ivory)
		"gardener": out.append(UI.T("[b]%d[/b] Briar in the field") % c.living().reduce(func(n, f): return n + f.briar, 0))
		"astronomer": out.append(UI.T("next play in [b]%s[/b]") % UI.T(["Dawn", "Noon", "Dark"][c.s.orbit]))
	return "   ".join(out)

## Whoever offers the card walks out under the mouth with it, so the question never stands in front of them.
func _hero_step(on: bool) -> void:
	var to := home_x
	if on and hero.hit_rect().position.x < confirm_box.position.x + confirm_box.size.x * confirm_box.scale.x:
		to = maxf(home_x, confirm_box.position.x + confirm_box.size.x * confirm_box.scale.x + minf(hero.bounds.x * 0.36, 150.0))
		for eid in tiles: for t in tiles[eid]: if t.position.y + t.size.y > hero.hit_rect().position.y + 20: to = minf(to, t.position.x - 130)  # a tall one's moves hang low: stop short of them
		to = maxf(to, home_x)
		if to > size.x * 0.42: to = home_x  # large print: there is no room left to step into
	if step_t != null: step_t.kill()
	if is_equal_approx(hero.position.x, to): return
	if App.still() or App.t(1) == 0.0:
		hero.position.x = to
		return
	step_t = create_tween()
	step_t.tween_property(hero, "position:x", to, App.t(0.2)).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

## What the whole turn costs with and without this Feed, as two bars.
func _cost_strip(plain: int, now: int, ww: float) -> Control:
	var b := Control.new()
	b.custom_minimum_size = Vector2(ww, UI.fs(74))
	b.draw.connect(func():
		var hp: int = c.s.hp
		for i in 2:
			var left: int = plain if i == 0 else now
			var y := i * b.size.y * 0.5
			var f := UI.fs(23)
			b.draw_string(UI.bold if i == 0 else UI.heavy, Vector2(0, y + f), UI.T("Turn as it stands") if i == 0 else UI.T("If you Feed"), HORIZONTAL_ALIGNMENT_LEFT, -1, f, UI.DIM if i == 0 else UI.BONE)
			var x0 := 24.0 + UI.bold.get_string_size(UI.T("Turn as it stands"), HORIZONTAL_ALIGNMENT_LEFT, -1, f).x
			var r := Rect2(x0, y + 5, b.size.x - x0 - UI.heavy.get_string_size(UI.T("%d HP left") % 100, HORIZONTAL_ALIGNMENT_LEFT, -1, f).x - 16, f - 1)
			b.draw_rect(r, Color("#1c0d0a"))
			b.draw_rect(Rect2(r.position, Vector2(r.size.x * hp / c.s.max_hp, r.size.y)), Color("#7c2a18"))
			b.draw_rect(Rect2(r.position, Vector2(r.size.x * left / c.s.max_hp, r.size.y)), UI.SUN if i == 1 else Color("#b98a45"))
			b.draw_rect(r, UI.INK, false, 2)
			b.draw_string(UI.heavy, Vector2(r.end.x + 14, y + f), UI.T("%d HP left") % left, HORIZONTAL_ALIGNMENT_LEFT, -1, f, UI.TEAL if left >= hp else (UI.REDTEXT if left <= 0 else UI.BONE)))
	return b

func struggle() -> void:
	if _busy(): return
	cancel(false)
	if c.living().size() == 1: submit({"t": "struggle", "target": _first_target()})
	else:
		strug = true
		aiming = true
		_say(UI.T("Choose an enemy."))
		plates[_first_target()].grab_focus()
		_refresh()
func can_struggle() -> bool: return c.recyclable() == 0 and not c.s.struggled and not _busy()

func commit_feed() -> void:
	if prop.is_empty() or sel == "": return
	submit({"t": "feed", "iid": sel, "eid": prop.eid, "ord": prop.ord})

func memory_pressed() -> void:
	if _busy(): return
	if playing: rush = true
	if c.s.ready == null:
		_say(UI.T("No Memory yet. Feed a card to steal a move."))
		return
	cancel(false)
	if c.s.ready.k == "F" and c.living().size() > 1:
		mem_sel = true
		aiming = true
		_say(UI.T("Choose an enemy."))
		plates[_first_target()].grab_focus()
		_refresh()
	else: play_memory(_first_target() if c.s.ready.k == "F" else -1)
func play_memory(eid: int) -> void: submit({"t": "mem", "target": eid if c.s.ready != null and c.s.ready.k == "F" else -1})

func foe_clicked(eid: int) -> void:
	if _busy() or c.foe(eid).hp <= 0: return
	if playing: rush = true
	if strug: submit({"t": "struggle", "target": eid})
	elif mem_sel: play_memory(eid)
	elif sel != "" and prop.is_empty(): play_on(eid)
	elif can_struggle() and c.s.hand.is_empty(): submit({"t": "struggle", "target": eid})
	elif sel == "": Piles.enemy(c, eid)

func end_turn() -> void:
	if _busy() or App.main.modal_open(): return
	if c.s.pick != null: return
	if not prop.is_empty():  # one question at a time
		_say(UI.T("Feed it or keep it first."))
		return
	# The rules are already ahead of the picture: the key hurries the picture, and never ends a turn nobody has seen.
	if playing: rush = true
	if not _open(): return
	var unused := []
	if App.settings.end_warn:
		if c.s.ready != null: unused.append(UI.T("Your stolen Memory is unused. It fades when you end the turn."))
		var can := 0
		for i in c.s.hand: if c.cost(i) <= c.s.spark and not c.def(i).get("junk", false): can += 1
		if can > 0 and c.s.spark > 0: unused.append(UI.T("You still have a card you can play."))
		if c.forecast().get("dies", false): unused.push_front(UI.T("This will kill you."))
	if not unused.is_empty() and (c.s.ready != null or unused.size() > 1 or unused[0] == UI.T("This will kill you.")):
		App.main.ask(UI.T("End the turn?"), "\n".join(unused), UI.T("End turn"), func(): submit({"t": "end"}), UI.T("Keep playing"))
	else: submit({"t": "end"})

func submit(cmd: Dictionary) -> void:
	if _busy(): return
	if playing and not _my_turn():  # the hand on screen is not this turn's yet: hurry, and take nothing back
		rush = true
		return
	var cc := c
	var e := App.act({"t": "combat", "cmd": cmd})
	if e != "":
		_nope(e)
		return
	if playing: rush = true
	if banner.modulate.a > 0.0:
		if banner_t != null: banner_t.kill()
		banner_t = create_tween()
		banner_t.tween_property(banner, "modulate:a", 0.0, 0.1)
	queue.append({"ev": cc.ev.duplicate(true), "s": _snap(cc), "cmd": cmd})
	end_b.disabled = not _open()
	if cmd.t == "feed" and cards.has(cmd.iid): cards[cmd.iid].set_meta("fed", true)  # over the others until the sun has it
	var idle := not playing
	playing = true  # the rules are already a step ahead of the table: no number may be worked out from them until the table has caught up
	cancel(false)
	if idle: _run_queue()

## True once this turn's hand and moves are on the table. A boss that changes form closes it again until its new moves are out.
func _my_turn() -> bool: return c.s.over == "" and seen == int(c.s.turn)
## And true a moment later, so a press meant for the last turn is not spent on this one. The button lights up when it will answer.
func _open() -> bool: return _my_turn() and Time.get_ticks_msec() - seen_at >= 350
func _see(n: int) -> void:
	if seen == n: return
	seen = n
	seen_at = Time.get_ticks_msec()
func _nope(why: String) -> void:
	Sound.sfx("error")
	_say(why)
	if cards.has(sel):
		var v: CardView = cards[sel]
		v.rotation = 0.06
func _say(t: String) -> void:
	App.main.say(t)

# ---------------------------------------------------------------- playback
func _run_queue() -> void:
	playing = true
	while not queue.is_empty():
		var b: Dictionary = queue.pop_front()
		rush = not queue.is_empty()
		for i in b.ev.size():
			var e: Dictionary = b.ev[i]
			if not is_inside_tree(): return
			_note(e, b.s)
			# Small gains between a swing and its contact happen alongside it, so the blow lands when the blade does.
			if swing and not e.k in SIDE: swing = false
			await _show(e, b.s)
			if e.k == "play" and i + 1 < b.ev.size() and b.ev[i + 1].k in SIDE: swing = b.ev.slice(i + 1).any(func(x): return x.k == "dmg")
		swing = false
		if not is_inside_tree(): return
		if queue.is_empty(): _sync(b.s)
	rush = false
	playing = false
	if c.s.over != "": _finish()
	elif App.trial >= 0 and c.s.turn > _limit(): _finish()
	else: _after()

func _after() -> void:
	_see(c.s.turn)
	if App.trial >= 0: _trial_goal()
	if c.s.pick != null: _open_pick()
	_refresh()
	_hint()
	if not App.main.modal_open():
		var f := get_viewport().gui_get_focus_owner()
		if f == null or not is_instance_valid(f) or not f.is_visible_in_tree():
			var h := first_focus()
			if h != null: h.grab_focus()

func first_focus() -> Control:
	if cards.has(last_focus_card) and order.has(last_focus_card): return cards[last_focus_card]
	for i in order: if cards.has(i): return cards[i]
	return end_b

func _fly(v: CardView, to: Vector2, t: float, sc: float = 0.25, spin: float = 0.6) -> void:
	v.set_meta("flying", true)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.focus_mode = Control.FOCUS_NONE
	v.chosen = false
	v.z_index = 45
	if App.still():  # it goes out where it stands
		var fade := v.create_tween()
		fade.tween_property(v, "modulate:a", 0.0, App.t(0.2))
		fade.tween_callback(v.queue_free)
		return
	if App.t(t) == 0:
		v.queue_free()
		return
	var tw := v.create_tween().set_parallel(true)
	tw.tween_property(v, "position", to - CardView.BASE * Vector2(0.5, 1), App.t(t)).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_property(v, "scale", Vector2(sc, sc), App.t(t)).set_ease(Tween.EASE_IN)
	tw.tween_property(v, "rotation", spin, App.t(t))
	tw.chain().tween_callback(v.queue_free)

func _foe_at(eid: int) -> Vector2: return foes[eid].centre()
func _hero_at() -> Vector2: return hero.centre()

func _show(e: Dictionary, s: Dictionary) -> void:
	match e.k:
		"play":
			_mark_now = ""
			var v: CardView = cards.get(e.iid)
			disp.spark = maxi(0, disp.spark - e.cost)
			order.erase(e.iid)
			cards.erase(e.iid)
			_fan()
			if v != null:
				v.set_meta("flying", true)
				v.chosen = false
				v.z_index = 45
				if App.t(1) > 0:
					var tw := v.create_tween().set_parallel(true)
					tw.tween_property(v, "position", Vector2(size.x * 0.5 - 125, size.y * 0.42), App.t(0.11)).set_ease(Tween.EASE_OUT)
					tw.tween_property(v, "scale", Vector2(0.86, 0.86), App.t(0.11))
					tw.tween_property(v, "rotation", -0.04, App.t(0.11))
			Sound.sfx("play")
			var land := _pose_for(e.suit, e.id, e.target)
			await wait(0.14)
			if v != null and DB.cards[e.id].get("burn", false):
				if App.t(1) > 0: v.create_tween().tween_property(v, "burn", 0.85, App.t(0.26))
				_fly(v, pile_w.spent.position + Vector2(45, 60), 0.26)
			elif v != null: _fly(v, pile_w.disc.position + Vector2(45, 60), 0.24)
			if land > 0.14: await wait(land - 0.14)
		"memory":
			mem_slot.spend()
			disp.ready = null
			_mark_now = MARKS.get(e.get("from", ""), "slash") if e.get("from", "") != "" else ""
			await _show_memory(e)
		"dmg":
			var f: Dictionary = disp.foes[e.eid]
			f.hp = e.hp
			f.guard = maxi(0, f.guard - e.blocked)
			var p := _foe_at(e.eid)
			var big: bool = e.n >= 12
			if e.get("suit", "") != "" or e.n > 0:
				fx.mark(_mark_now if _mark_now != "" else HERO_MARK[c.s.hero], p, 1.0, UI.BONE if not big else UI.SUN, 170 + mini(e.n, 30) * 5)
				fx.burst(p + Vector2(randf_range(-20, 20), randf_range(-26, 26)), UI.RED if e.n > 0 else UI.TEAL, 46 + mini(e.n, 30) * 2)
			if e.blocked > 0: fx.number(p + Vector2(-70, 10), "%d" % e.blocked, UI.TEAL, 46)
			if e.n > 0:
				fx.number(p + Vector2(20, -50), str(e.n), UI.BONE if not big else UI.SUN, 62 + mini(e.n, 30))
				fx.scraps(p, [UI.BONE, UI.RED, Color("#0d2e35")], 7 + mini(e.n, 14), 360 + e.n * 10)
			foes[e.eid].hurt(e.n, e.n == 0)
			Sound.sfx("block" if e.n == 0 else ("heavy" if big else ("hit_" + DB.HEROES[c.s.hero].art if e.get("suit", "") == "F" else "strike")))
			var last: bool = e.hp <= 0
			if big: stage.shake(4 + mini(e.n, 40) * 0.25)
			if big or last: _punch(p, 0.012 + 0.0006 * mini(e.n, 40) + (0.012 if last else 0.0))
			_refresh_plates()
			await wait(0.13 if not last else 0.22)  # the last blow is held a moment before anything falls
		"heal":
			disp.hp = mini(disp.max_hp, disp.hp + e.n)
			fx.number_on(hero, Vector2(0, -120), "+%d" % e.n, Color("#8fd77a"), 56)
			fx.embers(_hero_at(), Vector2(80, 120), 14)
			Sound.sfx("heal")
			_refresh_plates()
			await wait(0.1)
		"guard":
			disp.guard += e.n
			fx.fan(hero.position + Vector2(20, -hero.bounds.y * 0.5), UI.TEAL, 130 + mini(e.n, 20) * 3, 1.0)
			fx.number(hero.position + Vector2(30, -hero.bounds.y * 0.5 - 90), "+%d" % e.n, UI.BONE, 56)
			Sound.sfx("guard")
			_refresh_plates()
			await wait(0.07)
		"spark":
			disp.spark = clampi(disp.spark + e.n, 0, 9)
			spark_w.pop = 1.0
			await wait(0.03)
		"res":
			disp[e.what] = maxi(0, int(disp[e.what]) + e.n)
			hero_plate.pop = 1.0
			if e.what == "surge" and e.n > 0: fx.wave(hero.position + Vector2(0, -30), 260)
			elif e.what == "surge": fx.wave(hero.position + Vector2(120, -60), 420)
			elif e.what == "facet": fx.shards(_hero_at() + Vector2(70, -60), 5)
			elif e.what == "ivory": fx.scraps(_hero_at() + Vector2(40, -60), [UI.BONE], 5, 260)
			await wait(0.05)
		"orbit":
			disp.orbit = e.to
			hero_plate.pop = 1.0
			fx.ring(_hero_at() + Vector2(0, -60), [UI.SUN, UI.RED, UI.TEAL][e.to], 170)
			fx.prop("orrery", 170, Vector2(0.5, 0.5), [[0.0, hero.top() + Vector2(0, 30), TAU / 3.0 * (e.to - 1), 0.8, 0.0], [0.25, hero.top() + Vector2(0, 20), TAU / 3.0 * (e.to - 0.6), 1.0, 0.9], [0.6, hero.top() + Vector2(0, 20), TAU / 3.0 * e.to, 1.0, 0.9], [1.0, hero.top(), TAU / 3.0 * e.to, 1.1, 0.0]], App.t(0.7), {"glow": [UI.TEAL, UI.SUN, Color("#a58be0")][e.to]})
			Sound.sfx("orbit")
			await wait(0.05)
		"ready":
			disp.pending = s.pending
			if s.ready != null and App.t(1) > 0 and not App.still():
				_carry(s.ready, s.ready.n, mem_slot.pocket(), mem_slot.global_position + Vector2(79, 84) * big, 0.3, 1.0)
				await wait(0.26)
			disp.ready = s.ready
			mem_slot.unfold()
			fx.compass(mem_slot.global_position + Vector2(79, 84) * big, UI.SUN, 150)
			Sound.sfx("ready")
			await wait(0.16)
		"expire":
			mem_slot.burn()
			disp.ready = null
			Sound.sfx("expire")
			await wait(0.18)
		"power":
			fx.compass(_hero_at() + Vector2(0, -40), UI.SUN, 170)
			hero.pulse_col = Color(UI.SUN, 0.8)
			Sound.sfx("power")
			await wait(0.16)
		"feed":
			await _show_feed(e, s)
		"hunger":
			disp.hunger = e.n
			if e.get("cool", false): sun.lit = e.n
			else: sun.light(e.n)
			stage.teeth = e.n
			Sound.sfx("tooth")
			await wait(0.16)
		"bite":
			disp.hunger = 0
			sun.light(3)
			sun.ghost = 0
			Sound.hold_breath()
			stage.darken(0.62, App.t(0.12))
			await wait(0.2)
			sun.bite()
			Sound.sfx("bite")
			await wait(0.17)
			sun.lit = 0
			stage.teeth = 0
			stage.shake(15)
			hero.hurt(14)
			fx.burst(_hero_at(), UI.RED, 170, 15)
			fx.thread(sun.position + Vector2(0, 60), _hero_at(), UI.RED, 0.4)
			stage.darken(0.0, App.t(0.5))
			await wait(0.16)
		"lose":
			disp.hp = maxi(0, disp.hp - e.n)
			fx.number_on(hero, Vector2(0, -90), "-%d" % e.n, UI.REDTEXT, 70)
			hero.flash(0.7)
			_refresh_plates()
			await wait(0.12)
		"draw":
			if not cards.has(e.iid): _add_card(e.iid, s, (pile_w.disc if e.get("from", "") == "disc" else pile_w.draw).position + Vector2(45, 60))
			if not order.has(e.iid): order.append(e.iid)
			var z: Array = disp.disc if e.get("from", "") == "disc" else disp.draw
			if not z.is_empty(): z.pop_back()
			_fan()
			Sound.sfx("draw")
			await wait(0.055)
		"make":
			if e.zone == "hand" and s.hand.has(e.iid):
				_add_card(e.iid, s, _hero_at())
				order.append(e.iid)
				_fan()
			await wait(0.05)
		"discard":
			_leave(e.iid, pile_w.disc)
			await wait(0.05)
		"burn":
			if cards.has(e.iid):
				var v: CardView = cards[e.iid]
				order.erase(e.iid)
				cards.erase(e.iid)
				v.set_meta("flying", true)
				if App.t(1) > 0: v.create_tween().tween_property(v, "burn", 1.0, App.t(0.35))
				get_tree().create_timer(App.t(0.36)).timeout.connect(v.queue_free)
				_fan()
			fx.embers(pile_w.spent.position + Vector2(45, 20), Vector2(40, 20), 12)
			Sound.sfx("burn")
			await wait(0.06)
		"shuffle":
			disp.draw = s.draw.duplicate()
			disp.disc = []
			Sound.sfx("shuffle")
			pile_w.draw.pop = 1.0
			await wait(0.14)
		"discard_hand":
			for i in order.duplicate(): if not (s.cards.has(i) and DB.cards[s.cards[i].id].get("keep", false)): _leave(i, pile_w.disc)
		"end":
			_refresh_tiles_for([])
			Sound.sfx("enemy_turn")
			await wait(0.12)
		"thorn":
			foes[e.eid].flash(0.5)
			fx.thorns(foes[e.eid].position, disp.foes[e.eid].briar)
			Sound.sfx("briar")
			await wait(0.16)
		"briar":
			var f: Dictionary = disp.foes[e.eid]
			f.briar = maxi(0, f.briar + e.n)
			if e.get("over", 0) > 0:  # what will not fit is said out loud, not swallowed
				_tag(e.eid, UI.T("Briar is full at %d. %d more did not take.") % [f.briar, e.over])
				if e.n == 0:
					Sound.sfx("block")
					await wait(0.2)
					return
			fx.thorns(foes[e.eid].position, 1)
			Sound.sfx("briar")
			_refresh_plates()
			await wait(0.07)
		"fguard":
			disp.foes[e.eid].guard += e.n
			var gf: Actor = foes[e.eid]
			if gf.idle == "idle" and gf.has_pose("guard"): gf.act_pose("guard", 0.6, Color(UI.TEAL, 0.2))
			else: gf.swell(Color(UI.TEAL, 0.9), false)
			fx.fan(_foe_at(e.eid) + Vector2(-30, 0), UI.TEAL, 170, -1.0)
			fx.number_on(foes[e.eid], Vector2(-30, -120), "+%d" % e.n, UI.BONE, 56)
			if e.get("text", "") != "": _tag(e.eid, e.text)
			Sound.sfx("guard")
			_refresh_plates()
			await wait(0.18)
		"fpower":
			disp.foes[e.eid].power += e.n
			var pf: Actor = foes[e.eid]
			if pf.idle == "idle" and pf.has_pose("windup") and not App.still():  # it rears up to take the Star
				pf.act_pose("windup", 0.34, Color(UI.SUN, 0.9))
				var up := pf.create_tween()
				up.tween_property(pf, "hover", 26.0, App.t(0.16)).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
				up.tween_property(pf, "hover", 0.0, App.t(0.26)).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT).set_delay(App.t(0.1))
			else: pf.swell(Color(UI.RED, 1.0), true)
			fx.compass(_foe_at(e.eid), UI.SUN, 150)
			fx.number_on(foes[e.eid], Vector2(0, -60), "+%d" % e.n, UI.SUN, 54)
			if e.get("text", "") != "": _tag(e.eid, e.text)
			Sound.sfx("power")
			_refresh_plates()
			await wait(0.2)
		"blunt":
			fx.number_on(foes[e.eid], Vector2(0, -110), "-%d" % e.n, UI.TEAL, 46)
			_set_tiles(s.foes[e.eid], false)
			await wait(0.08)
		"sharpen":
			fx.number_on(foes[e.eid], Vector2(0, -110), "+%d" % e.n, UI.RED, 46)
			_set_tiles(s.foes[e.eid], false)
			await wait(0.08)
		"turned":
			_tag(e.eid, UI.T("The other turns about"))
			_set_tiles(s.foes[e.eid], true)
			Sound.sfx("page")
			await wait(0.2)
		"snatch":
			_tag(e.eid, UI.T("It takes its move back"))
			if disp.pending != null: _carry(disp.pending, disp.pending.n, mem_slot.pocket(), foes[e.eid].centre(), 0.4, 0.5)
			disp.pending = null
			mem_slot.queue_redraw()
			Sound.sfx("expire")
			await wait(0.34)
		"holds":
			_tag(e.eid, UI.T("It holds on, and starts to change"))
			foes[e.eid].swell(Color(UI.RED, 1.0), true)
			await wait(0.16)
		"rule":
			_set_tiles(s.foes[e.eid], false)
			_tag(e.eid, e.text)
			Sound.sfx("star")
			await wait(0.16)
		"die":
			disp.foes[e.eid].hp = 0
			foes[e.eid].die()
			for t in tiles[e.eid]: t.queue_free()
			tiles[e.eid] = []
			fx.embers(_foe_at(e.eid), Vector2(110, 140), 46)
			fx.scraps(_foe_at(e.eid), [UI.BONE, UI.RED, UI.INK, UI.SUN], 26, 520)
			stage.shake(8)
			Sound.sfx("die")
			await wait(0.3)
		"relic":
			for r in relic_row.get_children(): if r.id == e.id: r.ping()
			if friend != null and friend.id == e.id: await _friend_act()
			await wait(0.02)
		"act":
			var list: Array = tiles[e.eid]
			if e.ord < list.size():
				list[e.ord].bump = 1.0
				if list[e.ord].state == "": list[e.ord].state = "done"
			if e.suit == "F":
				var a: Actor = foes[e.eid]
				var id: String = c.s.foes[e.eid].id
				if THROWS.has(id):
					a.cast()
					Sound.sfx("throw")
					await wait(0.17)
					fx.shot(THROWS[id], a.centre() + Vector2(-60, -30), _hero_at() + Vector2(20, 0), App.t(0.17), 2.4 if THROWS[id] in ["paper", "coin"] else 1.6)
					if e.n >= 14: for q in 2: fx.shot(THROWS[id], a.centre() + Vector2(-60, -70 + q * 90), _hero_at() + Vector2(20, -40 + q * 80), App.t(0.17) + q * 0.02, 1.5)
					await wait(0.17)
				else:
					a.attack(a.reach_to(home_x), e.n >= 14)
					await wait(a.contact(e.n >= 14))
			else:
				for i in 40:  # home first, then the next thing
					if absf(foes[e.eid].root.x) < 24.0 or App.t(1) == 0.0: break
					await get_tree().process_frame
				if e.suit == "T" and foes[e.eid].has_pose("windup") and foes[e.eid].idle == "idle": foes[e.eid].act_pose("windup", 0.3)
				await wait(0.05)
				if e.suit == "S":
					foes[e.eid].swell(Color(UI.TEAL, 0.9), false)
					fx.fan(_foe_at(e.eid) + Vector2(-30, 0), UI.TEAL, 170, -1.0)
		"hurt":
			disp.hp = e.hp
			disp.guard = e.guard
			var p := _hero_at()
			if e.blocked > 0:
				fx.fan(hero.position + Vector2(30, -hero.bounds.y * 0.5), UI.TEAL, 150, 1.0)
				fx.number(p + Vector2(100, 0), str(e.blocked), UI.TEAL, 46)
			if e.n > 0:
				fx.mark(MARKS.get(c.s.foes[e.eid].id, "slash"), p, -1.0, UI.RED, 170 + mini(e.n, 30) * 5)
				fx.burst(p, UI.RED, 54 + mini(e.n, 30) * 2)
				fx.number(p + Vector2(0, -90), "-%d" % e.n, UI.REDTEXT, 66 + mini(e.n, 24))
				hero.hurt(e.n)
				fx.scraps(p, [UI.RED, UI.BONE, UI.INK], 6 + e.n / 2)
				stage.shake(4 + mini(e.n, 40) * 0.4)
				if e.n >= 12: _punch(p, 0.02)
				Sound.sfx("hurt")
			else:
				hero.act_pose("block", 0.12)
				hero.flash(0.3)
				_catch(e.blocked)
				Sound.sfx("block")
			_refresh_plates()
			await wait(0.24)
		"phase_end": await wait(0.1)
		"turn":
			for f in s.foes:
				if f.hp > 0:
					disp.foes[f.eid].guard = f.guard
					disp.foes[f.eid].power = f.power
			disp.turn = e.n
			disp.guard = 0
			disp.spark = 0
			disp.pending = s.pending
			disp.fed_turn = false
			Sound.sfx("turn")
			_refresh_plates()
			await wait(0.08)
		"begin":
			disp.spark = s.spark
			spark_w.pop = 1.0
			for f in s.foes: _set_tiles(f, true)
			await wait(0.12)
			_see(s.turn)
		"phase":
			var a: Actor = foes[e.eid]
			var id: String = s.foes[e.eid].id
			Sound.sfx("phase")
			Sound.turn_theme()
			stage.shake(12)
			_see(-1)
			end_b.disabled = true
			_set_tiles({"eid": e.eid, "tiles": [], "flag": {}}, false)
			_banner(UI.T("%s changes") % DB.enemies[id].name, 1.1, true)
			create_tween().tween_property(rule_box, "modulate:a", 0.0, App.t(0.12))  # the rule waits outside while the body changes
			a.transform_to("phase2" if a.key("phase2") != a.key("idle") else "idle", CHANGE.get(id, "swell"))
			stage.rage = 1.0
			_change_fx(id, a, e.get("flag", {}))
			await wait(1.5)
			create_tween().tween_property(rule_box, "modulate:a", 1.0, App.t(0.25))
		"warn": _say(e.text)
		"still":
			fx.number(end_b.global_position + Vector2(110, -70), UI.T("if you feed nothing"), UI.TEAL, 28)
			await wait(0.05)
		"still_paid":
			fx.ring(hero.centre(), UI.TEAL, 260, 0.5)
			fx.number_on(hero, Vector2(0, -150), UI.T("nothing fed"), UI.TEAL, 34)
			Sound.sfx("page")
			await wait(0.14)
		"note": fx.number(Vector2(size.x / 2, size.y * 0.6), UI.T(e.text), UI.BONE, 38)
		"next":
			fx.compass(_hero_at() + Vector2(0, -60), UI.TEAL, 80)
			await wait(0.03)
	_refresh()

func _show_feed(e: Dictionary, s: Dictionary) -> void:
	var list: Array = tiles[e.eid]
	var t: IntentTile = list[e.ord] if e.ord < list.size() else null
	var v: CardView = cards.get(e.iid)
	order.erase(e.iid)
	cards.erase(e.iid)
	_fan()
	hero.act_pose("feed", 0.4, Color(UI.SUN, 0.7))
	Sound.sfx("feed")
	var from := v.global_position + CardView.BASE * Vector2(0.5, 0.4) if v != null else Vector2(size.x / 2, size.y - 200)
	if t != null: fx.thread(from, t.global_position + IntentTile.SIZE / 2, UI.SUN, 0.42)
	if e.get("kept", false): _say(UI.T("The card comes back. It is in your discard pile."))
	await wait(0.12)
	if t != null:
		if not App.still(): t.tear_off()
		else:
			t.state = "stolen"  # the same outcome at once, without the tearing
			t.tear = 1.0
		fx.scraps(t.global_position + IntentTile.SIZE / 2, [UI.BONE, UI.suit_col(t.k), UI.INK], 12, 300)
		if App.t(1) > 0 and not App.still():
			var g := IntentTile.new()
			g.k = t.k
			g.n = t.n
			g.position = t.global_position
			g.mouse_filter = Control.MOUSE_FILTER_IGNORE
			g.z_index = 50
			add_child(g)
			var gt := g.create_tween().set_parallel(true)
			gt.tween_property(g, "position", sun.position - IntentTile.SIZE / 2, App.t(0.24)).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
			gt.tween_property(g, "scale", Vector2(0.2, 0.2), App.t(0.24)).set_ease(Tween.EASE_IN)
			gt.tween_property(g, "rotation", 2.0, App.t(0.24))
			gt.chain().tween_callback(g.queue_free)
	if v != null:  # one that clings goes to the discard pile; only the move is eaten
		if e.get("kept", false): _fly(v, pile_w.disc.position + Vector2(45, 60), 0.3)
		else: _fly(v, sun.position + Vector2(0, 40), 0.24, 0.12, 1.6)
	await wait(0.24)
	sun.eat()
	stage.shake(5)
	fx.embers(sun.position, Vector2(80, 60), 22)
	low.ring(sun.position, UI.SUN, 210, 0.4)
	var got: Dictionary = s.pending if s.pending != null else {"k": e.suit, "n": e.n}
	disp.fed_turn = true
	if App.t(1) > 0 and not App.still():
		if c.s.hero == "puller" and Art.prop("sun_tooth") != null:
			# Maren takes something back for every meal
			fx.prop("sun_tooth", 80, Vector2(0.5, 0.5), [[0.0, sun.position + Vector2(-40, 60), 0.0, 0.3, 0.0], [0.15, sun.position + Vector2(-60, 90), -0.4, 1.0, 1.0], [0.85, hero.centre() + Vector2(70, -110), -5.6, 0.9, 1.0], [1.0, hero.centre() + Vector2(50, -60), -6.2, 0.4, 0.0]], App.t(0.6), {"glow": UI.SUN})
		_carry(got, int(e.get("was", e.n)), sun.position + Vector2(0, 30), mem_slot.pocket(), 0.5, 0.85)
		await wait(0.5)
	disp.pending = got
	mem_slot.catch_pending()
	fx.ring(mem_slot.pocket(), UI.suit_col(got.k), 120, 0.4)
	Sound.sfx("tooth", 1.2, -8.0)
	await wait(0.06)

## The stolen move itself, burning at the edges, crossing the screen. If a Memory cannot hold all of it, the number drops on the way.
func _carry(m: Dictionary, was: int, a: Vector2, b: Vector2, sec: float, end: float) -> void:
	var g := IntentTile.new()
	g.k = m.k
	g.n = was
	g.stolen = true
	g.mouse_filter = Control.MOUSE_FILTER_IGNORE
	g.focus_mode = Control.FOCUS_NONE
	g.z_index = 76
	add_child(g)
	var half := IntentTile.SIZE / 2
	var mid := a.lerp(b, 0.45) + Vector2(0, -90)
	var step := func(u: float) -> void:
		var at := a.lerp(mid, u).lerp(mid.lerp(b, u), u)
		g.position = at - half
		g.rotation = sin(u * PI) * -0.35
		g.scale = Vector2.ONE * (lerpf(0.4, 1.7, minf(1.0, u * 2.6)) if u < 0.4 else lerpf(1.7, end, (u - 0.4) / 0.6))
		if u > 0.45 and g.n != int(m.n):
			g.n = int(m.n)
			g.bump = 1.0
			fx.number(at + Vector2(0, 70), (UI.T("small meal: %d") if m.has("small") else UI.T("held at %d")) % m.n, UI.SUN, 34)
		if randf() < 0.7: fx.add({"k": "ember", "p": at + Vector2(randf_range(-30, 30), randf_range(-30, 30)), "v": Vector2(randf_range(-30, 30), randf_range(-60, 30)), "life": 0.6, "s": randf_range(3, 6)})
	step.call(0.0)
	var t := g.create_tween()
	t.tween_method(step, 0.0, 1.0, App.t(sec)).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	t.tween_callback(g.queue_free)

## A stolen move is performed by whoever lost it: their burning likeness, over the hero's shoulder.
func _show_memory(e: Dictionary) -> void:
	var who: String = e.get("from", "")
	Sound.sfx("stolen")
	if who == "" or App.t(1) == 0:
		await wait(maxf(0.12, _pose_for(e.suit, "", e.target)))
		return
	var h: float = {"normal": 370.0, "elite": 430.0}.get(DB.enemies[who].kind, 480.0)
	var g := Actor.make(who, h, 1.0)
	world.add_child(g)
	# on the open floor between the two, never over the hero
	g.position = hero.position + Vector2(minf(hero.bounds.x * 0.42 + g.bounds.x * 0.5, size.x * 0.27), -6)
	g.scale = Vector2(-1, 1)
	g.facing = -1.0
	g.param("spirit", 1.0)
	g.param("spirit_col", UI.suit_col(e.suit))
	g.modulate = Color(1, 1, 1, 0)
	g.create_tween().tween_property(g, "modulate:a", 0.95, App.t(0.12))
	fx.embers(g.position + Vector2(0, -h * 0.45), Vector2(120, h * 0.4), 34)
	fx.ring(g.position + Vector2(0, -h * 0.5), UI.suit_col(e.suit), 240, 0.5)
	hero.act_pose("cast", 0.34, Color(UI.suit_col(e.suit), 0.7))
	stage.darken(0.28, App.t(0.1))
	await wait(0.2)
	if e.suit == "F" and e.target >= 0:
		var to := foes[e.target]
		if THROWS.has(who):
			g.cast()
			await wait(0.17)
			for q in 3: fx.shot(THROWS[who], g.centre() + Vector2(60, -60 + q * 50), _foe_at(e.target) + Vector2(-20, -30 + q * 30), App.t(0.16))
			await wait(0.15)
		else:
			g.attack(g.reach_to(to.position.x, 20.0), true)
			await wait(g.contact(true))
		stage.shake(10)
		fx.burst(_foe_at(e.target), UI.SUN, 170, 15)
	elif e.suit == "S":
		g.swell(Color(UI.TEAL, 1.0), false)
		fx.fan(hero.position + Vector2(40, -hero.bounds.y * 0.5), UI.TEAL, 240, 1.0)
		await wait(0.12)
	else:
		g.swell(Color(UI.SUN, 1.0), true)
		fx.compass(g.position + Vector2(0, -h * 0.6), UI.SUN, 230)
		await wait(0.12)
	stage.darken(0.0, App.t(0.4))
	var out := g.create_tween()
	out.tween_interval(App.t(0.3 if not App.still() else 0.05))
	out.tween_method(func(v: float): g.param("burn", v), 0.0, 1.0, maxf(0.2, App.t(0.55 if not App.still() else 0.25)))
	out.tween_callback(g.queue_free)

## The hero acts a card out. Returns how long until the blow lands. Heavy cards get the hero's signature move.
func _pose_for(suit: String, id: String, target: int = -1) -> float:
	var d: Dictionary = DB.cards.get(id, {})
	var hits := suit == "F"
	if not d.is_empty(): for f in d.fx: if f.op == "deal": hits = true
	if hits:
		# Reach for whoever was picked, or the middle of the group.
		var x := 0.0
		if target >= 0: x = foes[target].position.x
		else:
			var l := foes.filter(func(a): return not a.dead and a.visible)
			for a in l: x += a.position.x / l.size()
			if l.is_empty(): x = size.x * 0.7
		var y: float = foes[target].centre().y if target >= 0 else hero.centre().y - 20
		var big: bool = not d.is_empty() and (int(d.cost[0]) >= 2 or d.get("rarity", "") == "rare")
		if big or c.s.hero == "astronomer":
			var t := _signature(Vector2(x, y), big)
			if t > 0: return t
		hero.attack(hero.reach_to(x), big)
		return hero.contact(big)
	if suit == "S": hero.act_pose("block", 0.32, Color(UI.TEAL, 0.5))
	else:
		hero.act_pose("cast", 0.34, Color(UI.SUN, 0.5))
		fx.compass(hero.top() + Vector2(0, 40), UI.SUN, 70)
		Sound.sfx("star")
	return 0.0

## One move per pilgrim that nobody else has. The tools are separate paintings, so they leave the hand, turn and come back.
func _signature(at: Vector2, big: bool) -> float:
	if App.t(1) == 0 or App.still(): return 0.0
	var h := hero.centre()
	var t := func(x: float) -> float: return App.t(x)
	match c.s.hero:
		"breakwater":
			if Art.prop("harpoon") == null: return 0.0
			hero.cast("throw", 0.34)
			var hand := h + Vector2(120, -40)
			var an := (at - hand).angle()
			fx.prop("harpoon", 330, Vector2(0.9, 0.5), [[0.0, hand + Vector2(120, 0), an, 0.9, 0.0], [0.03, hand + Vector2(140, 0), an, 1.0, 1.0], [0.24, at + Vector2(20, 0), an, 1.0, 1.0], [0.3, at + Vector2(30, 0), an + 0.05, 1.0, 1.0], [0.55, at + Vector2(6, 0), an - 0.03, 1.0, 1.0], [0.95, hand + Vector2(150, 0), an, 0.9, 1.0], [1.0, hand + Vector2(130, 0), an, 0.9, 0.0]], t.call(0.42), {"delay": t.call(0.15), "rope": hand})
			Sound.sfx("throw")
			return 0.25
		"gardener":
			if Art.prop("shear_top") == null: return 0.0
			hero.cast("strike", 0.26)
			var p := at + Vector2(-150, 0)
			for q in [["shear_bottom", 1.0, Vector2(0.4, 0.28)], ["shear_top", -1.0, Vector2(0.395, 0.68)]]:
				var s: float = q[1]
				fx.prop(q[0], 430, q[2], [[0.0, p - Vector2(70, 0), s * 0.05, 0.8, 0.0], [0.24, p - Vector2(30, 0), s * 0.32, 1.0, 1.0], [0.4, p, s * -0.4, 1.06, 1.0], [0.56, p, s * -0.44, 1.0, 1.0], [0.72, p - Vector2(10, 0), s * -0.1, 1.0, 0.9], [1.0, p - Vector2(60, 0), s * 0.1, 0.95, 0.0]], t.call(0.56))
			get_tree().create_timer(t.call(0.24)).timeout.connect(func(): if is_inside_tree(): fx.thorns(at + Vector2(0, 130), 6))
			return 0.23
		"mirror":
			if Art.prop("glass_blade") == null: return 0.0
			hero.cast("strike", 0.3)
			for i in 5:
				var st := h + Vector2(-60 + i * 34, -190 - 46 * sin(PI * i / 4.0))
				var to := at + Vector2(-10 + (i % 2) * 24, -90 + i * 42)
				var an := (to - st).angle()
				fx.prop("glass_blade", 210, Vector2(0.5, 0.5), [[0.0, h + Vector2(0, -90), -PI / 2, 0.3, 0.0], [0.3, st, -PI / 2 + (i - 2) * 0.3, 1.0, 1.0], [0.4, st - Vector2.from_angle(an) * 26, an, 1.0, 1.0], [0.62 + i * 0.03, to, an, 1.0, 1.0], [0.85, to + Vector2.from_angle(an) * 40, an, 0.9, 0.0], [1.0, to, an, 0.5, 0.0]], t.call(0.44))
			return 0.27
		"puller":
			if Art.prop("forceps_top") == null: return 0.0
			hero.cast("strike", 0.34)
			var p := at + Vector2(-255, 0)
			for q in [["forceps_bottom", 1.0, Vector2(0.11, 0.17)], ["forceps_top", -1.0, Vector2(0.11, 0.82)]]:
				var s: float = q[1]
				fx.prop(q[0], 440, q[2], [[0.0, p - Vector2(120, 0), s * 0.0, 0.8, 0.0], [0.26, p - Vector2(20, 0), s * 0.14, 1.0, 1.0], [0.38, p, s * -0.34, 1.05, 1.0], [0.52, p + Vector2(0, 5), s * -0.37, 1.05, 1.0], [0.68, p - Vector2(110, 20), s * -0.37 - 0.12, 1.0, 1.0], [1.0, p - Vector2(170, 30), s * 0.0, 0.9, 0.0]], t.call(0.62))
			fx.prop("sun_tooth", 70, Vector2(0.5, 0.5), [[0.0, at, 0.0, 0.2, 0.0], [0.05, at, 0.0, 0.6, 1.0], [0.6, at + Vector2(-190, -190), -3.0, 1.0, 1.0], [1.0, h + Vector2(20, -60), -7.0, 0.5, 0.0]], t.call(0.5), {"delay": t.call(0.36), "glow": UI.SUN})
			return 0.24
		"astronomer":
			hero.cast("strike", 0.22)
			var from := hero.top() + Vector2(150, 70)
			if big: fx.prop("orrery", 250, Vector2(0.5, 0.5), [[0.0, from, -2.4, 0.3, 0.0], [0.3, from, -0.5, 1.0, 1.0], [0.42, from, 0.0, 1.1, 1.0], [0.75, from, 0.03, 1.0, 1.0], [1.0, from, 0.0, 1.3, 0.0]], t.call(0.6), {"glow": UI.SUN})
			for q in (5 if big else 3):
				var to := at + Vector2(-10, -70 + q * 40)
				if not fx.prop("star_dart", 96, Vector2(0.7, 0.5), [[0.0, from, (to - from).angle(), 0.3, 0.0], [0.15, from, (to - from).angle(), 1.0, 1.0], [0.9, to, (to - from).angle(), 1.1, 1.0], [1.0, to, (to - from).angle(), 1.5, 0.0]], t.call(0.16), {"delay": t.call(0.13) + q * 0.025}): fx.shot("star", from, to, t.call(0.16) + q * 0.03)
			return 0.27
	return 0.0

## What each boss's change does to the room, tied to its rule.
var low: Fx
var low_box: Control
func _change_fx(id: String, a: Actor, flag: Dictionary = {}) -> void:
	if App.t(1) == 0: return
	if App.still():  # the outcome, without the journey
		low.ring(a.centre(), UI.SUN, 420, 0.9)
		return
	var p := a.centre()
	var foot := a.position
	var k := App.t(1.0)
	low.pace = k
	var after := func(sec: float, f: Callable) -> void: get_tree().create_timer(sec * k).timeout.connect(func():
		if not is_inside_tree(): return
		low.pace = k
		f.call()
		low.pace = 1.0)
	match id:
		"the_city_that_swims": # it dives. Its lighthouse sweeps the empty sea once, and goes out
			for i in 4: low.add({"k": "wave", "p": foot + Vector2(-120 + i * 70, 10 - i * 14), "s": 460.0 + i * 60, "life": 0.9, "c": UI.TEAL if i % 2 == 0 else UI.BONE, "delay": 0.35 + i * 0.1})
			low.prop("lighthouse_beam", 1500, Vector2(0.02, 0.5), [[0.0, a.top() + Vector2(0, 90), 2.95, 0.6, 0.0], [0.2, a.top() + Vector2(0, 150), 3.05, 1.0, 0.36], [0.6, foot + Vector2(0, -40), 3.7, 1.0, 0.36], [0.72, foot, 3.8, 1.0, 0.0], [1.0, foot, 3.8, 1.0, 0.0]], 1.1)
			var lit := ["F", "S", "T"].filter(func(q): return flag.has("w" + q))
			for i in lit.size(): low.ring(a.top() + Vector2(-90 + i * 90, 210), UI.suit_col(lit[i]), 130, 0.6)
			after.call(0.75, func(): stage.darken(0.55, 0.05 * k))
			after.call(1.05, func():
				stage.darken(0.0, 0.9 * k)
				low.scraps(foot + Vector2(0, -60), [UI.TEAL, UI.BONE, Color("#0d2e35")], 34, 760))
		"the_dry_fleet": # the hulls lift, shed their masts like spears, and land as one ship
			for i in 7: after.call(0.3 + i * 0.05, func(): low.shot("spear", foot + Vector2(-330 + i * 110, -760), foot + Vector2(-330 + i * 110, -20), 0.26, 1.8))
			after.call(0.82, func():
				stage.shake(20)
				low.mark("quake", foot + Vector2(0, -20), 1.0, UI.SUN, 230)
				low.scraps(foot + Vector2(0, -30), [Color("#8a5a34"), UI.BONE, UI.INK], 44, 820))
		"debt_collector": # everything he is owed comes out at once
			var owed := int(flag.get("coins", 0))
			for i in 3: after.call(i * 0.22, func(): low.coins(p + Vector2(0, -200), 4 + owed * 4))
			after.call(0.5, func():
				stage.shake(14)
				for i in maxi(3, owed): low.shot("coin", p, p + Vector2.from_angle(TAU * i / maxf(3, owed)) * 560, 0.5, 2.0))
		"weather_seller": # she opens the umbrella and all of it falls out
			stage.darken(0.45, 0.2 * k)
			low.rain(size.x, size.y, UI.TEAL, 1.4)
			for t in [0.2, 0.62, 0.86]: after.call(t, func():
				stage.lightning = 1.0
				stage.shake(7))
			after.call(0.86, func(): low.mark("sparks", p, 1.0, UI.SUN, 340))
			after.call(1.2, func(): stage.darken(0.0, 0.7 * k))
		"the_bride_of_thorns": # the thorns close over her. What fruit is left hardens into the veil
			for i in 4: after.call(i * 0.12, func():
				low.thorns(foot + Vector2(-210 + i * 60, 0), 9, 2.2)
				low.thorns(foot + Vector2(210 - i * 60, 0), 9, 2.2))
			var left := int(flag.get("fruit", 0))
			for i in left:
				var at := p + Vector2((i - (left - 1) * 0.5) * 130, -170)
				low.add({"k": "scrap", "pic": "hard_fruit", "s": 96.0, "p": at, "v": Vector2(0, -60), "g": Vector2(0, 640), "w": 1.6, "a": 0.0, "c": UI.SUN, "q": Fx._disc(27), "life": 0.8, "delay": i * 0.16})
				after.call(0.74 + i * 0.16, func():
					low.fan(at + Vector2(0, 190), UI.TEAL, 95, -1.0)
					fx.number(at + Vector2(0, 150), "+4", UI.TEAL, 46))
			after.call(0.74, func():
				low.scraps(p, [Color("#ef7a2d"), UI.RED, UI.BONE], 40, 700))
		"the_glasshouse_wolf": # through the pane, and back out of the one behind you
			for i in 3: low.shards(p + Vector2(randf_range(-80, 80), randf_range(-120, 80)), 18)
			for i in 5: low.prop("glass_pane", 190, Vector2(0.5, 0.5), [[0.0, p + Vector2(-240 + i * 120, 40), 0.0, 0.2, 0.0], [0.2, p + Vector2(-240 + i * 120, 0), 0.05 * (i - 2), 1.0, 0.95], [0.55, p + Vector2(-240 + i * 120, 0), 0.05 * (i - 2), 1.05, 0.95], [1.0, p + Vector2(-420 + i * 210, 320), 1.2 * (i - 2), 0.8, 0.0]], 1.25)
			after.call(0.72, func():
				low.shards(p, 40)
				low.mark("claws", p + Vector2(-60, 0), 1.0, UI.BONE, 380))
		"unsent_letter": # folded, unfolded, and every draft of it in the air
			for i in 14: after.call(0.1 + i * 0.05, func(): low.shot("paper", p, p + Vector2.from_angle(TAU * i / 14.0) * 700, 0.6, 2.2))
			after.call(0.55, func(): low.ring(p, UI.BONE, 420, 0.5))
		"ink_tide": # the lights go under with it
			stage.darken(0.6, 0.45 * k)
			for i in 6: low.add({"k": "wave", "p": foot + Vector2(-260 + i * 90, 16 - i * 10), "s": 620.0, "life": 1.1, "c": UI.INK if i % 2 == 0 else Color("#1f6f78"), "delay": i * 0.09})
			after.call(0.5, func():
				low.mark("splash", foot + Vector2(0, -90), 1.0, Color("#2f8a8e"), 330)
				low.gobs("ink_blob", foot + Vector2(0, -80), 26, 1100, 96)
				low.scraps(foot + Vector2(0, -80), [UI.INK, Color("#1f6f78"), UI.INK], 24, 980))
			after.call(0.7, func(): stage.darken(0.0, 0.6 * k))
		"the_noon_regent": # the crown breaks, and noon with it
			for q in [["crown_half_left", -1.0], ["crown_half_right", 1.0]]:
				var s: float = q[1]
				var top := a.top() + Vector2(s * 55, 10)
				low.prop(q[0], 190, Vector2(0.5, 0.5), [[0.0, top, 0.0, 1.5, 0.0], [0.15, top, 0.0, 1.0, 1.0], [0.35, top + Vector2(s * 8, 0), s * 0.08, 1.0, 1.0], [0.6, top + Vector2(s * 120, -60), s * 1.3, 1.0, 1.0], [0.92, top + Vector2(s * 210, 420), s * 3.4, 1.0, 1.0], [1.0, top + Vector2(s * 215, 420), s * 3.5, 1.0, 0.0]], 1.35)
			after.call(0.45, func():
				stage.lightning = 1.0
				for i in 12: low.shot("light", p, p + Vector2.from_angle(TAU * i / 12.0) * 900, 0.4, 1.6))
		"the_last_shadow": # every light goes out. Something is standing nearer than it was
			stage.darken(0.92, 0.3 * k)
			after.call(0.5, func(): low.ring(sun.position, UI.RED, 240, 0.4))
			after.call(0.95, func():
				for i in 9: low.shot("light", p, p + Vector2.from_angle(PI + 0.35 * (i - 4)) * (420.0 if i % 2 == 0 else 300.0), 0.5, 0.8))
			after.call(1.0, func(): stage.darken(0.0, 0.8 * k))
		"upside_down_king": # he does not turn over. The room does
			pivot_offset = size / 2
			var tw := create_tween()
			tw.set_speed_scale(1.0 / k)
			tw.tween_property(self, "scale:y", 0.86, 0.2).set_ease(Tween.EASE_OUT)
			tw.parallel().tween_property(self, "rotation", 0.05, 0.2)
			tw.tween_property(self, "scale:y", 1.0, 0.5).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
			tw.parallel().tween_property(self, "rotation", 0.0, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			after.call(0.85, func():
				stage.shake(16)
				low.mark("quake", foot + Vector2(0, -10), 1.0, UI.SUN, 220))
		"mother_of_tides": # the moon she was holding up cracks, and she goes to fetch it
			low.moon(a.top() + Vector2(-40, 60), 150, 1.5)
			for i in 5: low.add({"k": "wave", "p": foot + Vector2(-200 + i * 90, 14 - i * 12), "s": 560.0 + i * 40, "life": 1.0, "c": UI.TEAL if i % 2 == 0 else UI.BONE, "delay": 0.75 + i * 0.08})
			after.call(0.62, func():
				stage.shake(18)
				low.scraps(a.top() + Vector2(-40, 60), [UI.BONE, Color("#d9b98a")], 30, 620))
		"the_first_hunger": # it closes its mouth on the whole stage
			low.jaws(size.x, size.y, 1.35)
			after.call(0.5, func():
				stage.shake(26)
				Sound.sfx("bite"))
			after.call(0.7, func(): low.embers(p, Vector2(360, 260), 90))
		_: low.ring(p, UI.RED, 420, 0.7)
	low.pace = 1.0

## Each pilgrim catches a blow their own way.
func _catch(n: int) -> void:
	if App.still() or App.t(1) == 0: return
	var p := hero.centre() + Vector2(110, 0)
	match c.s.hero:
		"mirror": for i in 3: fx.prop("glass_pane", 90, Vector2(0.5, 0.5), [[0.0, p + Vector2(-60, 60), 0.5, 0.4, 0.0], [0.2, p + Vector2(i * 16, -90 + i * 80), 0.1 - i * 0.1, 1.0, 1.0], [0.5, p + Vector2(6 + i * 16, -90 + i * 80), 0.0, 1.05, 1.0], [1.0, p + Vector2(-30, -120 + i * 100), -0.4, 0.9, 0.0]], App.t(0.45))
		"astronomer": fx.prop("orrery", 230, Vector2(0.5, 0.5), [[0.0, p, -1.0, 0.5, 0.0], [0.2, p, -0.2, 1.0, 0.95], [0.55, p, 0.3, 1.05, 0.95], [1.0, p, 1.0, 1.2, 0.0]], App.t(0.5), {"glow": UI.TEAL})
		"breakwater": fx.wave(hero.position + Vector2(90, -40), 220)
		"gardener": fx.thorns(hero.position + Vector2(100, 0), mini(9, 3 + n / 3))
		"puller": fx.scraps(p, [UI.BONE], 6, 300)

## The whole picture leans into a heavy blow for a few frames.
func _punch(at: Vector2, k: float) -> void:
	if App.still() or not App.settings.shake or App.t(1) == 0: return
	pivot_offset = at
	var t := create_tween()
	t.tween_property(self, "scale", Vector2.ONE * (1.0 + k), 0.04).set_ease(Tween.EASE_OUT)
	t.tween_property(self, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

func _leave(iid: String, to: Control) -> void:
	order.erase(iid)
	if not cards.has(iid): return
	var v: CardView = cards[iid]
	cards.erase(iid)
	_fly(v, to.position + Vector2(45, 60), 0.2)
## Rule call-outs share one lane under the sun, so they never cover a move or each other.
func _tag(eid: int, text: String) -> void:
	calls = calls.filter(func(t): return t > Time.get_ticks_msec())
	fx.add({"k": "plate", "p": foes[eid].centre(), "b": foes[eid].centre(), "who": foes[eid], "off": Vector2(0, -26), "stack": 44.0 * (calls.size() % 3), "t": UI.T(text), "life": 1.35})  # rides with the one it is about
	calls.append(Time.get_ticks_msec() + 1250)
	foes[eid].pulse_col = Color(UI.SUN, 0.6)
## `low` puts it where the hand was, so it never crosses the one it is about.
func _banner(text: String, hold_t: float, low: bool = false) -> void:
	if App.t(1) == 0: return
	if banner_t != null: banner_t.kill()
	banner.text = text
	banner.add_theme_font_size_override("font_size", mini(UI.fs(76), int(size.x * 1.5 / maxi(8, text.length()))))
	banner.position.y = size.y - 190 if low else stage.floor_px() - 128
	banner.scale = Vector2(1.12, 1.12)
	banner.pivot_offset = banner.size / 2
	var t := create_tween()
	banner_t = t
	t.tween_property(banner, "modulate:a", 1.0, 0.12)
	t.parallel().tween_property(banner, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_interval(App.t(hold_t))
	t.tween_property(banner, "modulate:a", 0.0, 0.25)
func _refresh_tiles_for(_x: Array) -> void: pass

## Plain sentences for the collapsible log. Built from the same events the show uses.
func _note(e: Dictionary, s: Dictionary) -> void:
	var nm := func(i): return DB.enemies[s.foes[i].id].name
	var t := ""
	match e.k:
		"turn": t = "[b]" + UI.T("Turn %d") % e.n + "[/b]"
		"play": t = UI.T("You play %s for %d Spark.") % [DB.cards[e.id].name, e.cost]
		"memory": t = UI.T("You play the stolen %s.") % DB.SUIT_NAME[e.suit]
		"feed": t = UI.T("You feed a card. %s loses its %s.") % [nm.call(e.eid), DB.SUIT_NAME[e.suit]]
		"dmg": t = UI.T("%s takes %d (%d blocked).") % [nm.call(e.eid), e.n, e.blocked]
		"hurt": t = UI.T("%s hits you for %d (%d blocked).") % [nm.call(e.eid), e.n, e.blocked]
		"guard": t = UI.T("You gain %d Guard.") % e.n
		"fguard": t = UI.T("%s gains %d Guard. %s") % [nm.call(e.eid), e.n, e.get("text", "")]
		"fpower": t = UI.T("%s gains %d Power. %s") % [nm.call(e.eid), e.n, e.get("text", "")]
		"briar": t = UI.T("%s: %+d Briar.") % [nm.call(e.eid), e.n]
		"heal": t = UI.T("You heal %d.") % e.n
		"lose": t = UI.T("You lose %d HP. %s") % [e.n, e.get("why", "")]
		"bite": t = UI.T("The sun bites.")
		"relic": t = UI.T("%s triggers.") % DB.relics[e.id].name
		"rule": t = "%s: %s." % [nm.call(e.eid), e.text]
		"phase": t = UI.T("%s changes form.") % nm.call(e.eid)
		"die": t = UI.T("%s falls.") % nm.call(e.eid)
		"expire": t = UI.T("Your Memory fades unused.")
		"sharpen": t = UI.T("%s sharpens a move: +%d.") % [nm.call(e.eid), e.n]
		"turned": t = UI.T("%s turns its other move about. It is a %s now.") % [nm.call(e.eid), DB.SUIT_NAME[e.suit]]
		"snatch": t = UI.T("%s takes back the Memory you were owed.") % nm.call(e.eid)
		"still_paid": t = UI.T("You fed the sun nothing. What you set aside comes in.")
		"holds": t = UI.T("%s holds on until it has changed.") % nm.call(e.eid)
		"res": t = "%+d %s." % [e.n, e.what.capitalize()]
	if t != "":
		log_lines.append(t)
		if log_lines.size() > 300: log_lines = log_lines.slice(-300)

# ---------------------------------------------------------------- refresh
func _refresh() -> void:
	if hero_plate == null or disp.is_empty(): return
	var live: bool = not playing and c.s.over == ""
	var fc: Dictionary = c.forecast() if live and prop.is_empty() else {"loss": maxi(0, c.s.hp - int(pre.get("left", 0))), "left": int(pre.get("left", 0)), "falls": [], "dies": pre.get("dies", false)} if live else {"loss": 0, "falls": [], "dies": false}
	dies = fc.get("dies", false)
	loss = fc.loss
	gain = maxi(0, int(fc.get("left", 0)) - int(c.s.hp)) if live else 0
	unsure = live and fc.get("open", false)
	falls = fc.falls
	strug_b.visible = live and can_struggle()
	sun.ghost = 1 if not prop.is_empty() and (pre.get("bite", false) or int(pre.get("hunger", 0)) > c.s.hunger) else 0
	sun.lethal = c.s.hunger == 2 and c.bite_cost() >= c.s.hp if prop.is_empty() else pre.get("over", "") == "loss"
	var sel_target: bool = sel != "" and c.def(sel).target == "enemy" and c.play_error(sel, _first_target()) == ""
	for i in cards:
		var v: CardView = cards[i]
		if not c.s.hand.has(i): continue
		var p := c.cost(i)
		var ok: bool = p <= c.s.spark or i == sel and not prop.is_empty()  # feeding is free
		if v.price != p or v.usable != ok or v.lot != (c.s.lot == i):
			v.price = p
			v.usable = ok
			v.lot = c.s.lot == i
			v.queue_redraw()
	for eid in tiles:
		for t in tiles[eid]:
			t.eligible = live and sel != "" and prop.is_empty() and not c.s.fed_turn and c.feed_error(sel, eid, t.ord) == ""
			t.proposed = not prop.is_empty() and prop.eid == eid and prop.ord == t.ord
	# With one enemy left there is no choosing whom to hit, so merely looking at a card shows what it would do.
	var look := ""
	if live and sel == "" and not mem_sel and not strug and prop.is_empty() and c.living().size() == 1:
		for i in cards: if cards[i].hot and c.s.hand.has(i) and c.def(i).target == "enemy" and c.play_error(i, _first_target()) == "": look = i
	for a in foes.size():
		var on: bool = live and c.s.foes[a].hp > 0 and prop.is_empty() and (mem_sel or strug or sel_target)
		foes[a].select(Color(UI.SUN, 0.95 if plates[a].hot or plates[a].has_focus() else 0.4) if on else Color(0, 0, 0, 0))
		plates[a].aim = on
		plates[a].shown = -1
		if on and (plates[a].hot or plates[a].has_focus() or c.living().size() == 1):
			var q := c.preview({"t": "struggle", "target": a} if strug else {"t": "mem", "target": a} if mem_sel else {"t": "play", "iid": sel, "target": a})
			if q.has("foes"): plates[a].shown = q.foes[a].hp
		elif look != "" and c.s.foes[a].hp > 0:
			var q := c.preview({"t": "play", "iid": look, "target": a})
			if q.has("foes"): plates[a].shown = q.foes[a].hp
	if turn_l.text != UI.T("Turn %d") % disp.turn:
		turn_l.text = UI.T("Turn %d") % disp.turn
		var tr: Control = hud.get_meta("tr")
		tr.position = Vector2(size.x - tr.get_combined_minimum_size().x - 28, 20)
	end_b.disabled = _busy() or not _open() or not prop.is_empty()
	if not App.main.modal_open(): end_b.text = UI.T("End turn")
	if not playing: state_box.show_state(_boss_state())
	var owed: Array = c.s.get("still", []) if live else []
	still_l.visible = not owed.is_empty() and prop.is_empty()  # the question says what is given up
	if still_l.visible:
		still_l.get_child(0).text = "[b][color=#65d5cb]%s[/color][/b] %s" % [UI.T("If you feed nothing:"), " ".join(owed.map(func(q): return Describe.effect(q.fx, q.up, {"id": "", "pool": ""}, [q.fx], 0)))]
		layout_still.call_deferred()
	_refresh_plates()
	for k in pile_w: pile_w[k].queue_redraw()
	aim.queue_redraw()
func layout_still() -> void:
	still_l.reset_size()
	still_l.position = Vector2(size.x - still_l.size.x - 14, end_b.position.y + end_b.size.y + 6)
	if still_l.position.y + still_l.size.y > pile_w.disc.position.y + 12: still_l.position = Vector2(30, mem_slot.position.y - 40 - still_l.size.y)  # too tall for the gap over the piles: above the Memory it would replace
## The live half of an elite or boss rule: what is counting, and how far it has got. {text, n, of}
func _boss_state() -> Dictionary:
	if c.s.foes.size() != 1 or c.s.foes[0].hp <= 0: return {}
	var f: Dictionary = c.s.foes[0]
	var turn: int = c.s.turn
	match f.id:
		"weather_seller":
			var sky := [UI.T("Squall"), UI.T("Fog"), UI.T("Calm")]
			return {"text": UI.T("Today %s.  Next %s, then %s.") % [sky[c.s.weather].to_upper(), sky[(c.s.weather + 1) % 3], sky[(c.s.weather + 2) % 3]]}
		"the_noon_regent": return {"text": (UI.T("Taxed: %s, 1 more.  ") % DB.SUIT_NAME[c.s.tax] if c.s.tax != "" and not c.s.tax_used else "") + UI.T("Next turn: %s") % DB.SUIT_NAME[_soon(func(q): return q.s.tax, c.s.tax_next)]}
		"the_first_hunger": 
			if c.s.teeth.is_empty(): return {"text": UI.T("No tooth is engraved")}
			var after_: String = c.s.teeth[((turn + 2 - turn % 2) / 2 - 1) % c.s.teeth.size()]  # a tooth lights on even turns only
			var when_ := (UI.T("Next turn lights: %s") if turn % 2 == 1 else UI.T("In 2 turns: %s")) % DB.cards[after_].name
			return {"text": (UI.T("Lit now: %s.") % DB.cards[c.s.lit].name + "  " if c.s.lit != "" else "") + when_}
		"debt_collector": return {"text": UI.T("He collects %s: %s") % [[UI.T("in 3 turns"), UI.T("in 2 turns"), UI.T("next turn")][turn % 3], UI.T("+%d to a Fang") % (2 * int(f.flag.get("coins", 0)))], "n": int(f.flag.get("coins", 0)), "of": 0}
		"the_bride_of_thorns": return {"text": UI.T("Fruit left: %d Guard when she changes") % (4 * int(f.flag.get("fruit", 0))), "n": int(f.flag.get("fruit", 0)), "of": 3} if f.phase == 0 else {"text": UI.T("The veil is closed. No fruit left")}
		"the_glasshouse_wolf": return {"text": {"F": UI.T("It holds your Fang: it gains 4 Guard"), "S": UI.T("It holds your Shell: 1 Spark next turn"), "T": UI.T("It holds your Star: draw 1 more next turn")}.get(c.s.plays[-1] if c.s.plays.size() > 0 else "", UI.T("Nothing to copy yet this turn"))}
		"the_city_that_swims": return {"text": UI.T("Windows lit") if not f.flag.has("lit") else UI.T("Every window is lit"), "suits": {"F": f.flag.has("wF"), "S": f.flag.has("wS"), "T": f.flag.has("wT")}}
		"unsent_letter": return {"text": UI.T("Folds open") if int(f.flag.get("folds", 0)) < 2 else UI.T("One more Star: no Guard, and 10 to it"), "n": int(f.flag.get("folds", 0)), "of": 3}
		"the_dry_fleet": return {"text": (UI.T("Broadside this turn: hold 8 Guard") if f.tiles.size() > int(f.flag.get("broad", 99)) and f.tiles[int(f.flag.broad)].get("x", "") == "" else UI.T("No Broadside this turn")) if turn % 3 == 0 else (UI.T("Broadside next turn") if turn % 3 == 2 else UI.T("Broadside in 2 turns"))}
		"the_last_shadow": return {"text": (UI.T("The pact: play no Memory, gain 6 Guard") if c.s.mem_turn == 0 else UI.T("A Memory was played. The pact is off")) if turn % 2 == 0 else UI.T("No pact this turn")}
		"upside_down_king": return {"text": UI.T("Inverted now: Fang steals Shell, Shell steals Fang") if turn % 2 == 0 else UI.T("The right way up. Inverted next turn")}
		"mother_of_tides": return {"text": UI.T("First Shell: +3 Guard") if turn % 2 == 1 else UI.T("First Fang: +3 damage")}
		"ink_tide": return {"text": UI.T("Ink rises next turn") if turn % 2 == 1 else UI.T("The ink is up")}
		"glassblower": return {"text": UI.T("Casing whole") if not f.flag.has("broken") else UI.T("Casing broken")}
		"granny_graft": return {"text": UI.T("Heals left"), "n": 3 - int(f.flag.get("heals", 0)), "of": 3}
		"longshore_judge", "postmistress": return {"text": UI.T("Memories played this turn: %d") % int(c.s.mem_turn)}
		"grandfather_winch": return {"text": UI.T("Cards this turn"), "n": mini(4, c.s.plays.size()), "of": 4}
		"drowned_librarian": return {"text": UI.T("Already hushed this turn") if c.s.limt.has("hush") else (UI.T("Not another %s next") % DB.SUIT_NAME[c.s.plays[-1]] if c.s.plays.size() > 0 else UI.T("Any suit first"))}
		"blind_cartographer": return {"text": UI.T("%d played: even, 6 less") % c.s.plays.size() if c.s.plays.size() % 2 == 0 else UI.T("%d played: odd") % c.s.plays.size()}
		"crane_knight": return {"text": UI.T("Fang cards landed: %d. He wants one") % int(c.s.limt.get("duel0", 0))}
		"matchbox_king": return {"text": UI.T("Turns until he goes up: %d") % (5 - turn) if turn < 5 else UI.T("This is the one")}
		"grave_hen": return {"text": UI.T("The egg is whole") if not f.flag.has("egg") else UI.T("The egg has hatched")}
		"moon_calf": return {"text": UI.T("Full tonight. Next turn it wanes") if turn % 2 == 0 else UI.T("Waning. Next turn it is full")}
		"auctioneer": return {"text": UI.T("On the block: %s") % c.def(c.s.lot).name if c.s.lot != "" and c.s.cards.has(c.s.lot) else UI.T("Nothing on the block")}
		"sleepless": return {"text": UI.T("Unspent Spark"), "n": mini(3, c.s.spark), "of": 3}
		"lens_bearer": return {"text": UI.T("Left alone: Fangs +%d") % (2 * int(f.flag.get("ripe", 0)))}
		"coal_angel": return {"text": UI.T("Will not take %s") % DB.SUIT_NAME[f.flag.wary] if f.flag.get("wary", "") != "" else UI.T("Any suit will do")}
		"wet_accountant": return {"text": UI.T("On the bill: %d more next turn") % int(f.flag.get("bill", 0))}
		"lidless": return {"text": UI.T("It sees %d cards: +%d") % [c.s.hand.size(), 2 * c.s.hand.size()]}
		"pocket_choir": return {"text": UI.T("Suits played"), "n": int(c.s.plays.has("F")) + int(c.s.plays.has("S")) + int(c.s.plays.has("T")), "of": 3}
		"gold_usher": return {"text": UI.T("Cards played"), "n": mini(2, c.s.plays.size()), "of": 2}
		"pruner": return {"text": UI.T("Cards this turn"), "n": mini(3, int(c.s.limt.get("cards", 0))), "of": 3}
		"reed_ferryman": return {"text": UI.T("Fare ready: %d Spark") % c.s.spark if c.s.spark > 0 else UI.T("No Spark for the fare")}
		"keel_eater": return {"text": UI.T("It would swallow %d Guard for %d Power") % [f.guard, mini(3, int(f.guard) / 3)]}
	return {}
## Something about next turn, read from the turn itself being played out.
func _soon(f: Callable, other: Variant) -> Variant:
	if c.s.over != "" or c.s.pick != null: return other
	var q := c.after()
	return f.call(q) if q.s.over == "" else other
func _refresh_plates() -> void:
	hero_plate.queue_redraw()
	for p in plates: p.queue_redraw()
	spark_w.queue_redraw()

# ---------------------------------------------------------------- choices mid-card
func _open_pick() -> void:
	var p: Dictionary = c.s.pick
	var verb: String = {"discard": UI.T("Discard %d"), "burnhand": UI.T("Burn %d"), "recover": UI.T("Take back %d")}[p.kind] % p.n
	var list := []
	for i in p.from: list.append({"key": i, "id": c.s.cards[i].id, "up": c.s.cards[i].up})
	Piles.choose(verb, list, p.n, func(keys): submit({"t": "pick", "ids": keys}), false)

# ---------------------------------------------------------------- finish
## Last turn number allowed by the contract on the table.
func _limit() -> int:
	var p: Dictionary = Contracts.all()[App.trial]
	return int(p.first) + int(p.turns) - 1
func _trial_strip() -> void:
	var p: Dictionary = Contracts.all()[App.trial]
	var b := UI.panel({"pad": [20, 10], "edge": UI.SUN})
	b.name = "Trial"
	var tl := UI.label("", 25, UI.BONE, UI.bold)
	tl.name = "Goal"
	b.add_child(UI.hbox(12, [UI.label(p.name, 27, UI.SUN, UI.heavy), tl, UI.button(UI.T("Hint"), _trial_hint, {"size": 23}), UI.button(UI.T("Start over"), _trial_again, {"size": 23}), UI.button(UI.T("Leave"), _trial_leave, {"size": 23})]))
	hud.add_child(b)
	b.position = Vector2(28, 222)
	_trial_goal()
func _trial_goal() -> void:
	var n := _limit() - int(c.s.turn)
	var l = hud.find_child("Goal", true, false)
	if l is Label: l.text = UI.T("Win this turn") if n <= 0 else (UI.T("Win this turn or next") if n == 1 else UI.T("Win within %d turns") % (n + 1))
func _trial_hint() -> void:
	var p: Dictionary = Contracts.all()[App.trial]
	var k: String = "hint_" + p.id
	var i := mini(int(App.profile.get(k, 0)), p.hints.size() - 1)
	App.profile[k] = mini(i + 1, p.hints.size() - 1)
	App.main.ask(UI.T("Hint %d of %d") % [i + 1, p.hints.size()], UI.T(p.hints[i]), UI.T("Back to it"), func(): pass, UI.T("Close"))
func _trial_again() -> void: load("res://game/ui/screens/contracts.gd").begin(App.trial)
func _trial_leave() -> void:
	var i := App.trial
	App.end_trial()
	App.main.go("contracts", {"i": i})
func _trial_over(won: bool) -> void:
	if won: App.solved(App.trial)
	var i := App.trial
	var seat := Contracts.order()
	var at := seat.find(i)
	var last: bool = at >= seat.size() - 1
	var p := UI.panel({"edge": UI.SUN})
	var v := UI.vbox(16, [UI.title(UI.T("Contract paid") if won else UI.T("Not this time"), 56, UI.SUN if won else UI.REDTEXT, {"center": true})])
	v.add_child(UI.label(UI.T("That is the line.") if won else (UI.T("You fell first.") if c.s.over == "loss" else UI.T("The turn limit passed with %d HP left on it.") % c.living().reduce(func(a, f): return a + f.hp, 0)), 28, UI.BONE, null, {"center": true}))
	var row := UI.hbox(14)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_child(UI.button(UI.T("Contracts"), _trial_leave))
	if not won: row.add_child(UI.button(UI.T("Hint"), _trial_hint))
	row.add_child(UI.button(UI.T("Try again"), _trial_again, {"hot": not won}))
	if won and not last: row.add_child(UI.button(UI.T("Next contract"), func(): load("res://game/ui/screens/contracts.gd").begin(seat[at + 1]), {"hot": true}))
	v.add_child(row)
	p.add_child(v)
	p.set_meta("locked", true)
	App.main.open_modal(p)
	row.get_child(-1).grab_focus.call_deferred()

func _finish() -> void:
	over = true
	App.main.flush_toasts.call_deferred()
	act_bar.visible = false
	hint_box.visible = false
	var won: bool = c.s.over == "win"
	if won:
		hero.act_pose("win", 3.0, Color(UI.SUN, 0.6))
		Sound.sfx("win_boss" if c.s.kind in ["boss", "final"] else "win")
		Sound.music(App.run.region() if App.run != null else "", "calm")
		fx.embers(Vector2(size.x / 2, size.y * 0.5), Vector2(size.x * 0.4, 200), 50)
		_banner(UI.T("Still standing") if c.s.kind == "normal" else DB.enemies[c.s.foes[0].id].name + UI.T(" is beaten"), 0.7)
	else:
		if c.s.over != "": hero.fall()
		Sound.sfx("lose")
		Sound.music("", "hush")
		stage.darken(0.6, 1.0)
		_banner(UI.T("Out of time") if c.s.over == "" else UI.T("The sun keeps you"), 1.0)
	skip = false
	var left := maxf(0.3, App.t((0.65 if c.s.kind == "normal" else 1.5) if won else 1.9))
	while left > 0 and not skip and is_inside_tree():
		await get_tree().process_frame
		left -= get_process_delta_time()
	if is_inside_tree() and App.trial >= 0:
		_trial_over(won)
		return
	if is_inside_tree(): App.main.resume({"from_fight": true, "bg": App.run.s.get("fight_info", {}).get("stage", "")})

func pause() -> void:
	if not over: Pause.open()

# ---------------------------------------------------------------- guidance
## Contextual coaching in the first voyage. It reacts to what the player does and never forces a line.
func _hint() -> void:
	hint_box.visible = false
	if not App.settings.hints or over: return
	var first: bool = App.run.s.tutorial and App.run.s.stats.fights <= 1
	var h := {}
	var s: Dictionary = c.s
	if first:
		var crab: Control = tiles[0][0] if not tiles[0].is_empty() else null
		if s.turn == 1:
			if not s.fed_turn and s.plays.is_empty(): h = {"id": "a", "t": UI.T("The crab has shown its next two moves: hit for 8, then guard. Your Sounding is a Fang card, so it can cancel that Fang. Select Sounding, then choose Feed."), "at": crab}
			elif s.fed_turn and (s.plays.is_empty() or not hint_seen.has("b")): h = {"id": "b", "t": _after_steal(), "at": spark_w}
			elif not s.fed_turn and s.guard > 0: h = {"id": "c", "t": UI.T("Guard blocks damage this turn, which works too. You can still Feed one card if a move is worth more to you than the card."), "at": crab}
			elif not s.fed_turn and tiles[0].any(func(t): return s.hand.any(func(i): return c.feed_error(i, 0, t.ord) == "")): h = {"id": "a2", "t": UI.T("Good. But the crab still has its turn: hit for 8, then guard. Before you end yours, you can Feed one card of a matching suit and keep that move for yourself. Point at its moves to see which.") if loss > 0 else UI.T("Before you end your turn, you can still Feed one card to steal a move of the same suit."), "at": crab}
			elif not s.hand.any(func(i): return c.play_error(i, 0) == ""): h = {"id": "d", "t": UI.T("Nothing left to play. End the turn, and the crab does whatever you did not steal.") + " " + (UI.T("It will cost you %d HP.") % loss if loss > 0 else UI.T("You will not lose any HP.")), "at": end_b}
		elif s.ready != null: h = {"id": "e", "t": {"F": UI.T("There it is: the crab's own hit for %d. It is free, once, this turn only. Use it."), "S": UI.T("There it is: the crab's own %d Guard. It is free, once, this turn only. Play it before you end the turn."), "T": UI.T("There it is: the Star you stole. Draw %d and gain a Spark, free, this turn only.")}[s.ready.k] % s.ready.n, "at": mem_slot}
		elif s.mem_turn > 0 and s.hunger > 0: h = {"id": "f", "t": UI.T("That is the whole trick. %d of 3 teeth lit. The third one bites for %d HP, so steal the moves that matter.") % [s.hunger, c.bite_cost()], "at": sockets}
	if h.is_empty() and s.hunger == 2 and not s.fed_turn and App.profile.get("tutorial", 0) < 3:
		h = {"id": "g", "t": UI.T("Two teeth are lit. The next Feed costs %d HP, straight through Guard.") % c.bite_cost(), "at": sockets}
	if h.is_empty() or hint_seen.has(h.id) and h.id in ["c", "f", "g"]: return
	hint_seen[h.id] = 1
	if h.id == "g": App.profile.tutorial = int(App.profile.tutorial) + 1
	hint_text.text = h.t
	hint_box.visible = true
	hint_box.reset_size()
	var m := hint_box.get_combined_minimum_size()
	hint_box.position = Vector2(_clear_x(m.x), 334)
	if h.at != null:
		var r: Rect2 = h.at.get_global_rect()
		fx.ring(r.get_center(), UI.TEAL, maxf(r.size.x, r.size.y) * 0.8, 0.8)
		h.at.set("bump", 1.0)
	if not App.still():
		hint_box.modulate.a = 0
		create_tween().tween_property(hint_box, "modulate:a", 1.0, 0.2)

## What the first theft did, and the best use of what is left in hand, worked out from the hand itself.
func _after_steal() -> String:
	var s: Dictionary = c.s
	var t := {"F": UI.T("The hit is gone, and next turn it is yours."), "S": UI.T("The crab will not get its Guard. Next turn that Guard is yours. Its hit is still coming."), "T": UI.T("The Star is gone, and next turn it is yours.")}[s.pending.k] as String
	var best := _best_line(c, [])
	if best.names.is_empty():
		var can: Array = s.hand.filter(func(i): return c.play_error(i, 0) == "")
		if can.is_empty(): t += "\n" + UI.T("You have nothing left to play. End the turn.")
		elif s.spark == 0: t += "\n" + UI.T("Your Spark is spent, but %s costs nothing. Play it, or end the turn.") % UI.T(c.def(can[0]).name)
		else: return t + "\n" + UI.T("Now spend your Spark on the cards you kept.")
		return t + "\n" + (UI.T("You would still lose %d HP this turn.") % best.loss if best.loss > 0 else UI.T("Nothing gets through."))
	t += "\n" + UI.T("Now spend your Spark:")
	var at := c.fork()
	for x in best.names:
		for i in at.s.hand:
			if at.def(i).name != x: continue
			var was := [at.s.guard, at.s.surge, at.foe(0).hp, at.foe(0).guard]
			at.do({"t": "play", "iid": i, "target": 0})
			var got := []
			if at.s.guard > was[0]: got.append(UI.T("%d Guard") % (at.s.guard - was[0]))
			if at.s.surge > was[1]: got.append(UI.T("%d Surge") % (at.s.surge - was[1]))
			var hit: int = was[2] + was[3] - at.foe(0).hp - at.foe(0).guard
			if hit > 0: got.append((UI.T("%d damage, spending %d Surge") % [hit, was[1] - at.s.surge]) if was[1] > at.s.surge else UI.T("%d damage") % hit)
			t += "\n%s:  %s" % [UI.T(x), ", ".join(got)]
			var own := 0
			for q in at.def(i).fx: if q.op == "surge": own += int(q.n[0])
			if at.s.hero == "breakwater" and at.s.surge - was[1] > own: t += "  " + UI.T("(1 Surge is Orrin's own, for reaching 5 Guard)")
			break
	return t + "\n" + (UI.T("You would still lose %d HP this turn.") % best.loss if best.loss > 0 else UI.T("Nothing gets through."))
func _best_line(at: Combat, names: Array) -> Dictionary:
	var f := at.foe(0)
	var here := {"names": names, "loss": at.forecast_loss() if at.s.over == "" else 0, "hp": f.hp}
	if at.s.over != "" or names.size() >= 4 or at.s.pick != null: return here
	var best := here
	for i in c.s.hand:
		if not at.s.hand.has(i) or at.play_error(i, 0) != "" or at.def(i).fx.any(func(e): return e.op == "draw"): continue  # never tell what a draw would bring
		var n := at.fork()
		if n.do({"t": "play", "iid": i, "target": 0}) != "": continue
		var got := _best_line(n, names + [at.def(i).name])
		if got.loss * 2 + got.hp < best.loss * 2 + best.hp: best = got
	return best

# ---------------------------------------------------------------- input
func _input(e: InputEvent) -> void:
	if over and ((e is InputEventMouseButton and e.pressed) or e.is_action_pressed("ui_accept")): skip = true
	if App.main.modal_open() or _busy(): return
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT and not e.pressed and pressed_card != null:
		var v := pressed_card
		pressed_card = null
		if dragging:
			dragging = false
			aiming = false
			_drop_at(get_global_mouse_position())
			get_viewport().set_input_as_handled()
		elif v.has_meta("again"):
			v.remove_meta("again")
			if is_instance_valid(v) and sel == v.iid and prop.is_empty(): try_play()
	elif e is InputEventMouseMotion and (aiming or dragging or sel != "" or mem_sel):
		aim.queue_redraw()

func _drop_at(p: Vector2) -> void:
	for eid in tiles:
		for t in tiles[eid]:
			if t.get_global_rect().grow(14).has_point(p):
				_tile_clicked(t)
				if prop.is_empty():
					_bar()
					_refresh()
					_fan()
				return
	for f in c.living():
		if foes[f.eid].hit_rect().grow(20).has_point(p):
			play_on(f.eid)
			_fan()
			return
	if p.y < size.y - 330 and sel != "":
		if c.def(sel).target != "enemy" or c.living().size() == 1: play_on(_first_target())
		else: _say(UI.T("Drop it on an enemy."))
	_bar()
	_refresh()
	_fan()

func _unhandled_input(e: InputEvent) -> void:
	if App.main.modal_open() or c == null: return
	var used := true
	if e.is_action_pressed("menu") or e.is_action_pressed("ui_cancel"):
		if sel != "" or mem_sel: cancel()
		else: pause()
	elif _busy(): used = false
	elif e.is_action_pressed("end_turn"): end_turn()
	elif e.is_action_pressed("feed"): propose_first() if sel != "" else _feed_focused()
	elif e.is_action_pressed("memory"): memory_pressed()
	elif e.is_action_pressed("ui_accept") and not prop.is_empty(): commit_feed()
	elif e.is_action_pressed("ui_accept") and sel != "": try_play()
	elif e.is_action_pressed("zone_next"): _zone(1)
	elif e.is_action_pressed("zone_prev"): _zone(-1)
	elif e.is_action_pressed("piles"): Piles.deck(App.run)
	elif e.is_action_pressed("log"): Piles.log(log_lines)
	elif e.is_action_pressed("fast"):
		App.set_opt("speed", (int(App.settings.speed) + 1) % 3)
		_say(UI.T("Speed: %s") % UI.T(App.SPEEDS[App.settings.speed]))
	elif e.is_action_pressed("pin"): App.main.toggle_pin()
	elif e.is_action_pressed("inspect"):
		var f := get_viewport().gui_get_focus_owner()
		if f is FoePlate: Piles.enemy(c, f.eid)
		elif sel != "": Piles.inspect(c.s.cards[sel].id, c.s.cards[sel].up, c)
		elif f != null and f.has_meta("tip") and f is not CardView: App.main.toggle_pin(f)
		else: used = false
	elif e is InputEventKey and e.pressed and not e.echo and e.keycode >= KEY_1 and e.keycode <= KEY_8:
		var i: int = e.keycode - KEY_1
		if i < order.size() and cards.has(order[i]):
			if sel == order[i]: try_play()
			else: select(order[i])
	elif e is InputEventMouseButton and e.pressed:
		if playing: rush = true
		if e.button_index == MOUSE_BUTTON_RIGHT: cancel()
		else:
			var hit := false
			for f in c.living():
				if foes[f.eid].hit_rect().has_point(e.position):
					foe_clicked(f.eid)
					hit = true
					break
			if not hit and sel != "" and not aiming and prop.is_empty(): cancel()
	else: used = false
	if used: get_viewport().set_input_as_handled()

func _feed_focused() -> void:
	var f := get_viewport().gui_get_focus_owner()
	if f is CardView and order.has(f.iid):
		select(f.iid)
		propose_first()

func _zone(d: int) -> void:
	var zones := [[], [], [mem_slot], plates.filter(func(p): return c.s.foes[p.eid].hp > 0), [end_b, strug_b].filter(func(b): return b.visible), [hero_plate, sockets, spark_w] + relic_row.get_children(), [pile_w.draw, pile_w.fed, pile_w.spent, pile_w.disc]]
	for i in order: if cards.has(i): zones[0].append(cards[i])
	for eid in tiles: zones[1].append_array(tiles[eid])
	var f := get_viewport().gui_get_focus_owner()
	var at := 0
	if f != null: for i in zones.size(): for x in zones[i]: if is_same(x, f): at = i
	for k in zones.size():
		at = posmod(at + d, zones.size())
		for x in zones[at]:
			if x.focus_mode == Control.FOCUS_NONE or not x.is_visible_in_tree(): continue
			x.grab_focus()
			return

func prompts() -> void:
	_bar()

# ================================================================ HUD pieces
class HeroPlate extends Control:
	var host
	var pop := 0.0
	var clock := 0.0
	var ghost := -1.0
	func _ready() -> void: App.tip(self, func():
		var h: Dictionary = DB.HEROES[host.c.s.hero]
		return "[b][color=#f7ac39]%s[/color][/b]\n%s" % [h.name, UI.mark(UI.T(h.passive))])
	func _process(dt: float) -> void:
		clock += dt
		pop = maxf(0, pop - dt * 3)
		if host.disp.is_empty(): return
		if ghost < 0: ghost = host.disp.hp
		ghost = move_toward(ghost, host.disp.hp, dt * (8 + absf(ghost - host.disp.hp) * 3)) if ghost > host.disp.hp else float(host.disp.hp)
		queue_redraw()
	func _draw() -> void:
		var s: Dictionary = host.disp
		if s.is_empty(): return
		draw_style_box(CutBox.make(Color(0.02, 0.085, 0.1, 0.9), Color("#a8622a"), {"width": 3.0, "notch": 18.0, "rough": 5.0}), Rect2(Vector2.ZERO, Vector2(size.x, 178)))
		var h: Dictionary = DB.HEROES[s.hero]
		draw_string(UI.head, Vector2(24, 45), h.name, HORIZONTAL_ALIGNMENT_LEFT, -1, 38, UI.BONE)
		var loss: int = host.loss
		HpBar.draw(self, Rect2(26, 60, 320, 32), s.hp, s.max_hp, mini(loss, s.hp), 0, true, ghost)
		if loss > 0:
			var dead: bool = host.dies
			var asked: bool = not host.prop.is_empty()  # while a Feed is being offered, this is the turn with it
			var t := (UI.T("If you feed: -%d HP") if asked else UI.T("End turn: -%d HP")) % loss if not dead else (UI.T("If you feed: you die") if asked else UI.T("End turn: you die"))
			draw_string_outline(UI.heavy, Vector2(150, 42), t, HORIZONTAL_ALIGNMENT_LEFT, -1, UI.dz(25), 6, UI.INK)
			draw_string(UI.heavy, Vector2(150, 42), t, HORIZONTAL_ALIGNMENT_LEFT, -1, UI.dz(25), UI.REDTEXT if not dead or fmod(clock, 0.8) < 0.5 else UI.BONE)
		elif host.c.s.over == "" and not host.playing:
			var calm: String = UI.T("Choose a card first") if host.unsure else (UI.T("If you feed: +%d HP") if not host.prop.is_empty() else UI.T("End turn: +%d HP")) % host.gain if host.gain > 0 else UI.T("If you feed: safe") if not host.prop.is_empty() else UI.T("Safe this turn")
			draw_string(UI.bold, Vector2(150, 42), calm, HORIZONTAL_ALIGNMENT_LEFT, -1, UI.dz(23), UI.TEAL)
		var g := Vector2(402, 78)
		Glyph.shield(self, g, 34, UI.TEAL if s.guard > 0 else Color("#1c4248"))
		_num(g + Vector2(0, 2), str(s.guard), 34, UI.INK if s.guard > 0 else Color("#6d8b88"))
		_resource(s, Rect2(26, 108, size.x - 52, 58))
	func _num(p: Vector2, t: String, fs: int, col: Color) -> void:
		var w := UI.head.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		draw_string(UI.head, p + Vector2(-w / 2, fs * 0.32), t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)
	func _resource(s: Dictionary, r: Rect2) -> void:
		var z := 1.0 + pop * 0.18
		match s.hero:
			"breakwater":
				# a rising wave
				var cap: int = s.surge_cap
				draw_rect(r, Color("#0a2329"))
				var lv: float = r.size.y * (0.12 + 0.8 * s.surge / float(cap))
				var q := PackedVector2Array([Vector2(r.end.x, r.end.y), Vector2(r.position.x, r.end.y)])
				for i in 33:
					var u := i / 32.0
					var crest := absf(sin(u * 11.0 + (0.0 if App.still() else clock * 1.6)))
					q.append(Vector2(r.position.x + u * r.size.x, maxf(r.position.y, r.end.y - lv - crest * (3 + s.surge * 2.2) * z)))
				draw_colored_polygon(q, Color("#1f7f86"))
				q.remove_at(0)
				q.remove_at(0)
				draw_polyline(q, UI.BONE, 3, true)
				draw_rect(r, Color("#3c7278"), false, 2)
				for i in cap: draw_line(Vector2(r.position.x, r.end.y - r.size.y * (0.12 + 0.8 * (i + 1) / cap)), Vector2(r.position.x + 9, r.end.y - r.size.y * (0.12 + 0.8 * (i + 1) / cap)), UI.BONE, 2)
				_word(r, UI.T("Surge"), "%d / %d" % [s.surge, cap])
			"mirror":
				for i in 6:
					var p := r.position + Vector2(118 + i * 42, r.size.y / 2)
					var on: bool = i < s.facet
					var a := 0.15 if i % 2 == 0 else -0.2
					if on and i < 2 and not App.still(): a += sin(clock * 2.2 + i) * 0.16
					draw_set_transform(p, a, Vector2.ONE * (z if on else 0.92))
					var q := PackedVector2Array([Vector2(-11, 22), Vector2(10, 17), Vector2(14, -10), Vector2(-3, -26), Vector2(-14, -6)])
					draw_colored_polygon(q, Color("#c9fff4") if on else Color("#12343a"))
					if on: draw_colored_polygon(PackedVector2Array([Vector2(-11, 22), Vector2(-3, -26), Vector2(-14, -6)]), UI.TEAL)
					q.append(q[0])
					draw_polyline(q, UI.INK if on else Color("#2f5d63"), 2.5, true)
					draw_set_transform(Vector2.ZERO)
				draw_string(UI.heavy, r.position + Vector2(0, 26), UI.T("Facets"), HORIZONTAL_ALIGNMENT_LEFT, -1, UI.dz(24), UI.BONE)
				var bank: bool = s.bank or host.c.stat("facet_bank") > 0
				draw_string(UI.bold, r.position + Vector2(0, 50), UI.T("kept") if bank else UI.T("+%d Guard") % (mini(2, s.facet) * (3 + host.c.stat("facet_guard"))), HORIZONTAL_ALIGNMENT_LEFT, -1, UI.dz(21), UI.TEAL)
			"gardener":
				var n := 0
				for f in s.foes: if f.hp > 0: n += f.briar
				draw_rect(r, Color("#0a2329"))
				for i in 14:
					var x := r.position.x + 132 + i * 19
					var on := i < n
					var sw := 0.0 if App.still() else sin(clock * 1.7 + i) * 3
					draw_line(Vector2(x, r.end.y - 2), Vector2(x + sw, r.end.y - (36 if on else 12)), Color("#7fae5a") if on else Color("#254b41"), 3, true)
					if on: for k in 5: draw_circle(Vector2(x + sw, r.end.y - 38) + Vector2.from_angle(TAU * k / 5 + i) * 5, 4.5, Color("#ef7a2d"))
				draw_rect(r, Color("#3c7278"), false, 2)
				_word(r, UI.T("Briar"), UI.T("%d in the field") % n if n < 100 else str(n))
			"astronomer":
				# Three fixed stops. The lit one is where the next card is played.
				var o: int = s.orbit
				var names := ["Dawn", "Noon", "Dark"]
				var gives := ["2 Guard", "+2 hit", "%d of 3" % (int(s.darks) % 3)]
				var cols := [UI.TEAL, UI.SUN, Color("#a58be0")]
				for i in 3:
					var b := Rect2(r.position.x + i * 136, r.position.y - 2, 130, r.size.y + 6)
					var on := i == o
					draw_style_box(CutBox.make(Color("#123842") if on else Color("#0a2329"), cols[i] if on else Color("#24474c"), {"width": 3.5 if on else 1.5, "notch": 8.0, "rough": 1.5, "shadow": Vector2.ZERO}), b)
					var p := b.position + Vector2(26, b.size.y / 2)
					var rad := (15.0 * z) if on else 12.0
					var col: Color = cols[i] if on else Color(cols[i], 0.45)
					draw_circle(p, rad, col)
					if i == 0: draw_rect(Rect2(p.x - rad, p.y + 1, rad * 2, rad), Color("#123842") if on else Color("#0a2329"))
					elif i == 2: draw_circle(p + Vector2(rad * 0.45, -rad * 0.2), rad * 0.85, Color("#123842") if on else Color("#0a2329"))
					else: for k in 8: draw_line(p + Vector2.from_angle(TAU * k / 8 + (0.0 if App.still() else clock * 0.4)) * (rad + 1), p + Vector2.from_angle(TAU * k / 8 + (0.0 if App.still() else clock * 0.4)) * (rad + 6), col, 2.5, true)
					draw_string(UI.heavy, b.position + Vector2(48, 28), UI.T(names[i]), HORIZONTAL_ALIGNMENT_LEFT, -1, UI.dz(24), UI.BONE if on else UI.DIM)
					draw_string(UI.bold, b.position + Vector2(48, 51), UI.T(gives[i]), HORIZONTAL_ALIGNMENT_LEFT, -1, UI.dz(19), cols[i] if on else Color(UI.DIM, 0.8))
			"puller":
				var tx := Art.ui("tooth")
				for i in 8:
					var p := r.position + Vector2(104 + i * 38, r.size.y / 2)
					var on: bool = i < s.ivory
					draw_circle(p, 17, Color("#12343a"))
					if on and tx != null: draw_texture_rect(tx, Rect2(p - Vector2(14, 19) * z, Vector2(28, 38) * z), false)
				draw_string(UI.heavy, r.position + Vector2(0, 38), UI.T("Ivory"), HORIZONTAL_ALIGNMENT_LEFT, -1, UI.dz(26), UI.BONE)
	func _word(r: Rect2, a: String, b: String) -> void:
		var x := 26.0 + UI.heavy.get_string_size(a, HORIZONTAL_ALIGNMENT_LEFT, -1, UI.dz(24)).x
		draw_rect(Rect2(r.position + Vector2(12, 4), Vector2(x + UI.heavy.get_string_size(b, HORIZONTAL_ALIGNMENT_LEFT, -1, UI.dz(26)).x, 32)), Color("#061417", 0.86))
		draw_string(UI.heavy, r.position + Vector2(18, 28), a, HORIZONTAL_ALIGNMENT_LEFT, -1, UI.dz(24), UI.BONE)
		draw_string(UI.heavy, r.position + Vector2(x, 28), b, HORIZONTAL_ALIGNMENT_LEFT, -1, UI.dz(26), UI.SUN)

class FoePlate extends Control:
	var host
	var eid := 0
	var hot := false
	var aim := false
	var shown := -1   ## previewed HP
	var ghost := -1.0
	var over := false  ## standing in front of a raised card
	var home := Vector2.ZERO  ## where it stands, and how large, with no card in front
	var full := 1.0
	func _ready() -> void:
		focus_mode = Control.FOCUS_ALL
		mouse_entered.connect(func(): _h(true))
		mouse_exited.connect(func(): _h(false))
		focus_entered.connect(func(): host._refresh())
		focus_exited.connect(func(): host._refresh())
		App.tip(self, func(): return Piles.enemy_text(host.c, eid))
	func _h(v: bool) -> void:
		hot = v
		host._refresh()
	func _process(dt: float) -> void:
		if host.disp.is_empty(): return
		var f: Dictionary = host.disp.foes[eid]
		visible = f.hp > 0 or ghost > 0.5
		if ghost < 0: ghost = f.hp
		if ghost > f.hp: ghost = move_toward(ghost, f.hp, dt * (8 + absf(ghost - f.hp) * 3))
		else: ghost = f.hp
		# hovering the painted enemy counts as hovering its plate
		var over: bool = host.foes[eid].hit_rect().has_point(host.get_global_mouse_position()) and not App.pad
		if aim and over != hot and not get_global_rect().has_point(host.get_global_mouse_position()): _h(over)
		queue_redraw()
	func _gui_input(e: InputEvent) -> void:
		if (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT) or e.is_action_pressed("ui_accept"):
			host.foe_clicked(eid)
			accept_event()
	func _under(row: Array) -> Vector2: return ((row[0].position + row[-1].position + IntentTile.SIZE) / 2 + Vector2(0, IntentTile.SIZE.y * row[0].scale.y / 2 + 20) - position) / scale
	## A rule's name keeps to its own moves, however long it is. A single move leaves it a little more.
	func _habit_size(t: String, row: Array) -> int:
		var fs := UI.dz(21)
		var wide: float = maxf(1.6, row.size()) * 118.0 * row[0].scale.x / scale.x - 4
		while fs > 13 and UI.heavy.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > wide: fs -= 1
		return fs
	func habit_box() -> Rect2:
		var d: Dictionary = DB.enemies[host.disp.foes[eid].id]
		var row: Array = host.tiles[eid]
		if host.c.s.foes.size() < 2 or d.rule == "" or row.is_empty(): return Rect2()
		var t: String = UI.T(d.rule).get_slice(".", 0)
		var fs := _habit_size(t, row)
		var w := UI.heavy.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		var at := _under(row)
		return Rect2(position + (at - Vector2(w / 2, fs * 0.75)) * scale, Vector2(w, fs * 0.8) * scale)
	func _draw() -> void:
		var f: Dictionary = host.disp.foes[eid]
		var d: Dictionary = DB.enemies[f.id]
		if has_focus() or (aim and hot): draw_style_box(CutBox.make(Color(0, 0, 0, 0), UI.SUN, {"width": 4.0, "shadow": Vector2.ZERO}), Rect2(-10, -4, size.x + 20, 78))
		if over: draw_style_box(CutBox.make(Color(0.02, 0.085, 0.1, 0.94), Color("#2c4a4e"), {"width": 2.0, "notch": 8.0, "shadow": Vector2.ZERO}), Rect2(4, -2, size.x - 8, 20 + 2 * UI.dz(30)))
		var n: String = UI.T(d.name)
		var habit: String = UI.T(d.rule).get_slice(".", 0) if host.c.s.foes.size() > 1 and d.rule != "" else ""
		var deep := float(UI.dz(30))
		var lines := [[n, 26, 34.0 + deep + (deep - 30.0) * 0.5, UI.BONE, size.x / 2]]
		var row: Array = host.tiles[eid]
		if habit != "" and not row.is_empty():  # in the gap between the moves and the head
			var under := _under(row)
			lines.append([habit, 21, under.y, UI.SUN, under.x])
		for l in lines:
			var fs := UI.dz(l[1])
			if l[1] == 21: fs = _habit_size(l[0], row)
			else: while fs > UI.dz(17) and UI.heavy.get_string_size(l[0], HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > size.x + 24: fs -= 1
			var w := UI.heavy.get_string_size(l[0], HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
			if l[1] == 21: draw_style_box(CutBox.make(Color(0.02, 0.085, 0.1, 0.86), Color(0, 0, 0, 0), {"width": 0.0, "notch": 5.0, "shadow": Vector2.ZERO}), Rect2(l[4] - w / 2 - 8, l[2] - fs * 0.86, w + 16, fs * 1.12))  # legible on any sky
			draw_string_outline(UI.heavy, Vector2(l[4] - w / 2, l[2]), l[0], HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 8, UI.INK)
			draw_string(UI.heavy, Vector2(l[4] - w / 2, l[2]), l[0], HORIZONTAL_ALIGNMENT_LEFT, -1, fs, l[3])
		var r := Rect2(22, 8, size.x - 44, deep)
		HpBar.draw(self, r, f.hp, f.max, maxi(0, f.hp - shown) if shown >= 0 else 0, 0, true, ghost)
		var floor_: int = host.c.hp_floor(f) if f.has("phase") else 0
		if floor_ > 0:  # the part of the bar that is safe until it has changed
			var fw: float = r.size.x * floor_ / f.max
			draw_rect(Rect2(r.position + Vector2(2, 2), Vector2(fw - 2, r.size.y - 4)), Color(UI.INK, 0.42))
			for i in int(fw / 13.0): draw_line(r.position + Vector2(4 + i * 13, r.size.y - 4), r.position + Vector2(minf(fw - 2, 13 + i * 13), 4), Color(UI.BONE, 0.28), 2.0, true)
		if shown >= 0 and shown < f.hp:
			var t := UI.T("falls") if shown == 0 else "-%d" % (f.hp - shown)
			var fs := 27 if over else 34
			var at := Vector2(r.end.x - 8 - UI.head.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x, r.get_center().y + 9) if over else Vector2(r.end.x - 60, -6)  # in the end of the bar when a card's name is above it
			if over: draw_rect(Rect2(at.x - 5, r.position.y + 3, r.end.x - at.x + 2, r.size.y - 6), Color("#061417"))  # off the stripes, so it can be read
			draw_string_outline(UI.head, at, t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 10, UI.INK)
			draw_string(UI.head, at, t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, UI.SUN)
		if d.patterns.size() > 1 and f.phase == 0:
			var x := r.position.x + r.size.x * (0.6 if host.c.s.rank >= 10 else 0.5)
			draw_line(Vector2(x, r.position.y - 9), Vector2(x, r.position.y + 2), UI.SUN, 4)  # above and below, never through the digits
			draw_line(Vector2(x, r.end.y - 2), Vector2(x, r.end.y + 9), UI.SUN, 4)
		if f.guard > 0:
			Glyph.shield(self, Vector2(16, 23), UI.dz(27), UI.TEAL)
			_n(Vector2(16, 24), str(f.guard), UI.dz(27), UI.INK)
		var x := size.x - 8
		if f.power > 0:
			Glyph.power(self, Vector2(x, 20), 19)
			_n(Vector2(x + 2, 46), str(f.power), UI.dz(27), UI.SUN, 8)
			x -= UI.dz(44)
		if f.briar > 0:
			Glyph.briar(self, Vector2(x, 20), 18)
			_n(Vector2(x + 2, 46), str(f.briar), UI.dz(27), Color("#ff9d52"), 8)
			if host.falls.has(eid): _n(Vector2(size.x / 2, -10), UI.T("Briar will finish it"), UI.dz(22), Color("#ff9d52"), 7)
	func _n(p: Vector2, t: String, fs: int, col: Color, out: int = 0) -> void:
		var w := UI.head.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		if out > 0: draw_string_outline(UI.head, p + Vector2(-w / 2, fs * 0.32), t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, out, UI.INK)
		draw_string(UI.head, p + Vector2(-w / 2, fs * 0.32), t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)

class SparkDial extends Control:
	var host
	var pop := 0.0
	var clock := 0.0
	func _process(dt: float) -> void:
		clock += dt
		pop = maxf(0, pop - dt * 3)
		queue_redraw()
	func _draw() -> void:
		if host.disp.is_empty(): return
		var n: int = host.disp.spark
		var p := size / 2
		var r := 56.0 * (1.0 + pop * 0.12)
		var q := PackedVector2Array()
		for i in 24: q.append(p + Vector2.from_angle(TAU * i / 24 + (0.0 if App.still() else clock * 0.18)) * r * (1.28 if i % 2 == 0 else 1.02))
		draw_colored_polygon(q, UI.INK)
		var q2 := PackedVector2Array()
		for v in q: q2.append(p + (v - p) * 0.92)
		draw_colored_polygon(q2, UI.RED if n > 0 else Color("#3b2a24"))
		draw_circle(p, r * 0.9, UI.INK)
		draw_circle(p, r * 0.82, UI.SUN if n > 0 else Color("#3d4c48"))
		var t := str(n)
		var w := UI.head.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 70).x
		draw_string(UI.head, p + Vector2(-w / 2, 21), t, HORIZONTAL_ALIGNMENT_LEFT, -1, 70, UI.INK)
		var s := UI.T("Spark")
		w = UI.heavy.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, UI.dz(22)).x
		draw_string_outline(UI.heavy, Vector2(p.x - w / 2, p.y + 78), s, HORIZONTAL_ALIGNMENT_LEFT, -1, UI.dz(22), 8, UI.INK)
		draw_string(UI.heavy, Vector2(p.x - w / 2, p.y + 78), s, HORIZONTAL_ALIGNMENT_LEFT, -1, UI.dz(22), UI.BONE)

class PileButton extends Control:
	var host
	var kind := "draw"
	var pop := 0.0
	const NAME := {"draw": "Draw", "disc": "Discard", "spent": "Burned", "fed": "Fed"}
	func _ready() -> void:
		custom_minimum_size = Vector2(92, 116)
		size = custom_minimum_size
		focus_mode = Control.FOCUS_ALL
		texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		App.tip(self, func(): return {"draw": UI.T("Cards you will draw. Order hidden."), "disc": UI.T("Your discard pile. It becomes the draw pile when that runs out."), "spent": UI.T("Burned cards. Gone until this fight ends."), "fed": UI.T("Cards the sun has eaten. They come back when this fight ends.")}[kind])
		focus_entered.connect(queue_redraw)
		focus_exited.connect(queue_redraw)
	func _process(dt: float) -> void:
		if pop > 0:
			pop = maxf(0, pop - dt * 3)
			queue_redraw()
	func _gui_input(e: InputEvent) -> void:
		if (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT) or e.is_action_pressed("ui_accept"):
			Piles.pile(host.c, kind)
			accept_event()
	func _draw() -> void:
		if host.disp.is_empty(): return
		var n: int = host.disp[kind].size()
		var b := Art.ui("card_back")
		var col := Color.WHITE if n > 0 else Color(0.4, 0.45, 0.45)
		if kind == "spent": col *= Color(0.75, 0.5, 0.42)
		if kind == "fed": col *= Color(1.0, 0.75, 0.5)
		for i in mini(3, maxi(1, n)):
			var r := Rect2(12 + i * 4, 8 - i * 4 - pop * 8, 62, 86)
			if b != null: draw_texture_rect(b, r, false, col)
			else: draw_rect(r, UI.SEA)
		if has_focus(): draw_rect(Rect2(6, -4, 80, 104), UI.SUN, false, 4)
		var t := str(n)
		draw_circle(Vector2(72, 80), 20, UI.INK)
		var w := UI.head.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 27).x
		draw_string(UI.head, Vector2(72 - w / 2, 89), t, HORIZONTAL_ALIGNMENT_LEFT, -1, 27, UI.BONE)
		var s: String = UI.T(NAME[kind])
		w = UI.bold.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, UI.dz(20)).x
		draw_string_outline(UI.bold, Vector2(46 - w / 2, 117), s, HORIZONTAL_ALIGNMENT_LEFT, -1, UI.dz(20), 7, UI.INK)
		draw_string(UI.bold, Vector2(46 - w / 2, 117), s, HORIZONTAL_ALIGNMENT_LEFT, -1, UI.dz(20), UI.BONE)

## Ready Memory on the left, the one still in the sun's mouth on the right.
class MemorySlot extends Control:
	var host
	var hot := false
	var clock := 0.0
	var fold := 1.0
	var ash := 0.0
	var ghost = null
	var catch_ := 0.0
	func _ready() -> void:
		focus_mode = Control.FOCUS_ALL
		mouse_entered.connect(func(): hot = true)
		mouse_exited.connect(func(): hot = false)
		App.tip(self, func():
			var s := "[b][color=#f7ac39]%s[/color][/b]\n%s" % [UI.T("Memory"), UI.T(Describe.KEYWORDS["Memory"])]
			if host.disp.ready != null: s += "\n\n[b]%s[/b] %s [b](%s)[/b]" % [UI.T("Ready:"), UI.mark(IntentTile.reward(host.disp.ready.k, host.c.mem_total(host.disp.ready)).replace(", next turn", ""), "#65d5cb") + host._extra(host.disp.ready) + _habit(host.disp.ready), App.key_name("memory")]
			if host.disp.pending != null: s += "\n[b]%s[/b] %s" % [UI.T("Pending:"), UI.mark(IntentTile.reward(host.disp.pending.k, host.c.mem_total(host.disp.pending)), "#65d5cb") + host._extra(host.disp.pending) + _habit(host.disp.pending)]
			return s)
	func _habit(m: Dictionary) -> String: return "\n" + UI.mark(UI.T(Describe.keepsake(m.from)), "#ffd58a") if Describe.keepsake(m.get("from", "")) != "" and not m.has("small") else ""
	func unfold() -> void:
		ash = 0
		if App.t(1) == 0: return
		fold = 0.0
		create_tween().tween_property(self, "fold", 1.0, App.t(0.32)).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	func spend() -> void:
		ghost = null
		ash = 0
	func burn() -> void:
		ghost = host.disp.ready
		ash = 1.0
	func catch_pending() -> void: catch_ = 1.0
	## Where a stolen move waits for its turn, in screen space.
	func pocket() -> Vector2: return global_position + Vector2(216, 89) * scale
	func _process(dt: float) -> void:
		clock += dt
		ash = maxf(0, ash - dt * 2.0)
		catch_ = maxf(0, catch_ - dt * 2.5)
		queue_redraw()
	func _gui_input(e: InputEvent) -> void:
		if (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT) or e.is_action_pressed("ui_accept"):
			host.memory_pressed()
			accept_event()
	func _draw() -> void:
		var s: Dictionary = host.disp
		if s.is_empty(): return
		var a := Rect2(0, 20, 158, 128)
		var on: bool = s.ready != null
		if on:
			var pu := 0.7 + 0.3 * sin(clock * 4)
			for i in 4: draw_style_box(CardView._glow(Color(UI.SUN, (0.5 - i * 0.11) * pu), 4 + i * 4), a.grow(3 + i * 4))
		draw_style_box(CutBox.make(Color("#0a2126") if not on else Color("#3a2410"), UI.SUN if on else Color("#3c5a58"), {"width": 5.0 if hot or has_focus() else 3.0, "notch": 16.0}), a)
		var lab := UI.T("Play Memory") if on else UI.T("Memory")
		var lw := UI.heavy.get_string_size(lab, HORIZONTAL_ALIGNMENT_LEFT, -1, UI.dz(24)).x
		draw_style_box(CutBox.make(Color(0.02, 0.085, 0.1, 0.92), UI.SUN if on else Color("#3c7278"), {"width": 2.0, "notch": 6.0, "rough": 1.0, "shadow": Vector2.ZERO}), Rect2(-4, -10, lw + 18, 31))
		draw_string_outline(UI.heavy, Vector2(4, 13), lab, HORIZONTAL_ALIGNMENT_LEFT, -1, UI.dz(24), 8, UI.INK)
		draw_string(UI.heavy, Vector2(4, 13), lab, HORIZONTAL_ALIGNMENT_LEFT, -1, UI.dz(24), UI.SUN if on else UI.DIM)
		if on:
			_owner(s.ready, a.grow(-5))
			_mem(s.ready, a.get_center(), 1.0, fold, 1.0)
			var fr := UI.T("Free, this turn only")
			var fz := UI.dz(18)
			var fw := UI.bold.get_string_size(fr, HORIZONTAL_ALIGNMENT_LEFT, -1, fz).x
			var fx0 := maxf(-14.0, a.get_center().x - fw / 2)
			draw_style_box(CutBox.make(UI.SUN, UI.INK, {"width": 2.0, "notch": 5.0, "rough": 1.0, "shadow": Vector2.ZERO}), Rect2(fx0 - 8, a.end.y - 14, fw + 16, fz + 8))
			draw_string(UI.bold, Vector2(fx0, a.end.y - 14 + fz * 0.98), fr, HORIZONTAL_ALIGNMENT_LEFT, -1, fz, UI.INK)
		elif ash > 0 and ghost != null: _mem(ghost, a.get_center() - Vector2(0, (1 - ash) * 30), 1.0, 1.0, ash)
		else:
			var e := UI.T("empty")
			draw_string(UI.ital, a.get_center() + Vector2(-26, 8), e, HORIZONTAL_ALIGNMENT_LEFT, -1, UI.dz(24), Color("#55726f"))
		if s.pending != null:
			var b := Rect2(172, 46, 88, 86).grow(catch_ * 8)
			draw_style_box(CutBox.make(Color("#0a2126"), Color("#a8622a"), {"width": 2.5, "notch": 12.0}), b)
			_owner(s.pending, b.grow(-4))
			_mem(s.pending, b.get_center(), 0.62, 1.0, 0.8)
			draw_string_outline(UI.bold, Vector2(170, 38), UI.T("Next turn"), HORIZONTAL_ALIGNMENT_LEFT, -1, UI.dz(19), 7, UI.INK)
			draw_string(UI.bold, Vector2(170, 38), UI.T("Next turn"), HORIZONTAL_ALIGNMENT_LEFT, -1, UI.dz(19), UI.DIM)
	## Whoever lost the move looks out from behind it.
	func _owner(m: Dictionary, r: Rect2) -> void:
		if m.get("from", "") == "": return
		var t := Art.actor(m.from)
		if t == null: return
		var w := float(t.get_width())
		var ask := minf(w, t.get_height() * 0.62)
		draw_texture_rect_region(t, r, Rect2((w - ask) / 2, 0, ask, ask * r.size.y / r.size.x), Color(1.0, 0.62, 0.3, 0.42))
	func _mem(m: Dictionary, p: Vector2, z: float, f: float, al: float) -> void:
		draw_set_transform(p, 0, Vector2(maxf(0.02, absf(f)) * z, z))
		var col := UI.suit_col(m.k)
		col.a = al
		Glyph.suit(self, m.k, Vector2(-32, 0), 32, col, Color(UI.INK, al))
		if m.k == "T":
			draw_string(UI.heavy, Vector2(8, -4), UI.T("Draw %d") % m.n, HORIZONTAL_ALIGNMENT_LEFT, -1, UI.dz(23), Color(UI.BONE, al))
			draw_string(UI.heavy, Vector2(8, 22), UI.T("+1 Spark"), HORIZONTAL_ALIGNMENT_LEFT, -1, UI.dz(21), Color(UI.BONE, al))
		else:
			var t := str(host.c.mem_total(m))  # with what your relics add, in gold when they do
			draw_string_outline(UI.head, Vector2(10, 21), t, HORIZONTAL_ALIGNMENT_LEFT, -1, 60, 10, Color(UI.INK, al))
			draw_string(UI.head, Vector2(10, 21), t, HORIZONTAL_ALIGNMENT_LEFT, -1, 60, Color(UI.BONE if host.c.mem_total(m) == int(m.n) else UI.SUN, al))
		draw_set_transform(Vector2.ZERO)

## The aiming thread between a card and whatever it could reach.
class AimLine extends Control:
	var host
	var clock := 0.0
	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		z_index = 48
	func _process(dt: float) -> void:
		clock += dt
		if host.sel != "" or host.mem_sel: queue_redraw()
	func _draw() -> void:
		if host.c == null: return
		var from := Vector2.ZERO
		if host.mem_sel: from = host.mem_slot.global_position + Vector2(80, 80)
		elif host.sel != "" and host.cards.has(host.sel):
			var v: CardView = host.cards[host.sel]
			from = v.position + Vector2(125, 352 - 352 * v.scale.y * 0.96)
		else: return
		z_index = 48 if host.prop.is_empty() else 0  # a settled theft runs behind the other moves
		if not host.prop.is_empty():
			var t: Control = host.tiles[host.prop.eid][host.prop.ord]
			_thread(from, t.global_position + Vector2(t.size.x / 2, t.size.y), UI.SUN, 5, true)
			_thread(t.global_position + t.size / 2, host.sun.position, UI.SUN, 3)
			return
		if host.aiming and not App.pad: _thread(from, get_global_mouse_position(), UI.BONE, 4)
		for eid in host.tiles:
			for t in host.tiles[eid]:
				if t.eligible and t.hot: _thread(from, t.global_position + t.size / 2, UI.suit_col(t.k), 4)
	## `under` comes along the floor and up from below, so it never crosses a neighbour's move.
	func _thread(a: Vector2, b: Vector2, col: Color, w: float, under: bool = false) -> void:
		var q := PackedVector2Array()
		for i in 25:
			var u := i / 24.0
			if under:
				var m := Vector2(lerpf(a.x, b.x, 0.98), lerpf(a.y, b.y, 0.12))
				q.append(a.lerp(m, u).lerp(m.lerp(b, u), u))
			else: q.append(a.lerp(b, u) - Vector2(0, sin(u * PI) * minf(140, a.distance_to(b) * 0.2)))
		draw_polyline(q, UI.INK, w + 6, true)
		for i in range(0, 24):
			if fmod(i + (0.0 if App.still() else clock * 9), 3.0) < 2.0: draw_line(q[i], q[i + 1], col, w, true)

## The counting half of a boss rule: a few words and, when it counts, a row of pips.
class StateRow extends Control:
	var host
	var st := {}
	var pop := 0.0
	func _init() -> void:
		custom_minimum_size = Vector2(0, 0)
		mouse_filter = Control.MOUSE_FILTER_IGNORE
	func show_state(d: Dictionary) -> void:
		if d == st: return
		if not st.is_empty(): pop = 1.0
		var grew := st.is_empty() != d.is_empty()
		st = d
		custom_minimum_size.y = 0 if d.is_empty() else UI.fs(34)
		if grew:
			host.rule_box.reset_size()
			host.layout.call_deferred()
		queue_redraw()
	func _process(dt: float) -> void:
		if pop > 0:
			pop = maxf(0, pop - dt * 2.5)
			queue_redraw()
	func _draw() -> void:
		if st.is_empty(): return
		var h := size.y
		draw_rect(Rect2(0, 0, size.x, h), Color(UI.SUN, 0.12 + 0.35 * pop))
		draw_rect(Rect2(0, 0, 4, h), UI.SUN)
		var f := UI.fs(22)
		var room := size.x - 20 - (130.0 if st.has("suits") else 0.0 if not st.has("n") else 30.0 * maxi(int(st.of), mini(8, int(st.n))) + 14)
		while f > 13 and UI.heavy.get_string_size(st.text, HORIZONTAL_ALIGNMENT_LEFT, -1, f).x > room: f -= 1
		draw_string(UI.heavy, Vector2(14, h / 2 + f * 0.34), st.text, HORIZONTAL_ALIGNMENT_LEFT, -1, f, UI.BONE)
		if st.has("suits"):
			var sx := 26.0 + UI.heavy.get_string_size(st.text, HORIZONTAL_ALIGNMENT_LEFT, -1, f).x + 16
			for k in st.suits:
				var on: bool = st.suits[k]
				draw_circle(Vector2(sx, h / 2), 15 + (pop * 3 if on else 0.0), UI.SUN if on else Color("#0b2429"))
				Glyph.suit(self, k, Vector2(sx, h / 2), 10, UI.suit_col(k) if on else Color("#4b6f70"))
				sx += 38
			return
		if not st.has("n"): return
		var x := 26.0 + UI.heavy.get_string_size(st.text, HORIZONTAL_ALIGNMENT_LEFT, -1, f).x + 10
		if int(st.of) == 0 and int(st.n) > 8:
			draw_string(UI.head, Vector2(x, h / 2 + 10), str(st.n), HORIZONTAL_ALIGNMENT_LEFT, -1, 30, UI.SUN)
			return
		for i in maxi(int(st.of), int(st.n)):
			var p := Vector2(x + i * 30, h / 2)
			draw_circle(p, 11 + pop * 2, UI.INK)
			draw_circle(p, 8.5 + pop * 2, UI.SUN if i < int(st.n) else Color("#1c4248"))
