class_name Actor
extends Node2D
## A character: a deforming grid mesh, action poses, a grounded shadow and scripted acting.
## Origin is the point on the floor between the feet.
const HOVER := {"soot_moth": 26, "splinter_ray": 34, "glass_locust": 14, "envelope_bat": 58, "kite_eel": 60, "toll_gull": 40, "moth_broker": 12, "star_louse": 8, "coal_angel": 30, "the_dry_fleet": 40, "starved_comet": 36, "page_of_suns": 10, "weather_seller": 14, "unsent_letter": 12, "lens_bearer": 0}
const HEAVY := ["salt_giant", "keel_eater", "excavator", "grandfather_winch", "horizon_engine", "ninefold_lion", "quill_boar", "barrel_saint", "the_city_that_swims", "moon_calf", "wax_sentinel", "knife_monger", "brass_mantis"]
static var shader: Shader = preload("res://game/shaders/actor.gdshader")

var id := ""
var facing := 1.0  ## +1 looks right (heroes), -1 looks left
var height := 400.0
var pose := ""
var poses := {}
var mat: ShaderMaterial
var mesh: MeshInstance2D
var ghosts: Array = []
var clock := 0.0
var phase_off := 0.0
var hover := 0.0
var heavy := false
var root := Vector2.ZERO  ## acting offset, separate from the stage position
var tw: Tween
var lean_v := 0.0
var squash_v := 0.0
var shake_t := 0.0
var shake_amp := 0.0
var dead := false
var amp := 1.0
var bounds := Vector2(200, 400)
var idle := "idle"
var tilt := 0.0
var pop := 1.0
var pop_x := 1.0
var pulse_col := Color(0, 0, 0, 0)

static func make(id_: String, height_: float, facing_: float = 1.0) -> Actor:
	var a := Actor.new()
	a.id = id_
	a.height = height_
	a.facing = facing_
	a.hover = HOVER.get(id_, 0)
	a.heavy = HEAVY.has(id_)
	a.amp = 0.55 if a.heavy else 1.0
	a.phase_off = float(hash(id_) % 1000) / 100.0
	return a

func _ready() -> void:
	mat = ShaderMaterial.new()
	mat.shader = shader
	mesh = MeshInstance2D.new()
	mesh.material = mat
	mesh.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	add_child(mesh)
	set_pose("idle")

func key(p: String) -> String:
	if Art.has("actors/%s_%s.webp" % [id, p]): return "%s_%s" % [id, p]
	return id if Art.has("actors/%s.webp" % id) else id + "_idle"

func _pose(p: String) -> Dictionary:
	if poses.has(p): return poses[p]
	var base_key := key("idle")
	var k := key(p)
	if k == id and p != "idle": k = base_key
	var tex := Art.actor(k)
	var m := Art.actor_info(k)
	var b := Art.actor_info(base_key)
	if tex == null or m.is_empty(): return {}
	# Poses are painted on different canvases. Matching the inked area keeps the character one size.
	var s: float = height / float(b.h)
	if k != base_key:
		var alike := float(b.area) / maxf(1.0, float(m.area))
		s *= clampf(alike, 0.88, 1.08) if p == "guard" else clampf(alike, 0.8, 1.45)  # curled up, less of it shows; that must not make it a giant
	var w: float = m.w * s
	var h: float = m.h * s
	poses[p] = {"tex": tex, "w": w, "h": h, "foot": float(m.foot), "mesh": _grid(w, h, float(m.foot)), "base": minf(float(m.base) - float(b.base), 40.0) * s if p == "strike" else 0.0}
	return poses[p]

func _grid(w: float, h: float, foot: float) -> ArrayMesh:
	var nx := 14
	var ny := 18
	var pad := Vector2(0.06, 0.04)
	var v := PackedVector2Array()
	var u := PackedVector2Array()
	var ix := PackedInt32Array()
	for y in ny + 1:
		for x in nx + 1:
			var q := Vector2(float(x) / nx, float(y) / ny)
			var art := (q - pad) / (Vector2.ONE - 2.0 * pad)
			v.append(Vector2((art.x - foot) * w, (art.y - 1.0) * h))
			u.append(q)
	for y in ny:
		for x in nx:
			var a := y * (nx + 1) + x
			ix.append_array([a, a + 1, a + nx + 1, a + 1, a + nx + 2, a + nx + 1])
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = v
	arr[Mesh.ARRAY_TEX_UV] = u
	arr[Mesh.ARRAY_INDEX] = ix
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return m

func set_pose(p: String, ghost: bool = false) -> void:
	if p == "idle": p = idle
	if p == pose: return
	var d := _pose(p)
	if d.is_empty(): return
	if ghost and pose != "" and not App.still():
		_ghost(0.45, 0.16)
		smear += facing * (46.0 if p in ["strike", "step", "recover", "throw"] else (-34.0 if p in ["hurt", "windup", "guard", "block"] else -22.0))  # the change itself is a stroke, not a cut
	pose = p
	mesh.mesh = d.mesh
	mesh.texture = d.tex
	bounds = Vector2(d.w, d.h)
	mat.set_shader_parameter("size", Vector2(d.w, d.h))
	mat.set_shader_parameter("foot", d.foot)
	mat.set_shader_parameter("pad", Vector2(0.06, 0.04))

func preload_poses(list: Array) -> void:
	for p in list: _pose(p)

func _ghost(alpha: float, life: float) -> void:
	var g := MeshInstance2D.new()
	g.mesh = mesh.mesh
	g.texture = mesh.texture
	var gm: ShaderMaterial = mat.duplicate()
	gm.set_shader_parameter("rim", Color(0, 0, 0, 0))
	g.material = gm
	g.position = mesh.position
	g.scale = mesh.scale
	g.modulate = Color(1, 1, 1, alpha)
	g.z_index = -1
	add_child(g)
	var t := create_tween()
	t.tween_property(g, "modulate:a", 0.0, life)
	t.tween_callback(g.queue_free)

var smear := 0.0
var last_x := 0.0
var last_root := 0.0
func _process(dt: float) -> void:
	var still := App.still()
	# how far it went this frame, on its own or carried, drawn out behind it
	var went := (position.x - last_x) + (root.x - last_root)
	last_x = position.x
	last_root = root.x
	var pull := clampf(went / maxf(dt, 0.001) * 0.028, -130.0, 130.0) if absf(went) < 700.0 else 0.0
	smear = 0.0 if still else lerpf(smear, pull, 1.0 - exp(-dt * (60.0 if absf(pull) > absf(smear) else 17.0)))
	mat.set_shader_parameter("smear", smear if absf(smear) > 3.0 else 0.0)
	if not still:
		clock += dt
		_fidget(dt)
	var c := clock * (0.72 if heavy else 1.0) + phase_off
	var y := 0.0
	if hover > 0 and not dead: y = -hover - sin(c * 1.6) * hover * 0.28
	shake_t = maxf(0, shake_t - dt)
	var sh := Vector2.ZERO
	if shake_t > 0 and not still: sh = Vector2(sin(shake_t * 95.0), cos(shake_t * 71.0) * 0.3) * shake_amp * minf(1.0, shake_t * 6.0)
	var base: float = poses[pose].base if poses.has(pose) else 0.0
	mesh.position = root + sh + Vector2(0, y - base + 4)
	mesh.scale = Vector2(pop * pop_x, pop)
	mesh.rotation = tilt
	mat.set_shader_parameter("t", c)
	mat.set_shader_parameter("amp", 0.0 if still else amp)
	mat.set_shader_parameter("breath", 0.0 if still else (1.4 if heavy else 1.0))
	mat.set_shader_parameter("lean", lean_v)
	mat.set_shader_parameter("squash", squash_v)
	mat.set_shader_parameter("flicker", 0.0 if still else sin(c * 7.3) * sin(c * 3.1) * 0.022)
	mat.set_shader_parameter("glow", pulse_col)
	mat.set_shader_parameter("sink", root.y if root.y > 14.0 else 0.0)
	queue_redraw()

func _draw() -> void:
	if dead: return
	var w := minf(bounds.x, height * 1.4) * 0.42
	var lift := clampf(1.0 - (absf(root.y) + hover) / 260.0, 0.35, 1.0)
	draw_set_transform(Vector2(root.x * 0.9, 4), 0, Vector2(1, 0.13))
	draw_circle(Vector2.ZERO, w * 1.12 * lift, Color(0, 0, 0, 0.20))
	draw_circle(Vector2.ZERO, w * 0.86 * lift, Color(0, 0, 0, 0.30))
	draw_set_transform(Vector2.ZERO)

# ---------------------------------------------------------------- acting
func _new() -> Tween:
	if tw != null: tw.kill()
	tw = create_tween()
	return tw
func param(p: String, v: Variant) -> void: mat.set_shader_parameter(p, v)
## Every white-out goes through here, so softer flashes soften all of them.
func _set_flash(v: float) -> void: param("flash", v * (0.3 if App.settings.reduced_flash else 1.0))
func _set_burn(v: float) -> void: param("burn", v)
func _set_dark(v: float) -> void: param("dark", v)

## Seconds from the call until the blow lands, before the speed setting. Callers time the hit with this.
var dash := 0.07  ## how long the last lunge takes: further is longer, so nobody skips the middle of the floor
func contact(big: bool = false) -> float: return 0.15 * (1.3 if big or heavy else 1.0) + dash + (0.08 if has_pose("step") else 0.0)
## How far this one must go for the front of its blow to touch something standing at `x`.
func reach_to(x: float, gap: float = 60.0) -> float:
	var d := _pose("strike")
	if d.is_empty(): return 300.0
	var foot := Art.actor_info(key("strike"))
	var left: float = float(foot.foot) * d.w
	var front: float = left if facing < 0 else d.w - left  # measured in the painting, before any mirroring
	return clampf(absf(x - position.x) - front - gap, 90.0, 1000.0)
func has_pose(p: String) -> bool: return key(p) != key("idle")

## Coil on the back foot, cross the floor, hold the contact, swing through, walk back. `reach` is how far to go.
func attack(reach: float, big: bool = false) -> void:
	if dead: return
	var k := 1.3 if big or heavy else 1.0
	if App.t(1.0) == 0.0:
		flash(0.3)
		return
	dash = clampf(reach / 4800.0, 0.07, 0.18) * (1.15 if heavy else 1.0)
	if App.still():  # the same three paintings, on the spot
		dash = 0.07
		var q := _new()
		set_pose("windup")
		q.tween_interval(App.t(contact(big)))
		q.tween_callback(func(): set_pose("strike"))
		q.tween_interval(App.t(0.34))
		if has_pose("recover"):
			q.tween_callback(func(): set_pose("recover"))
			q.tween_interval(App.t(0.14))
		q.tween_callback(func(): set_pose("idle"))
		return
	var drawn := has_pose("windup")  # the painting carries the coil, so the rig bends less
	var t := _new()
	t.set_parallel(true)
	if drawn: set_pose("windup", true)
	t.tween_property(self, "root", Vector2(-facing * 34 * k, 4), App.t(0.12 * k)).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	t.tween_property(self, "lean_v", -facing * (12 if drawn else 34) * k, App.t(0.15 * k)).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	t.tween_property(self, "squash_v", 0.08 * k, App.t(0.15 * k))
	if has_pose("step"):
		# a running stride carries the first half of the ground, so nobody slides
		t.chain().tween_callback(func(): set_pose("step", true))
		t.chain().tween_property(self, "root", Vector2(facing * reach * 0.55, -26), App.t(0.08)).set_ease(Tween.EASE_OUT)
		t.tween_property(self, "lean_v", facing * 20, App.t(0.08))
	t.chain().tween_callback(func(): set_pose("strike", true))
	t.chain().tween_property(self, "root", Vector2(facing * reach, -10 if not heavy else 0), App.t(dash)).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.tween_property(self, "lean_v", facing * 40, App.t(dash))
	t.tween_property(self, "squash_v", -0.10, App.t(dash))
	t.tween_callback(func(): if not App.still(): _ghost(0.4, 0.2)).set_delay(App.t(dash * 0.5))
	t.chain().tween_interval(App.t(0.15))  # the blow is held long enough to be looked at
	if has_pose("recover"):
		t.chain().tween_callback(func(): set_pose("recover", true))
		t.chain().tween_property(self, "root", Vector2(facing * (reach + 26), 0), App.t(0.09)).set_ease(Tween.EASE_OUT)
		t.tween_property(self, "squash_v", 0.05, App.t(0.09))
		t.chain().tween_interval(App.t(0.05))
	else: t.chain().tween_property(self, "root", Vector2(facing * reach * 0.86, 0), App.t(0.07))
	# back in one hop, still in the shape of the blow, and only upright again when the feet are nearly home
	t.chain().tween_property(self, "root", Vector2(facing * reach * 0.3, -30 if not heavy else -8), App.t(0.15)).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	t.tween_property(self, "lean_v", -facing * 10, App.t(0.15))
	t.chain().tween_callback(func(): set_pose("idle", true))
	t.chain().tween_property(self, "root", Vector2.ZERO, App.t(0.14)).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	t.tween_property(self, "lean_v", 0.0, App.t(0.28)).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_property(self, "squash_v", 0.0, App.t(0.2)).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

## Feet planted: rear back, snap forward, let go, hold. `p` is the painting shown on release.
func cast(p: String = "strike", hold: float = 0.2) -> void:
	if dead or App.t(1.0) == 0.0: return
	var drawn := has_pose("windup")
	if not has_pose(p): p = "strike"
	var t := _new()
	t.set_parallel(true)
	if drawn: set_pose("windup", true)
	t.tween_property(self, "lean_v", -facing * (14 if drawn else 38), App.t(0.13)).set_ease(Tween.EASE_OUT)
	t.tween_property(self, "root", Vector2(-facing * 18, 0), App.t(0.13))
	t.tween_property(self, "squash_v", 0.07, App.t(0.13))
	t.chain().tween_callback(func(): set_pose(p, true))
	t.chain().tween_property(self, "lean_v", facing * 34, App.t(0.06)).set_ease(Tween.EASE_IN)
	t.tween_property(self, "root", Vector2(facing * 46, 0), App.t(0.06))
	t.tween_property(self, "squash_v", -0.09, App.t(0.06))
	t.chain().tween_property(self, "squash_v", 0.0, App.t(0.1))
	t.tween_property(self, "lean_v", facing * 12, App.t(hold))
	t.chain().tween_callback(func(): set_pose("idle", true))
	t.chain().tween_property(self, "root", Vector2.ZERO, App.t(0.2)).set_ease(Tween.EASE_OUT)
	t.tween_property(self, "lean_v", 0.0, App.t(0.3)).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

## Now and then, between turns, somebody shifts their weight.
var rest_t := randf_range(3.0, 8.0)
func _fidget(dt: float) -> void:
	if dead or (tw != null and tw.is_running()):
		rest_t = maxf(rest_t, 2.5)
		return
	rest_t -= dt
	if rest_t > 0: return
	rest_t = randf_range(4.5, 10.0)
	var side := facing * (1.0 if randf() < 0.6 else -1.0)
	var t := _new()
	t.set_parallel(true)
	t.tween_property(self, "lean_v", side * 15 * amp, 0.55).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	t.tween_property(self, "squash_v", 0.035, 0.3).set_trans(Tween.TRANS_SINE)
	t.chain().tween_property(self, "squash_v", -0.012, 0.35).set_trans(Tween.TRANS_SINE)
	t.chain().tween_property(self, "lean_v", 0.0, 0.8).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	t.tween_property(self, "squash_v", 0.0, 0.6)

## Boss arrivals. Each one owns the floor for half a second.
func arrive(how: String, delay: float) -> void:
	if App.still() or App.t(1.0) == 0: return
	modulate.a = 0
	var t := _new()
	t.tween_interval(delay)
	t.tween_callback(func(): modulate.a = 1.0)
	match how:
		"rise":
			root = Vector2(0, height * 0.75)
			t.tween_property(self, "root", Vector2(0, -26), 0.6).set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_OUT)
			t.parallel().tween_property(self, "lean_v", 0.0, 0.7).from(-60.0).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			t.tween_property(self, "root", Vector2.ZERO, 0.25).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		"sky", "stomp":
			root = Vector2(0, -height * 1.5)
			t.tween_property(self, "root", Vector2.ZERO, 0.26).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
			t.tween_property(self, "squash_v", 0.26, 0.05)
			t.tween_property(self, "squash_v", 0.0, 0.5).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
		"leap":
			root = Vector2(-facing * 760, -260)
			lean_v = facing * 80
			t.tween_property(self, "root", Vector2(facing * 60, 0), 0.32).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
			t.tween_property(self, "lean_v", 0.0, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			t.parallel().tween_property(self, "root", Vector2.ZERO, 0.3).set_ease(Tween.EASE_OUT)
		"unfold":
			mesh.scale.x = 0.0
			t.tween_method(func(v: float): pop_x = v, 0.02, 1.0, 0.6).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			t.parallel().tween_property(self, "tilt", 0.0, 0.6).from(-0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		"grow", "maw":
			pop = 0.05
			t.tween_property(self, "pop", 1.0, 0.6).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		_:
			t.tween_method(_set_dark if how == "dark" else _set_flash, 1.0, 0.0, 0.9)
			t.parallel().tween_property(self, "root", Vector2.ZERO, 0.7).from(Vector2(-facing * 90, 0)).set_ease(Tween.EASE_OUT)

func act_pose(p: String, hold: float = 0.42, col: Color = Color(0, 0, 0, 0)) -> void:
	if dead: return
	var t := _new()
	t.set_parallel(true)
	t.tween_property(self, "squash_v", 0.06, App.t(0.07))
	t.tween_property(self, "root", Vector2.ZERO, App.t(0.07))
	t.chain().tween_callback(func(): set_pose(p, true))
	t.chain().tween_property(self, "squash_v", -0.05, App.t(0.08)).set_ease(Tween.EASE_OUT)
	if col.a > 0:
		pulse_col = col
		t.tween_property(self, "pulse_col", Color(col.r, col.g, col.b, 0), App.t(hold + 0.35))
	t.chain().tween_property(self, "squash_v", 0.0, App.t(0.14)).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_property(self, "lean_v", 0.0, App.t(0.14))
	t.chain().tween_interval(App.t(hold))
	t.chain().tween_callback(func(): set_pose("idle", true))

## Enemies brace or swell without a dedicated painting: the rig does the acting.
func swell(col: Color, up: bool) -> void:
	if dead: return
	pulse_col = col
	var t := _new()
	t.set_parallel(true)
	t.tween_property(self, "squash_v", -0.12 if up else 0.13, App.t(0.13)).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	t.tween_property(self, "lean_v", -facing * (12 if up else 30), App.t(0.13))
	t.tween_property(self, "pulse_col", Color(col.r, col.g, col.b, 0), App.t(0.75))
	t.chain().tween_interval(App.t(0.1))
	t.chain().tween_property(self, "squash_v", 0.0, App.t(0.3)).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_property(self, "lean_v", 0.0, App.t(0.3)).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func flash(v: float = 0.85) -> void:
	create_tween().tween_method(_set_flash, v, 0.0, 0.16)

func hurt(n: int, blocked: bool = false) -> void:
	if dead: return
	flash(0.35 if blocked else 0.9)
	shake_amp = clampf(4.0 + n * 0.5, 4, 18)
	shake_t = 0.26
	var t := _new()
	t.set_parallel(true)
	var push := clampf(10 + n * 1.6, 10, 60) * (0.35 if blocked else 1.0) * (0.6 if heavy else 1.0)
	if not blocked and key("hurt") != key("idle") and pose != "fallen": set_pose("hurt", true)
	elif blocked and idle == "idle" and has_pose("guard") and facing < 0: set_pose("guard", true)
	elif pose == "strike": set_pose("idle")
	t.tween_property(self, "root", Vector2(-facing * push, 0), App.t(0.06)).set_ease(Tween.EASE_OUT)
	t.tween_property(self, "lean_v", -facing * push * 0.9, App.t(0.06))
	t.tween_property(self, "squash_v", 0.07, App.t(0.05))
	t.chain().tween_interval(App.t(0.12))
	t.chain().tween_property(self, "root", Vector2.ZERO, App.t(0.22)).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	t.tween_property(self, "lean_v", 0.0, App.t(0.3)).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_property(self, "squash_v", 0.0, App.t(0.2))
	t.tween_callback(func(): if pose == "hurt" or pose == "guard": set_pose("idle", true)).set_delay(App.t(0.1))

func die() -> void:
	if dead: return
	flash(1.0)
	var t := _new()
	t.set_parallel(true)
	t.tween_property(self, "root", Vector2(-facing * 34, 0), 0.12).set_ease(Tween.EASE_OUT)
	t.tween_property(self, "squash_v", 0.16, 0.5)
	t.tween_property(self, "lean_v", -facing * 70, 0.7).set_ease(Tween.EASE_IN)
	t.tween_method(_set_burn, 0.0, 1.0, maxf(0.35, App.t(0.95))).set_delay(App.t(0.1))
	dead = true

func fall() -> void:
	set_pose("fallen", true)
	var t := _new()
	t.set_parallel(true)
	t.tween_property(self, "root", Vector2.ZERO, 0.2)
	t.tween_property(self, "lean_v", 0.0, 0.2)
	t.tween_property(self, "squash_v", 0.0, 0.3).from(0.12)
	t.tween_method(_set_dark, 0.0, 0.55, 1.2)

func enter(delay: float = 0.0, from: float = 260.0) -> void:
	if App.still() or App.t(1.0) == 0: return
	modulate.a = 0
	root = Vector2(-facing * from, 0)
	lean_v = facing * 30
	var t := _new()
	t.tween_interval(delay)
	t.set_parallel(true)
	t.tween_property(self, "modulate:a", 1.0, 0.18).set_delay(delay)
	t.tween_property(self, "root", Vector2.ZERO, 0.42).set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_OUT).set_delay(delay)
	t.tween_property(self, "lean_v", 0.0, 0.6).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).set_delay(delay)
	t.tween_property(self, "squash_v", 0.0, 0.5).from(-0.08).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).set_delay(delay)

## Second form. Every boss leaves its first one differently: `how` is what the body does while the painting changes.
func transform_to(p: String, how: String = "") -> void:
	var swap := func():
		idle = p
		pose = ""
		set_pose("idle")
	amp = minf(amp * 1.35, 1.5)
	if how != "" and not App.still() and App.t(1.0) > 0.0:
		shake_amp = 10
		shake_t = 0.45
		var u := _new()
		u.set_speed_scale(1.0 / App.t(1.0))
		match how:
			"sink":  # goes under, and something else comes up
				u.tween_property(self, "root", Vector2(0, height * 1.15), 0.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
				u.tween_callback(swap)
				u.tween_interval(0.1)
				u.tween_property(self, "root", Vector2(0, -34), 0.5).set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_OUT)
				u.parallel().tween_property(self, "lean_v", 0.0, 0.7).from(-facing * 60.0).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
				u.tween_property(self, "root", Vector2.ZERO, 0.2).set_ease(Tween.EASE_IN)
			"fold":  # turns edge-on and opens again as the other side of the sheet
				for i in 3:
					u.tween_method(func(v: float): pop_x = v, 1.0, 0.04, 0.16 - i * 0.03).set_ease(Tween.EASE_IN)
					if i == 1: u.tween_callback(swap)
					u.tween_method(func(v: float): pop_x = v, 0.04, 1.0, 0.16 - i * 0.02).set_ease(Tween.EASE_OUT)
				u.tween_property(self, "squash_v", 0.0, 0.4).from(-0.16).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
			"close":  # shut in on itself, then burst open
				u.tween_method(func(v: float): pop = v, 1.0, 0.42, 0.55).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
				u.tween_callback(swap)
				u.tween_interval(0.16)
				u.tween_method(func(v: float): pop = v, 0.42, 1.0, 0.5).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
			"dark":  # only the outline is left, then not even that
				u.tween_method(_set_dark, 0.0, 1.0, 0.35)
				u.tween_property(self, "modulate:a", 0.0, 0.25)
				u.tween_callback(swap)
				u.tween_property(self, "root", Vector2.ZERO, 0.45).from(Vector2(facing * 150, 0)).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
				u.parallel().tween_property(self, "modulate:a", 1.0, 0.2)
				u.tween_method(_set_dark, 1.0, 0.0, 0.5)
			"flip":  # the world turns over, or he does
				var mid := Vector2(0, -height * 0.5)  # turns about his middle, not his feet
				var turn := func(v: float):
					tilt = v
					root = mid - mid.rotated(v) + Vector2(0, -70.0 * sin(clampf(-v / TAU, 0.0, 1.0) * PI))
				u.tween_method(turn, 0.0, -PI, 0.42).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
				u.tween_callback(swap)
				u.tween_method(turn, -PI, -TAU, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
				u.tween_callback(func(): root = Vector2.ZERO)
				u.tween_callback(func(): tilt = 0.0)
			"leap":  # out of the mirror from the other side
				u.tween_property(self, "root", Vector2(facing * 420, -120), 0.22).set_ease(Tween.EASE_IN)
				u.parallel().tween_property(self, "modulate:a", 0.0, 0.2)
				u.tween_callback(swap)
				u.tween_interval(0.22)
				u.tween_property(self, "modulate:a", 1.0, 0.05)
				u.tween_property(self, "root", Vector2(facing * 40, 0), 0.3).from(Vector2(-facing * 700, -240)).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
				u.tween_property(self, "root", Vector2.ZERO, 0.3).set_ease(Tween.EASE_OUT)
			"drop":  # falls out of the sky as something heavier
				u.tween_property(self, "root", Vector2(0, -height * 1.7), 0.36).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
				u.tween_callback(swap)
				u.tween_interval(0.25)
				u.tween_property(self, "root", Vector2.ZERO, 0.2).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
				u.tween_property(self, "squash_v", 0.28, 0.05)
				u.tween_property(self, "squash_v", 0.0, 0.5).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
			_:  # swells until the old shape gives way
				u.tween_method(func(v: float): pop = v, 1.0, 1.22, 0.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
				u.parallel().tween_method(_set_flash, 0.0, 1.0, 0.5)
				u.tween_callback(swap)
				u.tween_method(func(v: float): pop = v, 1.22, 1.0, 0.5).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
				u.parallel().tween_method(_set_flash, 1.0, 0.0, 0.3)
		return
	shake_amp = 16
	shake_t = 0.7
	var t := _new()
	t.set_parallel(true)
	t.tween_property(self, "squash_v", 0.2, App.t(0.42)).set_ease(Tween.EASE_IN)
	t.tween_method(_set_flash, 0.0, 1.0, App.t(0.42))
	t.chain().tween_callback(swap)
	t.chain().tween_property(self, "squash_v", -0.2, App.t(0.1)).set_ease(Tween.EASE_OUT)
	t.chain().tween_property(self, "squash_v", 0.0, App.t(0.4)).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	t.tween_method(_set_flash, 1.0, 0.0, App.t(0.35))

func select(c: Color) -> void: param("rim", c)
func top() -> Vector2: return position + Vector2(0, -bounds.y - hover)
func centre() -> Vector2: return position + root + Vector2(0, -bounds.y * 0.52 - hover)
func hit_rect() -> Rect2:
	var d: Dictionary = poses.get("idle", {"w": 200, "h": 300, "foot": 0.5})
	return Rect2(position + Vector2(-d.foot * d.w, -d.h - hover), Vector2(d.w, d.h + hover * 0.5))
