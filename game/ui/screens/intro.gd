extends Screen
## Nine seconds: what the sun took, and the one trick this game is about. Skippable with anything.
var done := false
var lab: Label
var sun: SunMouth
var stage: StageView
var cover: ColorRect
var hero: Actor
var crab: Actor
var fx: Fx
func _ready() -> void:
	stage = backdrop("stage_salt_2", 0.0, true)
	hero = Actor.make(DB.HEROES.breakwater.art, 430, 1.0)
	crab = Actor.make("tithe_crab", 360, -1.0)
	add_child(hero)
	add_child(crab)
	cover = ColorRect.new()
	cover.color = UI.INK.darkened(0.5)
	cover.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(UI.full(cover))
	var w := StageView.Weather.new()
	add_child(UI.full(w))
	w.set_kind("embers", 1.0)
	sun = SunMouth.new()
	sun.r = 210
	add_child(sun)
	fx = Fx.new()
	fx.z_index = 6
	add_child(fx)
	lab = UI.title("", 74, UI.BONE, {"center": true})
	UI.outline(lab, 18)
	lab.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(lab)
	var s := UI.label(UI.T("Press anything to skip"), 24, UI.BONE, null, {"center": true})
	UI.outline(s, 7)
	add_child(s)
	UI.at(s, Control.PRESET_CENTER_BOTTOM, Vector2(0, -40))
	Sound.music("title", "calm")
	layout()
	if not App.settings.setup_seen:
		App.set_opt("setup_seen", true)
		Pause.first.call_deferred()
	_play.call_deferred()
func layout() -> void:
	sun.position = Vector2(size.x / 2, size.y * 0.38)
	lab.size = Vector2(size.x - 200, 120)
	lab.position = Vector2(100, size.y * 0.72)
	hero.position = Vector2(size.x * 0.27, stage.floor_px() + 20)
	crab.position = Vector2(size.x * 0.74, stage.floor_px() + 20)
## Waits, but not while the first settings page is open. False once the player has left.
func _wait(s: float) -> bool:
	while s > 0 or App.main.modal_open():
		await get_tree().process_frame
		if done or not is_inside_tree(): return false
		if not App.main.modal_open(): s -= get_process_delta_time()
	return not done
func _line(s: String) -> void:
	lab.text = UI.T(s)
	lab.modulate.a = 0
	lab.create_tween().tween_property(lab, "modulate:a", 1.0, 0.2)
func _play() -> void:
	if not await _wait(0.05): return
	_line("The sun ate an island.")
	var g := sun.create_tween()
	g.tween_property(sun, "scale", Vector2.ONE * 1.12, 2.7)
	if not await _wait(1.45): return
	_line("Nobody remembers which one.")
	if not await _wait(1.45): return
	# the world, and somebody about to be hit
	lab.text = ""
	var still: bool = App.still()
	var t := create_tween().set_parallel(true)
	t.tween_property(cover, "modulate:a", 0.0, 0.35)
	t.tween_property(sun, "position", Vector2(size.x / 2, size.y * 0.15), 0.5 if not still else 0.01).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	t.tween_property(sun, "scale", Vector2.ONE * 0.62, 0.5 if not still else 0.01).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	var tile := IntentTile.new()
	add_child(tile)
	tile.focus_mode = Control.FOCUS_NONE
	tile.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tile.set_tile({"k": "F", "n": 9, "lock": false}, true)
	tile.pivot_offset = tile.size / 2
	tile.scale = Vector2.ONE * 1.5
	tile.position = crab.position + Vector2(-tile.size.x / 2, -crab.bounds.y - tile.size.y - 44)
	# six left, nine coming
	var bar := Control.new()
	bar.set_meta("hp", 6.0)
	bar.size = Vector2(300, 40)
	bar.position = Vector2(hero.position.x - 150, hero.position.y + 14)
	bar.draw.connect(func():
		var r := Rect2(0, 0, 300, 34)
		bar.draw_rect(r.grow(4), UI.INK)
		bar.draw_rect(r, Color("#3a120d"))
		bar.draw_rect(Rect2(0, 0, 300 * bar.get_meta("hp") / 72.0, 34), UI.RED)
		if not bar.has_meta("safe"): for q in 3: bar.draw_line(Vector2(3 + q * 9, 32), Vector2(12 + q * 9, 2), UI.SUN, 3)
		var tx := "6/72"
		var tw := UI.head.get_string_size(tx, HORIZONTAL_ALIGNMENT_LEFT, -1, 32).x
		bar.draw_string_outline(UI.head, Vector2(150 - tw / 2, 28), tx, HORIZONTAL_ALIGNMENT_LEFT, -1, 32, 8, UI.INK)
		bar.draw_string(UI.head, Vector2(150 - tw / 2, 28), tx, HORIZONTAL_ALIGNMENT_LEFT, -1, 32, UI.BONE))
	add_child(bar)
	var warn := UI.label(UI.T("6 HP left. 9 coming."), 34, UI.REDTEXT, UI.heavy, {"center": true})
	UI.outline(warn, 10)
	add_child(warn)
	warn.size = Vector2(500, 44)
	warn.position = Vector2(hero.position.x - 250, bar.position.y + 38)
	Sound.sfx("bite")
	lab.position.y = size.y * 0.83
	_line("Steal the move that is about to kill you.")
	if not await _wait(1.0): return
	# a card goes up, the move comes off
	hero.cast("feed", 0.45)
	var card := CardView.make("sounding", 0, 0.62, {"interactive": false})
	add_child(card)
	card.pivot_offset = card.size / 2
	card.position = hero.centre() + Vector2(-165, -150) - card.size / 2
	card.scale = Vector2.ONE * 0.3
	# held up long enough to be read as a card, because the card is the price
	var up := card.create_tween()
	up.tween_property(card, "scale", Vector2.ONE * 1.5, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_line("Feed the sun a card.")
	if not await _wait(0.85): return
	var c := card.create_tween().set_parallel(true)
	c.tween_property(card, "position", sun.position - card.size / 2, 0.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	c.tween_property(card, "scale", Vector2.ONE * 0.2, 0.5).set_ease(Tween.EASE_IN)
	c.tween_property(card, "rotation", 1.2, 0.5)
	if not await _wait(0.5): return
	card.queue_free()
	var teeth := SunMouth.Sockets.new()  # and a tooth stays lit
	teeth.sun = sun
	add_child(teeth)
	teeth.size = Vector2(196, 62)
	teeth.position = Vector2(sun.position.x - 98, sun.position.y + 118)
	sun.lit = 1
	sun.eat()
	Sound.sfx("feed")
	fx.scraps(sun.position, [UI.SUN, UI.RED, UI.BONE], 18)
	var mine := tile.position
	tile.stolen = true
	warn.queue_free()
	bar.set_meta("safe", 1)
	bar.queue_redraw()
	fx.ring(mine + tile.size / 2, UI.SUN, 150)
	var m := tile.create_tween()
	m.tween_property(tile, "position", hero.top() + Vector2(-tile.size.x / 2, -tile.size.y - 40), 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN_OUT)
	Sound.sfx("stolen")
	if not await _wait(0.75): return
	_line("Make it yours next turn.")
	crab.shake_t = 0.3
	if not await _wait(0.7): return
	hero.attack(size.x * 0.24, true)
	# the same tile, the same nine, going the other way
	var back := tile.create_tween().set_parallel(true)
	back.tween_property(tile, "position", crab.centre() - tile.size / 2, hero.contact(true)).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	back.tween_property(tile, "scale", Vector2.ONE * 0.9, hero.contact(true))
	if not await _wait(hero.contact(true)): return
	tile.queue_free()
	Sound.sfx("heavy")
	fx.burst(crab.centre(), UI.SUN, 190, 13)
	fx.slash(crab.centre(), 0.4, UI.BONE, 330)
	fx.number(crab.top() + Vector2(0, -30), "9", UI.SUN, 110)
	crab.hurt(9)
	crab.die()
	stage.shake(16.0)
	if not await _wait(1.0): return
	lab.text = ""
	sun.bite()
	Sound.sfx("bite")
	if not await _wait(0.45): return
	_leave()
func _leave() -> void:
	if done: return
	done = true
	App.set_opt("intro_seen", true)
	App.main.go("title")
func _input(e: InputEvent) -> void:
	if App.main.modal_open(): return
	if (e is InputEventKey or e is InputEventMouseButton or e is InputEventJoypadButton) and e.pressed:
		get_viewport().set_input_as_handled()
		_leave()
