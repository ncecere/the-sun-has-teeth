class_name IntentTile
extends Control
## One announced enemy move. Shows order, suit, number, lock and what stealing it would give.
signal chosen(t: IntentTile)
const SIZE := Vector2(112, 132)
var eid := 0
var ord := 0
var k := "F"
var n := 0
var lock := false
var state := ""       ## "" live, stolen, done, blocked
var eligible := false ## the selected card can steal this
var proposed := false
var hot := false
var stolen := false   ## the copy that flies to the Memory pocket
var tag := ""         ## e.g. broadside
var clock := randf() * 6
var flip := 1.0
var tear := 0.0
var bump := 0.0
var base_y := 0.0

func _init() -> void:
	custom_minimum_size = SIZE
	size = SIZE
	pivot_offset = SIZE / 2
	focus_mode = Control.FOCUS_ALL
func _ready() -> void:
	mouse_entered.connect(func(): _hot(true))
	mouse_exited.connect(func(): if not has_focus(): _hot(false))
	focus_entered.connect(func(): _hot(true))
	focus_exited.connect(func(): _hot(false))
func _hot(v: bool) -> void:
	hot = v
	if v and eligible: Sound.sfx("raise")
func set_tile(t: Dictionary, fresh: bool) -> void:
	var was_n := n
	k = t.k
	n = int(t.n)
	lock = t.lock
	state = t.get("x", "")
	if fresh and App.t(1) > 0 and not App.still():
		tear = 0
		flip = 0.0
		create_tween().tween_property(self, "flip", 1.0, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).set_delay(ord * 0.07)
	elif was_n != n and not fresh: bump = 1.0
	queue_redraw()
func tear_off() -> void:
	state = "stolen"
	if App.t(1) == 0: tear = 1.0
	else: create_tween().tween_property(self, "tear", 1.0, App.t(0.34)).set_ease(Tween.EASE_IN)
func _process(dt: float) -> void:
	clock += dt
	bump = maxf(0, bump - dt * 3)
	queue_redraw()
func plain() -> String:
	match k:
		"F": return UI.T("Hits you for %d.") % n
		"S": return UI.T("Gains %d Guard for your next turn.") % n
		_: return UI.T("Gains %d Power. Its Fangs grow from the next reveal.") % n
static func reward(k_: String, n_: int) -> String:
	match k_:
		"F": return UI.T("Hit one enemy for %d, free, next turn.") % n_
		"S": return UI.T("Gain %d Guard, free, next turn.") % n_
		_: return UI.T("Draw %d and gain 1 Spark, free, next turn.") % n_

func _draw() -> void:
	var c := SIZE / 2
	var bob := 0.0 if App.still() else sin(clock * 2.0) * 3.0
	var z := 1.0 + (0.10 if (hot or proposed) else 0.0) + bump * 0.22 + (0.03 * sin(clock * 6) if eligible and not App.still() else 0.0)
	var gone := state != ""
	var col := UI.suit_col(k)
	draw_set_transform(c + Vector2(0, bob), 0, Vector2(maxf(0.02, absf(flip)) * z, z))
	var r := Rect2(-c.x + 8, -c.y + 14, SIZE.x - 16, SIZE.y - 28)
	if eligible or proposed:
		var pu := 0.7 + 0.3 * sin(clock * 6)
		for i in 4: draw_style_box(CardView._glow(Color(UI.SUN if proposed else col, 0.5 * pu - i * 0.1), 4 + i * 4), r.grow(3 + i * 4))
	if stolen:
		for i in 5: draw_style_box(CardView._glow(Color(col, 0.6 - i * 0.11), 5 + i * 5), r.grow(4 + i * 5))
	var fill := Color("#3a1a0c") if stolen else Color("#0a2126") if not gone else Color("#0a1a1d", 0.75)
	var b := CutBox.make(fill, (Color("#ffd58a") if hot or proposed else col) if not gone else Color("#3a4a4a"), {"width": 4.0, "notch": 16.0, "rough": 4.0, "shadow": Vector2(0, 6)})
	if tear > 0 and state == "stolen":
		draw_set_transform(c + Vector2(-26 * tear, bob - 50 * tear), -0.4 * tear, Vector2(z, z))
		modulate.a = 1.0 - tear * 0.62
	else: modulate.a = 0.55 if state in ["done", "blocked"] else 1.0
	draw_style_box(b, r)
	Glyph.suit(self, k, Vector2(0, -18), 25, Color(0, 0, 0, 0) if not gone else Color("#5d6c69"))
	var f := UI.head
	var s := str(n) if k != "T" else "+%d" % n
	var fs := 45
	var w := f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	draw_string_outline(f, Vector2(-w / 2, 41), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 10, UI.INK)
	draw_string(f, Vector2(-w / 2, 41), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, UI.BONE if not gone else Color("#8b948c"))
	# order numeral
	if stolen:
		draw_set_transform(Vector2.ZERO)
		return
	draw_circle(r.position + Vector2(6, 7), 14, UI.INK)
	draw_circle(r.position + Vector2(6, 7), 12, UI.BONE)
	draw_string(UI.heavy, r.position + Vector2(1, 14), str(ord + 1), HORIZONTAL_ALIGNMENT_LEFT, -1, 20, UI.INK)
	if lock:
		Glyph.lock(self, Vector2(r.end.x - 6, r.position.y + 8), 12)
		var x := r.position.x + 16
		while x < r.end.x - 10:
			if x + 7 < -w / 2 - 5 or x > w / 2 + 5:  # the stitches part around the number
				draw_line(Vector2(x, r.end.y - 9), Vector2(x + 7, r.end.y - 2), UI.BONE, 2.5, true)
				draw_line(Vector2(x + 7, r.end.y - 9), Vector2(x, r.end.y - 2), UI.BONE, 2.5, true)
			x += 13
	if tag != "" and not gone:
		var tw := UI.heavy.get_string_size(tag, HORIZONTAL_ALIGNMENT_LEFT, -1, 17).x
		draw_rect(Rect2(-tw / 2 - 6, r.position.y - 19, tw + 12, 21), UI.RED)
		draw_string(UI.heavy, Vector2(-tw / 2, r.position.y - 3), tag, HORIZONTAL_ALIGNMENT_LEFT, -1, 17, UI.BONE)
	if gone and state != "done" or proposed:
		draw_line(Vector2(r.position.x + 8, r.end.y - 14), Vector2(r.end.x - 8, r.position.y + 14), UI.INK, 13, true)
		draw_line(Vector2(r.position.x + 8, r.end.y - 14), Vector2(r.end.x - 8, r.position.y + 14), UI.SUN if state != "blocked" else UI.TEAL, 6, true)
	draw_set_transform(Vector2.ZERO)

func _gui_input(e: InputEvent) -> void:
	if (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT) or e.is_action_pressed("ui_accept"):
		chosen.emit(self)
		accept_event()
