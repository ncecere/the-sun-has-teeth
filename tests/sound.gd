extends SceneTree
## The playback rules, listened to in real time on a silent driver: one piece at a time, few effects at once, small sounds give way. tools/test.sh sound
var s: Node
var fails := 0
var checks := 0
func ok(c: bool, m: String) -> void:
	checks += 1
	if not c:
		fails += 1
		print("  FAIL ", m)
func sounding() -> Array: return s.voices.filter(func(v): return v.playing and not v.has_meta("leaving"))
func pieces() -> int: return s.decks.filter(func(d): return d.playing).size()

func _initialize() -> void: _run()
func _run() -> void:
	await process_frame
	s = root.get_node("Sound")
	s.quiet = false
	for m in s.MIX: ok(s.MIX[m][2] == 0.0 or s.MIX[m][4] == 0.0, "%s plays two tunes at once" % m)
	var src := FileAccess.get_file_as_string("res://tools/build_audio.py")
	var re := RegEx.create_from_string("(?m)^ (\\w+)=dict\\(bpm=\\d+,root=(\\d+)")
	var homes := 0
	for r in re.search_all(src):
		homes += 1
		ok(int(r.get_string(2)) % 12 == s.HOME[r.get_string(1)], "home note of " + r.get_string(1))
	ok(homes == 7, "seven regions have a home note, found %d" % homes)
	for id in s.RANK: ok(ResourceLoader.exists("res://assets/runtime/audio/sfx/%s.ogg" % id), "no such sound: " + id)
	# from one region to another, twice in a hurry, and through silence
	s.music("salt", "road")
	await create_timer(1.0).timeout
	ok(pieces() == 1, "the first piece plays")
	for step in [["sun", "fight"], ["noon", "road"], ["", "hush"], ["marsh", "calm"]]:
		s.music(step[0], step[1])
		var most := 0
		for i in 12:
			await process_frame
			most = maxi(most, pieces())
		ok(most <= 1, "two pieces at once on the way to '%s'" % step[0])
	await create_timer(1.6).timeout
	ok(pieces() == 1 and s.track == "marsh" and s.decks[s.cur].playing and s.decks[s.cur].volume_db > -6, "the last one asked for is the one heard")
	# a storm: every sound in the game, two hundred times
	var ids: Array = s.RANK.keys().filter(func(k): return s.RANK[k] < 3) + ["strike", "block", "heavy", "hurt", "die", "feed", "hit_yew", "turn"]
	seed(4)
	var top := 0
	for i in 200:
		s.sfx(ids[randi() % ids.size()])
		var n := [0, 0, 0, 0]
		for v in sounding(): n[int(v.get_meta("rank"))] += 1
		for r in 4: ok(n[r] <= s.ROOM[r], "rank %d has %d sounds" % [r, n[r]])
		top = maxi(top, sounding().size())
		await create_timer(0.02).timeout
	ok(top >= 3 and top <= 5, "at most five sounds together, heard %d" % top)
	s.sfx("bite")
	ok(sounding().size() == 1, "the bite stands alone")
	ok(not s.admits("raise", 0, Time.get_ticks_msec()), "a card brushed under the bite stays silent")
	await create_timer(0.3).timeout
	s.sfx("win")
	var w: Array = sounding().filter(func(v): return int(v.get_meta("rank")) == 3)
	ok(w.size() == 1 and is_equal_approx(w[0].pitch_scale, pow(2.0, -3.0 / 12.0)), "the victory phrase is moved from D to the marsh's B")
	await create_timer(1.2).timeout
	ok(s.decks[s.cur].volume_db < -15, "and the music waits for it")
	await create_timer(2.4).timeout
	ok(s.decks[s.cur].volume_db > -6 and s.voices.all(func(v): return not v.has_meta("leaving") or v.playing), "then comes back")
	for p in s.voices + s.decks + s.airs:  # leave nothing playing behind
		p.stop()
		p.stream = null
	for d in [s.bank, s.takes, s.streams]: d.clear()
	s.quiet = true
	s.track = ""
	s.air = ""
	await create_timer(0.3).timeout
	print("PASS" if fails == 0 else "FAILED %d" % fails, " of ", checks)
	quit(0 if fails == 0 else 1)
