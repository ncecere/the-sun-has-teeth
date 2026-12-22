extends Node
## Music stems on one synchronized clock, a pool of effect voices and volume buses. Autoloaded as Sound.
const STEMS := ["drone", "pulse", "melody", "danger", "boss", "turn"]  ## "boss" is that boss's own figure, or the region's hunt or second tune, "turn" joins when it changes
## What the weather sounds like where no region is loaded.
const PLACE := {"title": "salt", "island": "salt"}
## Which stems are heard in each mood, in linear gain. One tune at a time: "melody" and "boss" are never open together.
const MIX := {"calm": [1.0, 0.0, 0.75, 0.0, 0.0, 0.0], "road": [0.8, 0.4, 0.85, 0.0, 0.0, 0.0], "fight": [0.45, 0.75, 0.86, 0.0, 0.0, 0.0], "byway": [0.45, 0.75, 0.0, 0.0, 0.88, 0.0], "elite": [0.36, 0.8, 0.0, 0.3, 0.92, 0.0], "boss": [0.34, 0.7, 0.0, 0.0, 1.0, 0.0], "turned": [0.3, 0.4, 0.0, 0.0, 1.0, 0.55], "hush": [1.0, 0.0, 0.0, 0.0, 0.0, 0.0]}
const HEADROOM := -3.0  ## the fullest boss music plus weather stays under full scale, with room for a blow on top
const FIGHTS := ["fight", "byway", "elite", "boss", "turned"]  ## the weather steps back here
## Who gives way to whom. 0 touch: one at a time, silent under a blow. 1 small things: two at a time. 2 blows: two at a time. 3 the great moments: alone, everything smaller fades.
const RANK := {"hover": 0, "raise": 0, "back": 0, "page": 0, "click": 0, "draw": 0, "shuffle": 0, "orbit": 0, "expire": 1, "play": 1, "throw": 1, "guard": 1, "heal": 1, "ready": 1, "star": 1, "briar": 1, "burn": 1, "gold": 1, "confirm": 1, "error": 1, "travel": 1, "fire": 1, "unlock": 1, "relic": 1, "power": 1, "tooth": 1, "bite": 3, "stolen": 3, "boss": 3, "phase": 3, "win": 3, "win_boss": 3, "lose": 3}
const ROOM := [1, 2, 2, 1]
## Each region's home note, so that a phrase with notes in it lands in the key of the music. The phrases are written on D.
const HOME := {"salt": 2, "market": 4, "orchard": 0, "marsh": 11, "noon": 9, "under": 7, "sun": 5}
const SUNG := {"win": 2.4, "win_boss": 3.6}  ## and how long the music waits for them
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
var rest := 0.0  ## seconds the music stays down
var waiting := false  ## the next piece is chosen and lets the last one finish
var struck := [-1000, -1000, -1000, -1000]  ## when each rank last sounded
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
	for i in 8:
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
	if decks[cur].playing: cur = 1 - cur
	decks[cur].stop()
	waiting = false
	var p := decks[cur]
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
	waiting = true

func weather(name: String) -> void:
	if name == air or quiet: return
	air = name
	airs.reverse()
	if name == "": return
	airs[0].stream = _stream("music/%s_ambience" % name, true)
	airs[0].volume_db = -40
	airs[0].play()

func _process(dt: float) -> void:
	if waiting and not decks[1 - cur].playing:  # two pieces in two keys never sound together
		waiting = false
		decks[cur].play()
	for i in 2:
		airs[i].volume_db = move_toward(airs[i].volume_db, (HEADROOM - duck * 14.0 - (6.0 if mood in FIGHTS else 0.0) if air != "" and i == 0 else -60.0), dt * (40.0 if i == 0 else 20.0))
		if i == 1 and airs[i].playing and airs[i].volume_db < -50: airs[i].stop()
	rest = maxf(0.0, rest - dt)
	if rest <= 0.0: duck = maxf(0, duck - dt * 1.6)
	for i in 2:
		var p := decks[i]
		var to := HEADROOM - duck * 22.0 if i == cur and track != "" else -60.0
		p.volume_db = move_toward(p.volume_db, to, dt * (60.0 if i == cur else 70.0))
		if i != cur and p.playing and p.volume_db < -45: p.stop()
	var s := decks[cur].stream
	if s is AudioStreamSynchronized:
		for i in 6:
			gains[i] = move_toward(gains[i], MIX[mood][i], dt * 0.7)
			s.set_sync_stream_volume(i, linear_to_db(maxf(0.001, gains[i])))

## Strikes and the like are rank 2 unless listed.
static func rank(id: String) -> int: return RANK.get(id, 2)

func sfx(id: String, pitch: float = 1.0, vol: float = 0.0) -> void:
	if quiet: return
	var now := Time.get_ticks_msec()
	var r := rank(id)
	if not admits(id, r, now): return
	last[id] = now
	struck[r] = now
	var st := _take(id)
	if st == null: return
	var mine: Array[AudioStreamPlayer] = []
	for v in voices:
		if not v.playing or v.has_meta("leaving"): continue
		if r == 3: _leave(v)
		elif int(v.get_meta("rank")) == r: mine.append(v)
	mine.sort_custom(func(a, b): return int(a.get_meta("at")) < int(b.get_meta("at")))
	while mine.size() >= int(ROOM[r]): _leave(mine.pop_front())
	for v in voices:
		if v.playing: continue
		v.stream = st
		v.pitch_scale = _key() if SUNG.has(id) else pitch * randf_range(0.96, 1.04)
		v.volume_db = vol - (5.0 if r == 1 and now - maxi(struck[2], struck[3]) < 160 else 0.0)
		v.set_meta("rank", r)
		v.set_meta("at", now)
		v.play()
		break
	if r == 3: duck = maxf(duck, 0.4)
	elif r == 2: duck = maxf(duck, 0.12)
	if SUNG.has(id):
		duck = 0.8
		rest = SUNG[id]

## Whether a sound is worth making at this moment.
func admits(id: String, r: int, now: int) -> bool:
	if now - int(last.get(id, -1000)) < (60 if r > 0 else 90): return false
	if id == "hover" and now - struck[0] < 120: return false
	return r > 0 or now - maxi(struck[2], struck[3]) > 140

## Makes room without a click.
func _leave(v: AudioStreamPlayer) -> void:
	v.set_meta("leaving", true)
	var tw := v.create_tween()
	tw.tween_property(v, "volume_db", -50.0, 0.09)
	tw.tween_callback(func():
		v.stop()
		v.remove_meta("leaving"))

func _key() -> float: return pow(2.0, (posmod(int(HOME.get(track, 2)) - 2 + 6, 12) - 6) / 12.0)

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
