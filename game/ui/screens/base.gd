class_name Screen
extends Control
## Shared bits for full screens.
var args := {}
var back_cb := Callable()
func _unhandled_input(e: InputEvent) -> void:
	if App.main.modal_open(): return
	if (e.is_action_pressed("menu") or e.is_action_pressed("ui_cancel")) and back_cb.is_valid():
		get_viewport().set_input_as_handled()
		Sound.sfx("back")
		back_cb.call()
func backdrop(scene: String, dim: float = 0.0, battle: bool = false) -> StageView:
	var s := StageView.make(scene, battle)
	add_child(s)
	s.dim_v = dim
	return s
func run() -> Run: return App.run
## A quiet strip along the top with the traveller's vitals. Every mid-voyage screen carries it.
func vitals() -> Vitals:
	var v := Vitals.new()
	add_child(v)
	return v
func back_button(cb: Callable, text: String = "Back") -> Button:
	back_cb = cb
	var b := UI.button(UI.T(text), cb)
	add_child(b)
	UI.at(b, Control.PRESET_BOTTOM_LEFT, Vector2(48, -44))
	return b
## Staggered entrance for a row of controls.
func deal(list: Array, from: Vector2 = Vector2(0, 90), step: float = 0.06) -> void:
	if App.still() or App.t(1) == 0: return
	for i in list.size():
		var c: Control = list[i]
		c.modulate.a = 0
	await get_tree().process_frame
	await get_tree().process_frame
	for i in list.size():
		var c: Control = list[i]
		if not is_instance_valid(c): continue
		var home := c.position
		c.position = home + from
		var t := c.create_tween().set_parallel(true)
		t.tween_property(c, "position", home, App.t(0.32)).set_delay(App.t(i * step)).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		t.tween_property(c, "modulate:a", 1.0, App.t(0.16)).set_delay(App.t(i * step))

class Vitals extends Control:
	var hp := -1
	var gold := -1
	var clock := 0.0
	var relics: HFlowContainer
	var deck_b: Button
	var menu_b: Button
	func _ready() -> void:
		UI.full(self)
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		relics = HFlowContainer.new()
		relics.position = Vector2(610 + _more(), 22)
		relics.size = Vector2(700 - _more(), 60)
		resized.connect(fit)
		add_child(relics)
		var h := UI.hbox(10)
		deck_b = UI.button("", func(): Piles.deck(App.run))
		App.tip(deck_b, UI.T("Your deck, by suit."))
		menu_b = UI.button(UI.T("Menu"), func(): Pause.open())
		h.add_child(deck_b)
		h.add_child(menu_b)
		add_child(h)
		UI.at(h, Control.PRESET_TOP_RIGHT, Vector2(-30, 22))
		sync()
	## Larger text makes the health bar deeper and longer, and moves the rest along.
	func _more() -> float: return 100.0 * clampf((App.settings.text_scale - 1.0) / 0.5, 0.0, 1.0)
	func sync() -> void:
		var s: Dictionary = App.run.s
		hp = s.hp
		gold = s.gold
		deck_b.text = UI.T("Deck %d") % s.deck.size()
		UI.clear(relics)
		for r in s.relics: relics.add_child(RelicIcon.make(r.id, 54, r.n))
		if s.get("friend", null) != null: relics.add_child(RelicIcon.make(s.friend.id, 54))
		held = relics.get_child_count()
		more_b = UI.button("", func(): Piles.relics(App.run), {"size": 24})
		App.tip(more_b, UI.T("Everything you carry."))
		relics.add_child(more_b)
		fit()
		queue_redraw()
	var held := 0
	var more_b: Button
	## One row of relics, and a button for the rest: a long voyage must not spill them over the page.
	func fit() -> void:
		if more_b == null or not is_instance_valid(more_b): return
		var gap: int = relics.get_theme_constant("h_separation")
		var room := int((relics.size.x + gap) / (54 + gap))
		var show := held
		if held > room:
			more_b.text = "+%d" % held
			show = maxi(0, int((relics.size.x - more_b.get_combined_minimum_size().x) / (54 + gap)))
		more_b.text = "+%d" % (held - show)
		more_b.visible = show < held
		for i in held: relics.get_child(i).visible = i < show
	func _process(dt: float) -> void:
		clock += dt
		if App.run != null and (hp != App.run.s.hp or gold != App.run.s.gold or held != App.run.s.relics.size() + int(App.run.s.get("friend", null) != null) or deck_b.text != UI.T("Deck %d") % App.run.s.deck.size()): sync()
	func _draw() -> void:
		if App.run == null: return
		var s: Dictionary = App.run.s
		draw_rect(Rect2(0, 0, size.x, 96), Color(0.015, 0.06, 0.075, 0.82))
		draw_line(Vector2(0, 96), Vector2(size.x, 96), Color("#7d5426"), 3)
		var h: Dictionary = DB.HEROES[s.hero]
		var m := _more()
		draw_string(UI.head, Vector2(34, 47 - m * 0.04), h.name, HORIZONTAL_ALIGNMENT_LEFT, -1, 40 + int(m * 0.06), UI.BONE)
		HpBar.draw(self, Rect2(34, 58 - m * 0.05, 230 + m * 0.9, 24 + m * 0.13), s.hp, s.max_hp, 0, 0)
		draw_set_transform(Vector2(m, 0))
		Glyph.coin(self, Vector2(312, 48), 21)
		draw_string(UI.num(UI.heavy), Vector2(342, 60), str(s.gold), HORIZONTAL_ALIGNMENT_LEFT, -1, 36 + int(m * 0.1), UI.SUN)
		for i in 3:
			var c := Vector2(452 + i * 40, 48)
			draw_circle(c, 16, Color("#132e33"))
			draw_arc(c, 16, 0, TAU, 24, UI.SUN if i < s.hunger else Color("#3c5a58"), 2, true)
			if i < s.hunger:
				var t := Art.ui("tooth")
				if t != null: draw_texture_rect(t, Rect2(c - Vector2(13, 15), Vector2(26, 30)), false)
