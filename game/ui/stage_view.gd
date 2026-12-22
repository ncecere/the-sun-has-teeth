class_name StageView
extends Control
## The painted world behind play, with weather, light and parallax.
const LOOK := {
	"salt": {"horizon": 0.52, "water": 0.35, "cloud": 1.0, "light": Color(1.0, 0.66, 0.3, 0.16), "bits": "spray"},
	"market": {"horizon": 0.56, "water": 0.0, "cloud": 1.2, "light": Color(1.0, 0.85, 0.55, 0.12), "bits": "ribbons"},
	"orchard": {"horizon": 0.54, "water": 0.0, "cloud": 0.7, "light": Color(1.0, 0.7, 0.45, 0.16), "bits": "petals"},
	"marsh": {"horizon": 0.5, "water": 1.0, "cloud": 0.9, "light": Color(1.0, 0.86, 0.5, 0.12), "bits": "letters"},
	"noon": {"horizon": 0.5, "water": 0.0, "cloud": 0.6, "light": Color(1.0, 0.6, 0.2, 0.2), "bits": "embers", "heat": 1.0},
	"under": {"horizon": 0.5, "water": 0.9, "cloud": 0.8, "light": Color(0.8, 0.5, 1.0, 0.12), "bits": "motes"},
	"sun": {"horizon": 0.55, "water": 0.0, "cloud": 1.4, "light": Color(1.0, 0.45, 0.15, 0.3), "bits": "embers", "heat": 1.6},
}
var img: TextureRect
var mat: ShaderMaterial
var weather: Weather
var clock := 0.0
var look := Vector2.ZERO
var stage := ""
const FLOOR := 0.625
const STAND := 0.85  ## where the floor sits on calm screens, zoomed so no empty masonry shows
var floor_ratio := 0.66
var shake_t := 0.0
var shake_amp := 0.0
var dim_v := 0.0
var light_base := Color.WHITE
var lightning := 0.0
var rage := 0.0      ## the boss has changed
var teeth := 0.0     ## lit teeth, 0 to 3
var rage_v := 0.0
var teeth_v := 0.0
var battle := false  ## lifts every painted floor to one height so fighters and hand share the screen

static func make(stage_: String, battle_: bool = false) -> StageView:
	var s := StageView.new()
	s.battle = battle_
	s.stage = stage_
	return s

func _ready() -> void:
	UI.full(self)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var back := ColorRect.new()
	back.color = UI.INK.darkened(0.45)
	back.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(UI.full(back))
	img = TextureRect.new()
	img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	img.stretch_mode = TextureRect.STRETCH_SCALE
	img.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mat = ShaderMaterial.new()
	mat.shader = preload("res://game/shaders/stage.gdshader")
	img.material = mat
	add_child(UI.full(img))
	weather = Weather.new()
	weather.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(UI.full(weather))
	set_stage(stage)
	resized.connect(_fit)
	_fit()

func set_stage(s: String) -> void:
	stage = s
	img.texture = Art.scene(s)
	floor_ratio = clampf(Art.floor_y(s), 0.62, 0.7)
	var reg := s.trim_prefix("stage_").get_slice("_", 0)
	var L: Dictionary = LOOK.get(reg, {"horizon": 0.5, "water": 0.0, "cloud": 0.5, "light": Color(1, 0.7, 0.4, 0.08), "bits": "motes"})
	if not s.begins_with("stage_"): L = {"hub": {"horizon": 0.6, "water": 1.0, "cloud": 0.9, "light": Color(1, 0.5, 0.25, 0.10), "bits": "motes", "floor": 2.0}, "title": {"horizon": 0.9, "water": 0.0, "cloud": 0.5, "light": Color(1, 0.45, 0.15, 0.2), "bits": "embers", "floor": 2.0}}.get(s, {"horizon": 0.3, "water": 0.0, "cloud": 0.35, "light": Color(1, 0.6, 0.3, 0.10), "bits": "motes", "floor": 2.0})
	mat.set_shader_parameter("floor_y", L.get("floor", floor_ratio))
	mat.set_shader_parameter("lift", floor_ratio - FLOOR if battle and s.begins_with("stage_") else 0.0)
	mat.set_shader_parameter("horizon", L.horizon)
	mat.set_shader_parameter("water", L.water)
	mat.set_shader_parameter("cloud", L.cloud)
	mat.set_shader_parameter("heat", L.get("heat", 0.0))
	light_base = L.light
	mat.set_shader_parameter("light", L.light)
	if s == "title": mat.set_shader_parameter("light_at", Vector2(0.72, 0.32))
	weather.set_kind(L.bits, floor_ratio if s.begins_with("stage_") else 1.0)

var homes_was := PackedVector3Array()
var mending := 0.0
## The island remembers one home at a time. `homes` is five of (x, y, 0 to 1).
func remember(homes: PackedVector3Array) -> void:
	if not Art.has("scenes/hub_ruin.webp"): return
	mat.set_shader_parameter("ruin", Art.scene("hub_ruin"))
	mat.set_shader_parameter("forgotten", 1.0)
	mat.set_shader_parameter("home", homes)
	if not homes_was.is_empty() and homes_was != homes: mending = 1.0
	homes_was = homes.duplicate()
func _fit() -> void:
	if size.y <= 0: return
	mat.set_shader_parameter("aspect_x", (size.x / size.y) / (1920.0 / 1080.0))
	img.pivot_offset = Vector2(size.x / 2, 0)
	img.scale = Vector2.ONE * (STAND / floor_ratio if not battle and stage.begins_with("stage_") else 1.0)
func floor_px() -> float: return size.y * (FLOOR if battle else (STAND if stage.begins_with("stage_") else floor_ratio))

func _process(dt: float) -> void:
	var still := App.still()
	if not still: clock += dt
	var m := get_viewport().get_mouse_position() / get_viewport_rect().size * 2.0 - Vector2.ONE
	look = look.lerp(Vector2.ZERO if still or App.pad else m.clamp(-Vector2.ONE, Vector2.ONE), 1.0 - exp(-dt * 4.0))
	shake_t = maxf(0, shake_t - dt)
	position = Vector2.ZERO if shake_t <= 0 or not App.settings.shake or still else Vector2(sin(shake_t * 83), cos(shake_t * 67)) * shake_amp * shake_t * 3.0
	lightning = maxf(0, lightning - dt * 2.4)
	mat.set_shader_parameter("t", clock)
	mat.set_shader_parameter("look", look)
	mat.set_shader_parameter("depth", 0.0 if still else 1.0)
	mat.set_shader_parameter("dim", dim_v)
	rage_v = move_toward(rage_v, rage, dt * 0.8)
	teeth_v = move_toward(teeth_v, teeth, dt * 1.6)
	mat.set_shader_parameter("rage", rage_v)
	mending = maxf(0.0, mending - dt * 0.8)
	mat.set_shader_parameter("mending", mending)
	mat.set_shader_parameter("teeth", teeth_v)
	weather.push = 1.0 + rage_v * 1.6 + maxf(0.0, teeth_v - 1.0) * 0.5
	var L := light_base
	L.a += teeth_v * 0.05 + rage_v * 0.08
	L.a += lightning * (0.2 if App.settings.reduced_flash else 0.8)
	mat.set_shader_parameter("light", L)
	weather.look = look

func shake(n: float) -> void:
	shake_amp = n
	shake_t = 0.32
func darken(to: float, sec: float) -> void: create_tween().tween_property(self, "dim_v", to, sec)

## Small drifting shapes, one vocabulary per region. Cosmetic randomness only.
class Weather extends Control:
	var kind := "motes"
	var bits: Array = []
	var look := Vector2.ZERO
	var clock := 0.0
	var low := 1.0
	var push := 1.0
	const COUNT := {"spray": 46, "ribbons": 15, "petals": 34, "letters": 12, "embers": 46, "motes": 40}
	func set_kind(k: String, floor_: float) -> void:
		kind = k
		low = floor_
		bits = []
		for i in COUNT.get(k, 30): bits.append(_new(true))
	func _new(anywhere: bool = false) -> Dictionary:
		var z := randf_range(0.35, 1.15)
		var b := {"p": Vector2(randf(), randf()), "z": z, "a": randf() * TAU, "w": randf_range(-1.6, 1.6), "s": randf_range(0.7, 1.3), "c": randi() % 3, "life": randf() * 8.0}
		if not anywhere:
			match kind:
				"embers": b.p = Vector2(randf(), 1.05)
				"petals": b.p = Vector2(randf_range(-0.1, 1.05), -0.05)
				_: b.p = Vector2(-0.06, randf())
		return b
	func _process(dt: float) -> void:
		if App.still():
			if clock == 0.0: queue_redraw()
			clock = 0.001
			return
		clock += dt
		for i in bits.size():
			var b: Dictionary = bits[i]
			var gust := 0.7 + 0.5 * sin(clock * 0.35 + b.p.y * 2.0)
			var v := Vector2.ZERO
			match kind:
				"spray": v = Vector2(0.055 * gust, 0.008 * sin(clock + b.a))
				"ribbons": v = Vector2(0.06 * gust, 0.02 * sin(clock * 1.3 + b.a))
				"petals": v = Vector2(0.03 * gust, 0.055)
				"letters": v = Vector2(0.036 * gust, 0.018 * sin(clock * 0.8 + b.a))
				"embers": v = Vector2(0.012 * sin(clock + b.a), -0.055)
				_: v = Vector2(0.007 * sin(clock * 0.6 + b.a), -0.009)
			b.p += v * b.z * dt * push
			b.a += b.w * dt
			b.life += dt
			if b.p.x > 1.08 or b.p.y > 1.08 or b.p.y < -0.08 or b.p.x < -0.12: bits[i] = _new()
		queue_redraw()
	func _draw() -> void:
		for b in bits:
			var p: Vector2 = Vector2(b.p.x * size.x, b.p.y * size.y * low) - look * 11.0 * b.z
			var k: float = b.z * b.s
			match kind:
				"spray":
					draw_line(p, p + Vector2(15 * k, -1.5 * k), Color(0.8, 0.95, 0.9, 0.16 * b.z), 2.0 * k, true)
				"embers":
					var tw: float = 0.45 + 0.4 * sin(b.life * 5.0 + b.a)
					draw_circle(p, 5.5 * k, Color(1, 0.42, 0.12, 0.13 * tw))
					draw_circle(p, 2.3 * k, Color(1, 0.76, 0.35, 0.85 * tw))
				"petals":
					draw_set_transform(p, b.a, Vector2(1, 0.35 + 0.6 * absf(sin(b.life * 1.7))) * k)
					draw_colored_polygon(PackedVector2Array([Vector2(-10, 0), Vector2(-3, -6), Vector2(8, -3), Vector2(11, 2), Vector2(2, 6)]), [Color("#ff9d52"), Color("#ffe4b1"), Color("#a8e8dc")][b.c] * Color(1, 1, 1, 0.62))
				"letters":
					draw_set_transform(p, sin(b.a) * 0.5, Vector2(1, 0.4 + 0.6 * absf(cos(b.life * 0.9))) * k)
					draw_rect(Rect2(-17, -11, 34, 22), Color("#ffe9c2") * Color(1, 1, 1, 0.55))
					draw_polyline(PackedVector2Array([Vector2(-17, -11), Vector2(0, 3), Vector2(17, -11)]), Color(0.1, 0.15, 0.15, 0.55), 1.6, true)
				"ribbons":
					var q := PackedVector2Array()
					for i in 9: q.append(p + Vector2(i * 9 * k, sin(clock * 3.0 + i * 0.8 + b.a) * 6 * k))
					draw_polyline(q, [UI.RED, UI.BONE, UI.TEAL][b.c] * Color(1, 1, 1, 0.5), 5.0 * k, true)
				_:
					draw_circle(p, 5.0 * k, Color(1, 0.85, 0.6, 0.05 + 0.04 * sin(b.life * 1.8)))
					draw_circle(p, 1.8 * k, Color(1, 0.9, 0.7, 0.32 + 0.22 * sin(b.life * 1.8)))
			draw_set_transform(Vector2.ZERO)
