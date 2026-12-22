extends Node
## Music stems on one synchronized clock, a pool of effect voices and volume buses. Autoloaded as Sound.
const STEMS := ["drone", "pulse", "melody", "danger", "boss", "turn"]  ## "boss" is that boss's own figure, or the region's hunt or second tune, "turn" joins when it changes
## What the weather sounds like where no region is loaded.
const PLACE := {"title": "salt", "island": "salt"}
## Which stems are heard in each mood, in linear gain.
const MIX := {"calm": [1.0, 0.0, 0.75, 0.0, 0.0, 0.0], "road": [0.9, 0.4, 0.9, 0.0, 0.0, 0.0], "fight": [0.5, 0.8, 0.86, 0.0, 0.0, 0.0], "byway": [0.5, 0.8, 0.0, 0.0, 0.9, 0.0], "elite": [0.42, 0.84, 0.0, 0.6, 0.9, 0.0], "boss": [0.26, 0.78, 0.2, 0.26, 0.92, 0.0], "turned": [0.22, 0.7, 0.0, 0.4, 1.04, 0.56], "hush": [1.0, 0.0, 0.0, 0.0, 0.0, 0.0]}
const HEADROOM := -3.0  ## the fullest boss music plus weather stays under full scale, with room for a blow on top
var decks: Array[AudioStreamPlayer] = []
var cur := 0
var track := ""
var mood := "calm"
var gains := [0.0, 0.0, 0.0, 0.0, 0.0, 0.0]
var figure := ""
var voices: Array[AudioStreamPlayer] = []
var airs: Array[AudioStreamPlayer] = []  ## weather, on its own bus so its own slider moves it
var air := ""
var takes := {}
var was := {}
var last := {}
var duck := 0.0
var bank := {}
var streams := {}
var quiet := false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for b in ["Music", "Ambience", "Effects"]:
		if AudioServer.get_bus_index(b) < 0:
			AudioServer.add_bus()
			AudioServer.set_bus_name(AudioServer.bus_count - 1, b)
			AudioServer.set_bus_send(AudioServer.bus_count - 1, "Master")
	for i in 2:
		var p := AudioStreamPlayer.new()
		p.bus = "Music"
		p.volume_db = -60
		add_child(p)
		decks.append(p)
		var a := AudioStreamPlayer.new()
		a.bus = "Ambience"
		a.volume_db = -60
		add_child(a)
		airs.append(a)
	var lim := AudioEffectHardLimiter.new()
	lim.ceiling_db = -0.6
	AudioServer.add_bus_effect(0, lim)
	for i in 14:
		var v := AudioStreamPlayer.new()
		v.bus = "Effects"
		add_child(v)
		voices.append(v)
	quiet = DisplayServer.get_name() == "headless" or OS.get_cmdline_user_args().has("--shots")

func volumes() -> void:
	for p in [["Master", "master"], ["Music", "music"], ["Ambience", "ambience"], ["Effects", "sfx"]]:
		var i := AudioServer.get_bus_index(p[0])
		if i < 0: continue
		var v: float = App.settings[p[1]] / 100.0
		AudioServer.set_bus_volume_db(i, linear_to_db(maxf(0.0001, v * v)))
		if p[0] != "Master": AudioServer.set_bus_mute(i, v <= 0.0)

func _stream(path: String, loop: bool) -> AudioStream:
	if bank.has(path): return bank[path]
	var full := "res://assets/runtime/audio/%s.ogg" % path
	var s: AudioStream = load(full) if ResourceLoader.exists(full) else null
	if s is AudioStreamOggVorbis: s.loop = loop
	bank[path] = s
	return s

## The boss has changed, and so does what it walks to.
func turn_theme() -> void: mood = "turned"

func music(name: String, m: String = "calm", boss: String = "") -> void:
	mood = m
	weather(PLACE.get(name, name))
	if name == track and (boss == "" or boss == figure): return
	track = name
	figure = boss
	cur = 1 - cur
	var p := decks[cur]
	p.stop()
	if name == "" or quiet: return
	if name in ["title", "island"]: p.stream = _stream("music/" + name, true)
	else:
		var sid := name + boss
		if not streams.has(sid):
			var y := AudioStreamSynchronized.new()
			y.stream_count = 6
			for i in 6:
				if i == 4 and boss == "": continue
				y.set_sync_stream(i, _stream("music/%s_%s" % [name, boss if i == 4 else STEMS[i]], true))
				y.set_sync_stream_volume(i, -60)
			streams[sid] = y
		p.stream = streams[sid]
		for i in 6: gains[i] = MIX[mood][i]
	p.volume_db = -40
	p.play()

func weather(name: String) -> void:
	if name == air or quiet: return
	air = name
	airs.reverse()
	if name == "": return
	airs[0].stream = _stream("music/%s_ambience" % name, true)
	airs[0].volume_db = -40
	airs[0].play()

func _process(dt: float) -> void:
	for i in 2:
		airs[i].volume_db = move_toward(airs[i].volume_db, (HEADROOM - duck * 14.0 if air != "" and i == 0 else -60.0), dt * (40.0 if i == 0 else 20.0))
		if i == 1 and airs[i].playing and airs[i].volume_db < -50: airs[i].stop()
	duck = maxf(0, duck - dt * 1.6)
	for i in 2:
		var p := decks[i]
		var to := HEADROOM - duck * 22.0 if i == cur and track != "" else -60.0
		p.volume_db = move_toward(p.volume_db, to, dt * (60.0 if i == cur else 34.0))
		if i != cur and p.playing and p.volume_db < -50: p.stop()
	var s := decks[cur].stream
	if s is AudioStreamSynchronized:
		for i in 6:
			gains[i] = move_toward(gains[i], MIX[mood][i], dt * 0.7)
			s.set_sync_stream_volume(i, linear_to_db(maxf(0.001, gains[i])))

func sfx(id: String, pitch: float = 1.0, vol: float = 0.0) -> void:
	if quiet: return
	var now := Time.get_ticks_msec()
	if now - int(last.get(id, -1000)) < (45 if id != "hover" else 70): return
	last[id] = now
	var st := _take(id)
	if st == null: return
	for v in voices:
		if not v.playing:
			v.stream = st
			v.pitch_scale = pitch * randf_range(0.95, 1.05)
			v.volume_db = vol
			v.play()
			return
## Common effects have several takes. Never the same one twice running.
func _take(id: String) -> AudioStream:
	if not takes.has(id):
		takes[id] = [_stream("sfx/" + id, false)]
		for n in [2, 3]:
			var s := _stream("sfx/%s~%d" % [id, n], false)
			if s != null: takes[id].append(s)
	var l: Array = takes[id]
	if l.size() < 2: return l[0]
	was[id] = (int(was.get(id, 0)) + randi_range(1, l.size() - 1)) % l.size()
	return l[was[id]]
## The bite: music falls to a breath before the impact.
func hold_breath() -> void: duck = 1.0
