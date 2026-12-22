class_name UI
## Palette, type and small builders shared by every screen.
const INK := Color("#07191c")
const BONE := Color("#ffe4b1")
const SUN := Color("#f7ac39")
const RED := Color("#cf4026")
const TEAL := Color("#65d5cb")
const SEA := Color("#123c46")
const DIM := Color("#b9aa86")
const PANEL := Color("#0b242a")
const PAPER := Color("#f3d9a4")
const REDTEXT := Color("#ff8b6b")

static var body: FontFile
static var bold: FontFile
static var heavy: FontFile
static var ital: FontFile
static var head: Font
static var theme: Theme

static func suit_col(k: String) -> Color:
	var alt: bool = App.settings.palette == 1
	match k:
		"F": return Color("#d8447e") if alt else Color("#e0502f")
		"S": return Color("#4aa8ff") if alt else TEAL
	return Color("#ffd84a") if alt else SUN

static func fs(n: float) -> int: return int(round(n * App.settings.text_scale))
## Lettering drawn straight onto the battle. It grows too, as far as its place allows.
static func dz(n: float) -> int: return int(round(n * clampf(App.settings.text_scale, 1.0, 1.22)))

static func setup() -> void:
	body = load("res://game/fonts/AlegreyaSans-Medium.ttf")
	bold = load("res://game/fonts/AlegreyaSans-Bold.ttf")
	heavy = load("res://game/fonts/AlegreyaSans-ExtraBold.ttf")
	ital = load("res://game/fonts/AlegreyaSans-MediumItalic.ttf")
	var g := FontVariation.new()
	g.base_font = load("res://game/fonts/Grenze.ttf")
	g.variation_opentype = {TextServerManager.get_primary_interface().name_to_tag("wght"): 780}
	head = g
	# Missing scripts fall back to the operating system's fonts, which Godot allows by default.
	g.fallbacks = [bold]
	rebuild()

static func num(f: Font) -> FontVariation:
	var v := FontVariation.new()
	v.base_font = f
	v.opentype_features = {TextServerManager.get_primary_interface().name_to_tag("tnum"): 1, TextServerManager.get_primary_interface().name_to_tag("lnum"): 1}
	return v

static func rebuild() -> void:
	var hc: bool = App.settings.high_contrast
	var t := Theme.new()
	t.default_font = num(body)
	t.default_font_size = fs(26)
	var btn := func(fill: Color, edge: Color, extra := {}) -> CutBox:
		var o := {"pad": [26, 11], "width": 3.0, "rough": 3.0, "notch": 9.0}
		o.merge(extra, true)
		return CutBox.make(fill, edge, o)
	for cls in ["Button", "OptionButton", "MenuButton"]:
		t.set_stylebox("normal", cls, btn.call(Color("#143a42") if not hc else Color.BLACK, BONE if hc else Color("#3c7278")))
		t.set_stylebox("hover", cls, btn.call(Color("#1d525a"), SUN, {"shadow": Vector2(0, 8), "expand": 2.0}))
		t.set_stylebox("pressed", cls, btn.call(Color("#0b2a30"), SUN, {"shadow": Vector2.ZERO}))
		t.set_stylebox("disabled", cls, btn.call(Color("#0c2126"), Color("#28474b"), {"shadow": Vector2.ZERO}))
		t.set_stylebox("focus", cls, btn.call(Color(0, 0, 0, 0), SUN, {"width": 5.0, "shadow": Vector2.ZERO, "expand": 4.0}))
		t.set_color("font_color", cls, BONE)
		t.set_color("font_hover_color", cls, Color.WHITE)
		t.set_color("font_focus_color", cls, Color.WHITE)
		t.set_color("font_pressed_color", cls, SUN)
		t.set_color("font_hover_pressed_color", cls, SUN)
		t.set_color("font_disabled_color", cls, Color("#7f8f86"))
		t.set_font("font", cls, num(bold))
		t.set_font_size("font_size", cls, fs(27))
	t.set_stylebox("panel", "PanelContainer", CutBox.make(Color.BLACK if hc else PANEL, BONE if hc else Color("#2d5c62"), {"pad": [30, 24], "rough": 5.0, "notch": 16.0, "shadow": Vector2(0, 9)}))
	t.set_stylebox("panel", "TooltipPanel", CutBox.make(Color("#061417"), SUN, {"pad": [16, 10]}))
	t.set_color("font_color", "Label", BONE)
	t.set_color("default_color", "RichTextLabel", BONE)
	t.set_font("normal_font", "RichTextLabel", num(body))
	t.set_font("bold_font", "RichTextLabel", num(heavy))
	t.set_font("italics_font", "RichTextLabel", ital)
	for k in ["normal_font_size", "bold_font_size", "italics_font_size"]: t.set_font_size(k, "RichTextLabel", fs(26))
	var bar := StyleBoxFlat.new()
	bar.bg_color = Color("#0a2025")
	bar.set_corner_radius_all(4)
	bar.content_margin_left = 7
	bar.content_margin_right = 7
	var grab := StyleBoxFlat.new()
	grab.bg_color = Color("#4b8388")
	grab.set_corner_radius_all(4)
	var grab2: StyleBoxFlat = grab.duplicate()
	grab2.bg_color = SUN
	for cls in ["VScrollBar", "HScrollBar"]:
		t.set_stylebox("scroll", cls, bar)
		t.set_stylebox("grabber", cls, grab)
		t.set_stylebox("grabber_highlight", cls, grab2)
		t.set_stylebox("grabber_pressed", cls, grab2)
	var ln := StyleBoxFlat.new()
	ln.bg_color = Color("#0a2025")
	ln.border_color = Color("#3c7278")
	ln.set_border_width_all(2)
	ln.content_margin_top = 7
	ln.content_margin_bottom = 7
	var area := StyleBoxFlat.new()
	area.bg_color = SUN
	t.set_stylebox("slider", "HSlider", ln)
	t.set_stylebox("grabber_area", "HSlider", area)
	t.set_stylebox("grabber_area_highlight", "HSlider", area)
	t.set_icon("grabber", "HSlider", _knob(BONE))
	t.set_icon("grabber_highlight", "HSlider", _knob(Color.WHITE))
	var foc := CutBox.make(Color(0, 0, 0, 0), SUN, {"width": 4.0, "shadow": Vector2.ZERO, "expand": 6.0})
	t.set_stylebox("focus", "HSlider", foc)
	t.set_stylebox("focus", "CheckButton", foc)
	t.set_stylebox("focus", "ScrollContainer", StyleBoxEmpty.new())
	t.set_stylebox("normal", "LineEdit", CutBox.make(Color("#061417"), Color("#3c7278"), {"pad": [16, 9], "shadow": Vector2.ZERO}))
	t.set_stylebox("focus", "LineEdit", foc)
	t.set_font_size("font_size", "LineEdit", fs(26))
	t.set_color("font_color", "LineEdit", BONE)
	t.set_stylebox("panel", "PopupMenu", CutBox.make(Color("#061417"), SUN, {"pad": [14, 10]}))
	t.set_font_size("font_size", "PopupMenu", fs(25))
	theme = t

static func _knob(c: Color) -> ImageTexture:
	var im := Image.create(22, 34, false, Image.FORMAT_RGBA8)
	for y in 34:
		for x in 22:
			var d := absf(x - 10.5) / 11.0 + maxf(0, absf(y - 16.5) - 8) / 9.0
			if d < 1.0: im.set_pixel(x, y, INK if d > 0.72 else c)
	return ImageTexture.create_from_image(im)

# ---------------------------------------------------------------- builders
static func T(s: String) -> String: return TranslationServer.translate(s)

static func label(text: String, size: float = 26, col: Color = BONE, font: Font = null, o: Dictionary = {}) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", fs(size))
	l.add_theme_color_override("font_color", col)
	if font != null: l.add_theme_font_override("font", font)
	if o.get("wrap", 0) > 0:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size.x = o.wrap
	if o.get("center", false): l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if o.get("right", false): l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	if o.get("shadow", false): outline(l, 8)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l
static func outline(l: Label, n: int, c: Color = INK) -> Label:
	l.add_theme_constant_override("outline_size", n)
	l.add_theme_color_override("font_outline_color", c)
	return l
static func title(text: String, size: float = 58, col: Color = BONE, o: Dictionary = {}) -> Label:
	return label(text, size, col, head, o)

static func rich(bb: String, size: float = 26, w: float = 0, col: Color = BONE) -> RichTextLabel:
	var r := RichTextLabel.new()
	r.bbcode_enabled = true
	r.fit_content = true
	r.scroll_active = false
	r.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART if w > 0 else TextServer.AUTOWRAP_OFF
	if w > 0: r.custom_minimum_size.x = w
	for k in ["normal_font_size", "bold_font_size", "italics_font_size"]: r.add_theme_font_size_override(k, fs(size))
	r.add_theme_color_override("default_color", col)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.text = bb
	return r

static func button(text: String, cb: Callable, o: Dictionary = {}) -> Button:
	var b := Button.new()
	b.text = text
	b.add_theme_font_size_override("font_size", fs(o.get("size", 27)))
	if o.has("w"): b.custom_minimum_size.x = o.w
	if o.has("h"): b.custom_minimum_size.y = o.h
	if o.get("left", false): b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	if o.get("wrap", false): b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if o.get("hot", false):
		var mk := func(f: Color, e: Color, x: float) -> CutBox: return CutBox.make(f, e, {"pad": [30, 13], "width": 4.0, "rough": 4.0, "notch": 12.0, "expand": x})
		b.add_theme_stylebox_override("normal", mk.call(SUN, INK, 0.0))
		b.add_theme_stylebox_override("hover", mk.call(Color("#ffc55e"), INK, 3.0))
		b.add_theme_stylebox_override("pressed", mk.call(Color("#d98f22"), INK, 0.0))
		for k in ["font_color", "font_hover_color", "font_focus_color", "font_pressed_color", "font_hover_pressed_color"]: b.add_theme_color_override(k, INK)
		b.add_theme_font_override("font", num(heavy))
	if o.get("danger", false): b.add_theme_color_override("font_color", REDTEXT)
	b.pressed.connect(func():
		Sound.sfx("click")
		cb.call())
	b.mouse_entered.connect(func():
		if not b.disabled: Sound.sfx("hover"))
	b.focus_entered.connect(func(): Sound.sfx("hover"))
	return b

static func icon_button(tex: Texture2D, cb: Callable, size: float = 64, tip: String = "") -> Button:
	var b := button("", cb)
	b.icon = tex
	b.expand_icon = true
	b.custom_minimum_size = Vector2(size, size)
	var pad := func(f: Color, e: Color) -> CutBox: return CutBox.make(f, e, {"pad": [8, 8], "width": 3.0, "rough": 2.0, "notch": 8.0})
	b.add_theme_stylebox_override("normal", pad.call(Color("#0b242a"), Color("#3c7278")))
	b.add_theme_stylebox_override("hover", pad.call(Color("#1d525a"), SUN))
	b.add_theme_stylebox_override("pressed", pad.call(INK, SUN))
	if tip != "": App.tip(b, tip)
	return b

static func panel(o: Dictionary = {}) -> PanelContainer:
	var p := PanelContainer.new()
	if not o.is_empty():
		var d := {"pad": o.get("pad", [30, 24]), "rough": 5.0, "notch": o.get("notch", 16.0), "shadow": Vector2(0, 9), "line": o.get("line", Color(0, 0, 0, 0))}
		p.add_theme_stylebox_override("panel", CutBox.make(o.get("fill", PANEL), o.get("edge", Color("#2d5c62")), d))
	return p
## A sheet of real paper. Text on it wants INK.
static func paper(o: Dictionary = {}) -> PanelContainer:
	var p := PanelContainer.new()
	var t := Art.ui("plate_paper")
	if t == null or App.settings.high_contrast: return panel({"fill": PAPER, "edge": INK, "pad": o.get("pad", [40, 34])})
	var b := StyleBoxTexture.new()
	b.texture = t
	b.set_texture_margin_all(62)
	var pad: Array = o.get("pad", [44, 36])
	b.content_margin_left = pad[0]
	b.content_margin_right = pad[0]
	b.content_margin_top = pad[1]
	b.content_margin_bottom = pad[1]
	b.modulate_color = o.get("tint", Color.WHITE)
	p.add_theme_stylebox_override("panel", b)
	return p
## A rubber stamp, a little crooked, thumped on by hand.
static func stamp(text: String, col: Color = RED, size: float = 46) -> Control:
	var l := title(text, size, col)
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", CutBox.make(Color(0, 0, 0, 0), col, {"pad": [22, 4], "width": 5.0, "rough": 3.0, "notch": 12.0, "shadow": Vector2.ZERO, "line": Color(col, 0.7)}))
	p.add_child(l)
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.rotation = -0.13
	p.modulate.a = 0.86
	return p

static func vbox(sep: int = 12, kids: Array = []) -> VBoxContainer:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", sep)
	for k in kids: v.add_child(k)
	return v
static func hbox(sep: int = 12, kids: Array = []) -> HBoxContainer:
	var v := HBoxContainer.new()
	v.add_theme_constant_override("separation", sep)
	for k in kids: v.add_child(k)
	return v
static func grid(cols: int, sep: int = 16) -> GridContainer:
	var g := GridContainer.new()
	g.columns = cols
	g.add_theme_constant_override("h_separation", sep)
	g.add_theme_constant_override("v_separation", sep)
	return g
static func spacer(h: float = 0, w: float = 0) -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(w, h)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if h == 0 and w == 0:
		c.size_flags_vertical = Control.SIZE_EXPAND_FILL
		c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return c
static func scroll(child: Control, h: float = 0) -> ScrollContainer:
	var s := ScrollContainer.new()
	s.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	s.follow_focus = true
	if h > 0: s.custom_minimum_size.y = h
	s.size_flags_vertical = Control.SIZE_EXPAND_FILL
	child.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	s.add_child(child)
	return s
static func img(t: Texture2D, w: float, h: float, mode: int = TextureRect.STRETCH_KEEP_ASPECT_CENTERED) -> TextureRect:
	var r := TextureRect.new()
	r.texture = t
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode = mode as TextureRect.StretchMode
	r.custom_minimum_size = Vector2(w, h)
	r.size = Vector2(w, h)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	return r
static func full(c: Control) -> Control:
	c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	return c
static func at(c: Control, preset: int, off: Vector2 = Vector2.ZERO) -> Control:
	c.set_anchors_and_offsets_preset(preset as Control.LayoutPreset, Control.PRESET_MODE_MINSIZE)
	c.position += off
	c.grow_horizontal = Control.GROW_DIRECTION_BOTH if preset in [Control.PRESET_CENTER, Control.PRESET_CENTER_TOP, Control.PRESET_CENTER_BOTTOM] else (Control.GROW_DIRECTION_BEGIN if preset in [Control.PRESET_TOP_RIGHT, Control.PRESET_BOTTOM_RIGHT, Control.PRESET_CENTER_RIGHT] else Control.GROW_DIRECTION_END)
	c.grow_vertical = Control.GROW_DIRECTION_BOTH if preset in [Control.PRESET_CENTER, Control.PRESET_CENTER_LEFT, Control.PRESET_CENTER_RIGHT] else (Control.GROW_DIRECTION_BEGIN if preset in [Control.PRESET_BOTTOM_LEFT, Control.PRESET_BOTTOM_RIGHT, Control.PRESET_CENTER_BOTTOM] else Control.GROW_DIRECTION_END)
	return c
static func clear(n: Node) -> void:
	for c in n.get_children():
		n.remove_child(c)
		c.queue_free()

## Bold keywords and numbers inside a rules sentence.
static func mark(s: String, col: String = "") -> String:
	var open := "[b]" if col == "" else "[b][color=%s]" % col
	var close := "[/b]" if col == "" else "[/color][/b]"
	var re := RegEx.create_from_string("(\\d+(\\+\\d+)?|\\b(Guard|Spark|Surge|Facets?|Briar|Orbit|Ivory|Burn|Memory|Memories|(?<!First )Hunger|Power|Dawn|Noon|Dark|Fang|Shell|Star|Shard|Brine)\\b)")
	return re.sub(s, open + "$1" + close, true)
