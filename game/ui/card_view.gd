class_name CardView
extends Control
## One printed card. Lays itself out from typed data; art, frame and numbers never bake rules in.
signal picked(v: CardView)
signal inspected(v: CardView)
const BASE := Vector2(250, 352)
static var f_text: Font
static var f_bold: Font
static var f_head: Font

var id := ""
var up := 0
var iid := ""
var combat: Combat = null
var price := -1        ## effective cost, or -1 for printed
var usable := true
var chosen := false
var hot := false       ## hovered or focused
var match_feed := false
var lot := false
var count := 0
var face := true
var interactive := true
var clock := 0.0
var title: Label
var text: RichTextLabel
var dest := {}          ## hand animation target
var settled := false
var burn := 0.0
var name_fs := 25.0
var fade := 1.0

static func fonts() -> void:
	if f_text != null: return
	var mk := func(p: String) -> FontFile:
		var f: FontFile = load(p).duplicate()
		f.multichannel_signed_distance_field = true
		f.msdf_pixel_range = 10
		f.msdf_size = 56
		f.fallbacks = [UI.body]
		return f
	f_text = UI.num(mk.call("res://game/fonts/AlegreyaSans-Bold.ttf"))
	f_bold = UI.num(mk.call("res://game/fonts/AlegreyaSans-ExtraBold.ttf"))
	var h := FontVariation.new()
	h.base_font = UI.head.base_font
	h.variation_opentype = UI.head.variation_opentype
	f_head = h

static func make(id_: String, up_: int = 0, k: float = 1.0, o: Dictionary = {}) -> CardView:
	fonts()
	var v := CardView.new()
	v.id = id_
	v.up = up_
	v.iid = o.get("iid", "")
	v.combat = o.get("combat", null)
	v.interactive = o.get("interactive", true)
	v.custom_minimum_size = BASE * k
	v.size = BASE * k
	v.size_flags_vertical = Control.SIZE_SHRINK_CENTER  # a tall row must not stretch the print
	v.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	return v

func k() -> float: return size.x / BASE.x
func def() -> Dictionary: return DB.cards[id]

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	focus_mode = Control.FOCUS_ALL if interactive else Control.FOCUS_NONE
	mouse_filter = Control.MOUSE_FILTER_STOP if interactive else Control.MOUSE_FILTER_IGNORE
	title = UI.label("", 26, UI.INK, f_head, {"center": true})
	title.clip_text = false
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	add_child(title)
	text = RichTextLabel.new()
	text.bbcode_enabled = true
	text.scroll_active = false
	text.mouse_filter = Control.MOUSE_FILTER_IGNORE
	text.add_theme_color_override("default_color", Color("#13292c"))
	text.add_theme_font_override("normal_font", f_text)
	text.add_theme_font_override("bold_font", f_bold)
	add_child(text)
	if interactive:
		mouse_entered.connect(func(): _hot(true))
		mouse_exited.connect(func(): if not (has_focus() and App.nav): _hot(false))
		focus_entered.connect(func(): _hot(App.nav))
		focus_exited.connect(func(): _hot(false))
		if not has_meta("tip"): App.tip(self, _large)
	resized.connect(refresh)
	refresh()

func _hot(on: bool) -> void:
	if hot == on: return
	hot = on
	if on: Sound.sfx("raise")
	queue_redraw()

## An improved card is the same print with gold leaf worked into it: rays from the corner and a second keyline.
func _gild(wr: Rect2, z: float) -> void:
	var o := Vector2(wr.end.x, wr.position.y)
	var l := wr.size.length()
	for i in 7:
		var a := PI * 0.5 + (i + 0.5) / 7.0 * PI * 0.5
		var w := 0.035 + 0.012 * (i % 3)
		var r := l * (0.34 + 0.1 * ((i * 2) % 3))
		var pts := PackedVector2Array([o, o + Vector2.from_angle(a - w) * r, o + Vector2.from_angle(a) * (r + 12 * z), o + Vector2.from_angle(a + w) * r])
		var clip := Geometry2D.intersect_polygons(pts, PackedVector2Array([wr.position, Vector2(wr.end.x, wr.position.y), wr.end, Vector2(wr.position.x, wr.end.y)]))
		for c in clip: draw_colored_polygon(c, Color(1.0, 0.76, 0.27, 0.62))
	var q := CutBox.outline(wr.grow(-6 * z), 3.0 * z, 9.0 * z)
	q.append(q[0])
	draw_polyline(q, Color(1.0, 0.8, 0.36, 0.95), 2.4 * z, true)

## Large print: past 115% the paper runs out, so the whole card is read out beside the pointer at full size.
func _large() -> String:
	if App.settings.text_scale <= 1.15: return ""
	var d := def()
	return "[b][color=#f7ac39]%s[/color][/b]   %s   [color=#b9aa86]%s[/color]\n%s" % [UI.T(d.name) + ("+" if up == 1 else ""), UI.T("Costs %d") % (int(d.cost[up]) if price < 0 else price), UI.T(DB.SUIT_NAME[d.suit]) if not d.get("junk", false) else UI.T("Clutter"), UI.mark(Describe.card(d, up, combat, iid))]

## In a crowded hand of large print a neighbour hides most of the ribbon, so the name is set again, on as many lines as it needs, in the strip that shows.
var tab := 0.0:
	set(v):
		if absf(v - tab) > 1.0 or (v == 0.0) != (tab == 0.0): queue_redraw()
		if v != tab:
			tab = v
			if title != null: refresh()
func _name_tab(z: float) -> void:
	var w := (tab - 14.0) * z
	var words := title.text.split(" ")
	var lines := [words[0]]
	var fs := int(32 * z)
	for x in words.slice(1):
		var join: String = lines[-1] + " " + x
		if f_head.get_string_size(join, HORIZONTAL_ALIGNMENT_LEFT, -1, int(25 * z)).x <= w - 14 * z: lines[-1] = join
		else: lines.append(x)
	for l in lines: while fs > int(15 * z) and f_head.get_string_size(l, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > w - 14 * z: fs -= 1
	var hgt := (lines.size() * fs * 0.98) + 14 * z
	var top := 48.0 * z
	draw_style_box(CutBox.make(Color("#f3dba8"), UI.INK, {"width": 2.0, "notch": 6.0 * z, "rough": 1.5, "shadow": Vector2.ZERO}), Rect2(7 * z, top, w, hgt))
	for i in lines.size(): draw_string(f_head, Vector2(14 * z, top + 5 * z + fs * (0.86 + i * 0.98)), lines[i], HORIZONTAL_ALIGNMENT_LEFT, -1, fs, UI.INK)

func label() -> String: return def().name + ("+" if up == 1 else "")

func refresh() -> void:
	if title == null: return
	var z := k()
	title.visible = face
	text.visible = face
	if not face:
		queue_redraw()
		return
	var d := def()
	title.visible = false  # measured here, drawn on the ribbon in _draw
	title.text = UI.T(d.name) + ("+" if up == 1 else "")
	name_fs = 25.0
	while name_fs > 14 and f_head.get_string_size(title.text, HORIZONTAL_ALIGNMENT_LEFT, -1, int(name_fs * 4)).x / 4.0 > 172.0: name_fs -= 0.5
	var body := Describe.card(d, up, combat, iid)
	# As large as the paper allows, up to the size the player asked for.
	var ts := 26.0 * minf(App.settings.text_scale, 1.3)
	var wide := 208.0
	if tab > 0.0:  # only a strip of the paper shows, so the words are set to fit the strip
		wide = maxf(70.0, tab - 28.0)
		for w in body.split(" "): while ts > 15.0 and f_bold.get_string_size(w, HORIZONTAL_ALIGNMENT_LEFT, -1, int(ts * 4)).x / 4.0 > wide - 4.0: ts -= 0.5
		while ts > 13.0 and f_bold.get_multiline_string_size(body, HORIZONTAL_ALIGNMENT_LEFT, (wide - 6.0) * 4.0, int(ts * 4.0)).y / 4.0 > 122.0: ts -= 0.5
	while tab == 0.0 and ts > 15.0 and f_bold.get_multiline_string_size(body, HORIZONTAL_ALIGNMENT_LEFT, 200.0 * 4.0, int(ts * 4.0)).y / 4.0 - 2.0 * (body.length() / 24) > 110.0: ts -= 0.7
	text.add_theme_font_size_override("normal_font_size", int(round(ts * z)))
	text.add_theme_font_size_override("bold_font_size", int(round(ts * z)))
	text.add_theme_constant_override("line_separation", int(-2 * z))
	text.text = "[center]" + UI.mark(body, "#8f2413") + "[/center]"
	text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	text.position = Vector2(21, 219) * z
	text.size = Vector2(wide, 114) * z
	queue_redraw()

func _process(dt: float) -> void:
	if chosen or match_feed or lot or (hot and usable):
		clock += dt
		queue_redraw()

func _draw() -> void:
	var z := k()
	var r := Rect2(Vector2.ZERO, size)
	if burn > 0: modulate = Color(1.0 + burn, 1.0 - burn * 0.6, 1.0 - burn * 0.9, 1.0 - burn)
	draw_rect(Rect2(r.position + Vector2(9, 13) * z, r.size - Vector2(12, 14) * z), Color(0, 0, 0, 0.34))
	if not face:
		var b := Art.ui("card_back")
		if b != null: draw_texture_rect(b, r, false)
		else: draw_style_box(CutBox.make(UI.INK, UI.SUN), r)
		return
	var d := def()
	var fr := {"F": "card_fang", "S": "card_shell", "T": "card_star"}
	var fname: String = "card_junk" if d.get("junk", false) else fr[d.suit]
	if chosen or (hot and usable) or match_feed or lot:
		var gc := UI.SUN if chosen or hot else (UI.suit_col(d.suit) if match_feed else UI.TEAL)
		var pu := 0.65 + 0.35 * sin(clock * 5.0) if not App.still() else 1.0
		for i in 4: draw_style_box(_glow(Color(gc, (0.42 - i * 0.09) * pu), 3 + i * 4), r.grow((1 + i * 3.4) * z))
	var info: Dictionary = Art.info().get("ui", {}).get(fname, {})
	var win: Array = info.get("win", [0.06, 0.12, 0.94, 0.58]) if info.get("win", null) != null else [0.06, 0.12, 0.94, 0.58]
	var wr := Rect2(Vector2(win[0], win[1]) * r.size, Vector2(win[2] - win[0], win[3] - win[1]) * r.size)
	draw_rect(wr.grow(3 * z), UI.INK)
	var a := Art.card(id)
	if a != null:
		var s := Vector2(a.get_width(), a.get_height())
		var asp := wr.size.x / wr.size.y
		var src := Rect2(0, s.y * 0.5 - s.x / asp * 0.5, s.x, s.x / asp) if s.x / asp <= s.y else Rect2(0, 0, s.x, s.y)
		draw_texture_rect_region(a, wr.grow(2 * z), src)
		if up == 1: _gild(wr, z)
	else:
		draw_rect(wr, UI.SEA)
		Glyph.suit(self, d.suit, wr.get_center(), 44 * z)
	var ft := Art.ui(fname)
	if ft != null: draw_texture_rect(ft, r, false)
	if up == 1:
		var g := Art.ui("card_gold_corner")
		if g != null:
			var gs := 60.0 * z
			draw_set_transform(Vector2(size.x - gs, size.y), 0, Vector2(1, -1))
			draw_texture_rect(g, Rect2(Vector2.ZERO, Vector2(gs, gs * g.get_height() / g.get_width())), false)
			draw_set_transform(Vector2.ZERO)
	# the name, centred in the space right of the cost
	var nf := int(round(name_fs * z))
	var nw := f_head.get_string_size(title.text, HORIZONTAL_ALIGNMENT_LEFT, -1, nf).x
	if tab > 0.0: _name_tab(z)
	else: draw_string(f_head, Vector2(141.0 * z - nw / 2, 23.5 * z + nf * 0.3), title.text, HORIZONTAL_ALIGNMENT_LEFT, -1, nf, UI.INK)
	# suit word plate
	var word: String = UI.T(DB.SUIT_NAME[d.suit]) if not d.get("junk", false) else UI.T("Clutter")
	var wf := int(18 * z)
	var ww := f_bold.get_string_size(word, HORIZONTAL_ALIGNMENT_LEFT, -1, wf).x
	var pr := Rect2(size.x / 2 - ww / 2 - 25 * z, wr.end.y - 15 * z, ww + 46 * z, 29 * z)
	draw_style_box(CutBox.make(UI.INK, UI.suit_col(d.suit), {"width": 1.8, "notch": 7.0 * z, "rough": 1.0, "shadow": Vector2.ZERO}), pr)
	Glyph.suit(self, d.suit, Vector2(pr.position.x + 18 * z, pr.get_center().y), 10.5 * z)
	draw_string(f_bold, Vector2(pr.position.x + 33 * z, pr.end.y - 8.6 * z), word, HORIZONTAL_ALIGNMENT_LEFT, -1, wf, UI.BONE)
	if d.rarity in ["uncommon", "rare"]:
		for i in (1 if d.rarity == "uncommon" else 2):
			var x := pr.end.x + (12 + i * 15) * z
			draw_colored_polygon(PackedVector2Array([Vector2(x, wr.end.y - 8 * z), Vector2(x + 7 * z, wr.end.y), Vector2(x, wr.end.y + 8 * z), Vector2(x - 7 * z, wr.end.y)]), UI.SUN if d.rarity == "rare" else UI.TEAL)
	# cost
	var cp := Vector2(27, 27) * z
	var cr := 25.0 * z
	var printed := int(d.cost[up])
	var c := printed if price < 0 else price
	var disc := Art.ui("cost_disc")
	if disc != null: draw_texture_rect(disc, Rect2(cp - Vector2(cr, cr) * 1.12, Vector2(cr, cr) * 2.24), false)
	else:
		draw_circle(cp, cr, UI.INK)
		draw_circle(cp, cr * 0.86, UI.SUN)
	var cs := str(c)
	var cf := int(36 * z)
	var cw := f_head.get_string_size(cs, HORIZONTAL_ALIGNMENT_LEFT, -1, cf).x
	var cc := UI.BONE if c == printed else (UI.REDTEXT if c > printed else UI.TEAL)
	draw_string_outline(f_head, cp + Vector2(-cw / 2, cf * 0.31), cs, HORIZONTAL_ALIGNMENT_LEFT, -1, cf, int(7 * z), UI.INK)
	draw_string(f_head, cp + Vector2(-cw / 2, cf * 0.31), cs, HORIZONTAL_ALIGNMENT_LEFT, -1, cf, cc)
	if lot: _tag(UI.T("Auctioned: 1 less"), UI.TEAL, z)
	if count > 1:
		draw_circle(Vector2(size.x - 24 * z, size.y - 26 * z), 21 * z, UI.INK)
		var cts := "x%d" % count
		var tw := f_bold.get_string_size(cts, HORIZONTAL_ALIGNMENT_LEFT, -1, int(23 * z)).x
		draw_string(f_bold, Vector2(size.x - 24 * z - tw / 2, size.y - 18 * z), cts, HORIZONTAL_ALIGNMENT_LEFT, -1, int(23 * z), UI.BONE)
	if not usable: draw_rect(Rect2(Vector2(8, 8) * z, size - Vector2(16, 16) * z), Color(0.02, 0.07, 0.09, 0.5))

func _tag(s: String, col: Color, z: float) -> void:
	var w := f_bold.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, int(17 * z)).x
	draw_rect(Rect2(size.x / 2 - w / 2 - 10 * z, -24 * z, w + 20 * z, 24 * z), UI.INK)
	draw_string(f_bold, Vector2(size.x / 2 - w / 2, -6 * z), s, HORIZONTAL_ALIGNMENT_LEFT, -1, int(17 * z), col)
static var _gl := {}
static func _glow(c: Color, w: int) -> StyleBoxFlat:
	var key := w
	if not _gl.has(key):
		var s := StyleBoxFlat.new()
		s.draw_center = false
		s.set_border_width_all(w)
		s.set_corner_radius_all(16)
		_gl[key] = s
	_gl[key].border_color = c
	return _gl[key].duplicate() if true else _gl[key]

func _gui_input(e: InputEvent) -> void:
	if not interactive: return
	if e is InputEventMouseButton and e.pressed:
		if e.button_index == MOUSE_BUTTON_LEFT:
			picked.emit(self)
			accept_event()
		elif e.button_index == MOUSE_BUTTON_RIGHT:
			inspected.emit(self)
			accept_event()
	elif e.is_action_pressed("ui_accept"):
		picked.emit(self)
		accept_event()
	elif e.is_action_pressed("inspect"):
		inspected.emit(self)
		accept_event()
