extends SceneTree
## godot --headless --path . -s tests/suite.gd -- <group>   groups: golden text cards rules run save charts
var fails := 0
var checks := 0
func ok(c: bool, m: String) -> void:
	checks += 1
	if not c:
		fails += 1
		print("  FAIL ", m)
func eq(a, b, m: String) -> void: ok(a == b, "%s: expected %s, got %s" % [m, b, a])

func _initialize() -> void:
	DB.load_all()
	var g := OS.get_cmdline_user_args()
	for name in (g if g.size() > 0 else PackedStringArray(["golden", "text", "cards", "rules", "run", "save", "charts", "voyages"])):
		var before := checks
		call("t_" + name)
		print("%s: %d checks" % [name, checks - before])
	print("PASS" if fails == 0 else "FAILED %d" % fails, " of ", checks)
	quit(0 if fails == 0 else 1)

func fx(o: Dictionary) -> Combat:
	var deck := []
	var ids: Array = o.get("cards", ["sounding", "salt_wall", "milk_tooth", "rook_post", "brace", "riptide", "sounding", "salt_wall"])
	for i in ids.size(): deck.append({"iid": i, "id": ids[i], "up": o.get("up", 0)})
	var b := {"streams": {"deck": o.get("seed", 7)}, "hero": "breakwater", "hp": 72, "max_hp": 72, "hunger": 0, "deck": deck, "relics": [], "foes": [{"id": "tithe_crab", "hp": 38}], "hand": range(mini(5, ids.size()))}
	b.merge(o, true)
	b.deck = deck
	return Combat.start(b)
## The defeat page may only name a theft that would really have helped.
func _advice() -> void:
	var ten := ["sounding", "sounding", "sounding", "sounding", "sounding", "sounding", "sounding", "sounding", "sounding", "sounding"]
	var c := fx({"foes": [{"id": "knife_monger", "hp": 39, "row": 2}], "hp": 10, "cards": ten})
	var best := 0
	for o in 2: best = maxi(best, int(c.preview({"t": "feed", "iid": h(c, "sounding"), "eid": 0, "ord": o}).left))
	c.do({"t": "end"})
	eq([c.s.over, int(c.s.st.missed)], ["loss", best], "advice about a lost turn is what the theft would have left")
	c = fx({"foes": [{"id": "splinter_ray", "hp": 33}], "hp": 30, "cards": ten})
	var with: int = c.preview({"t": "feed", "iid": h(c, "sounding"), "eid": 0, "ord": 0}).left
	c.do({"t": "end"})
	eq(int(c.s.st.missed), with - c.s.hp, "and the same for a turn that only hurt")
func h(c: Combat, id: String) -> String:
	for i in c.s.hand:
		if c.s.cards[i].id == id: return i
	return ""
## The first Fang an enemy shows in this row of its pattern.
func _fang(id: String, row: int = 0) -> int:
	for t in DB.enemies[id].patterns[0][row]: if t.k == "F": return t.n
	return 0
## All of them.
## Noon adds to the first hit only, and the card says exactly that.
func _light() -> void:
	for card in DB.card_list:
		if card.pool != "astronomer" and card.pool != "shared" or card.get("junk", false): continue
		var c := fx({"hero": "astronomer", "foes": [{"id": "tithe_crab", "hp": 300}, {"id": "tithe_crab", "hp": 300}], "hp": 60, "spark": 9, "cards": [card.id, "salt_wall", "salt_wall", "salt_wall", "salt_wall", "salt_wall"]})
		c.s.orbit = 1
		var text := Describe.card(card, 0, c, h(c, card.id))
		var first: Dictionary = card.fx[0]
		if first.op != "deal" or first.has("if"): continue
		var more: bool = int(first.get("hits", 1)) > 1 or first.get("all", false) or first.has("hits_src") or first.has("hif")
		ok(text.contains("First hit") == more, "%s at Noon: %s" % [card.id, text])
		if not more or first.has("src") or first.has("bif"): continue
		c.do({"t": "play", "iid": h(c, card.id), "target": 0 if card.target == "enemy" else -1})
		var got := c.ev.filter(func(e): return e.k == "dmg").map(func(e): return int(e.n) + int(e.get("blocked", 0)))
		eq(got.slice(0, 2), [int(first.n[0]) + 2, int(first.n[0])].slice(0, got.size()), "%s at Noon lands as it says" % card.id)
	for up in 2:  # a second hit that depends on a Memory gets no light of its own, and must not promise any
		var c := fx({"hero": "astronomer", "foes": [{"id": "tithe_crab", "hp": 300}], "hp": 60, "spark": 9, "up": up, "cards": ["parallax", "salt_wall", "salt_wall", "salt_wall", "salt_wall"]})
		c.s.orbit = 1
		c.s.mem_turn = 1
		var text := Describe.card(DB.cards.parallax, up, c, h(c, "parallax"))
		var n: int = DB.cards.parallax.fx[0].n[up]
		ok(text.contains("%d+2" % n) and text.contains("deal %d again" % n), "Parallax at Noon: " + text)
		play(c, "parallax")
		eq(c.ev.filter(func(e): return e.k == "dmg").map(func(e): return int(e.n) + int(e.get("blocked", 0))), [n + 2, n], "and lands so")

## What the Feed question counts when it warns about the last Fangs.
func _last_fangs() -> void:
	var c := fx({"cards": ["sounding", "salt_wall", "salt_wall", "salt_wall", "salt_wall", "salt_wall"]})
	eq(Bot.attacks_left(c), 1, "one Fang left")
	c.s.cards[c.s.hand[1]].id = "sounding"
	c.s.cards[c.s.hand[1]]["temp"] = true
	eq(Bot.attacks_left(c), 1, "a card that will not last is not counted")
	for d in DB.card_list: if d.get("junk", false):
		c.s.cards[c.s.hand[1]] = {"iid": c.s.hand[1], "id": d.id, "up": 0}
		ok(not Bot.is_attack(c, c.s.hand[1]) and Bot.attacks_left(c) == 1, d.name + " is not one of your Fangs")

func _fangs(id: String, row: int = 0) -> int:
	return DB.enemies[id].patterns[0][row].reduce(func(n, t): return n + (t.n if t.k == "F" else 0), 0)
func play(c: Combat, id: String, t: int = 0) -> void:
	var e := c.do({"t": "play", "iid": h(c, id), "target": t if c.def(h(c, id)).target == "enemy" else -1})
	ok(e == "", "play %s: %s" % [id, e])

func t_golden() -> void:
	# The trailer's opening must stay legal play, to the number.
	var tp: Dictionary = DB.read_json("res://tests/fixtures/trailer.json")
	var tc := Contracts.build(tp)
	ok(tc.s.hp == 4 and tc.s.hunger < 2 and tc.s.foes[0].tiles[0].n == 19 and tc.forecast_loss() >= 4, "trailer: 4 HP, 19 coming, lethal")
	for i in tp.solution.size():
		ok(tc.do(tp.solution[i]) == "", "trailer step %d" % i)
		if i == 0: ok(tc.s.pending != null and tc.s.pending.n == 14, "trailer: a 14-damage Memory")
	ok(tc.s.over == "win" and tc.s.hp == 4, "trailer ends in a win at 4 HP")
	var r := Run.create({"hero": "breakwater", "seed": "tutorial", "tutorial": true})
	eq(r.s.map[0].foes, ["tithe_crab"], "tutorial opens on the crab")
	eq(r.do({"t": "travel", "node": 0}), "", "travel")
	var c := r.fight
	eq(c.s.hand.map(func(i): return c.s.cards[i].id), ["sounding", "salt_wall", "milk_tooth", "brace", "riptide"], "opening hand")
	eq([c.s.foes[0].tiles[0].k, c.s.foes[0].tiles[0].n, c.s.foes[0].tiles[1].k, c.s.foes[0].tiles[1].n], ["F", 8, "S", 4], "opening intent")
	eq(c.do({"t": "feed", "iid": h(c, "sounding"), "eid": 0, "ord": 0}), "", "feed")
	eq([c.s.hunger, c.s.spark], [1, 3], "after feed")
	play(c, "brace")
	eq([c.s.guard, c.s.surge], [6, 2], "brace")
	play(c, "riptide")
	eq(c.s.foes[0].hp, 20, "riptide hits for 18")
	c.do({"t": "end"})
	eq([c.s.foes[0].guard, c.s.foes[0].tiles[0].n, c.s.foes[0].tiles[1].n], [4, 5, 6], "turn two intents")
	eq(c.s.hand.map(func(i): return c.s.cards[i].id), ["sounding", "salt_wall", "tow_line", "rook_post", "oilskin"], "second hand")
	c.do({"t": "mem", "target": 0})
	eq([c.s.foes[0].guard, c.s.foes[0].hp], [0, 16], "stolen hit")
	play(c, "sounding"); play(c, "tow_line"); play(c, "salt_wall")
	c.do({"t": "end"})
	eq([c.s.foes[0].hp, c.s.hp], [5, 66], "end of the taught route")
	# A perfect block: the whole opening hit lands on Guard, and only the overflow is left behind
	var pr := Run.create({"hero": "breakwater", "seed": "tutorial", "tutorial": true})
	pr.do({"t": "travel", "node": 0})
	var p := pr.fight
	var full: int = p.s.hp
	play(p, "salt_wall"); play(p, "brace")
	ok(p.s.guard >= 8 and p.forecast_loss() == 0, "the forecast calls the block perfect")
	p.do({"t": "end"})
	eq([p.s.hp, p.s.turn], [full, 2], "a perfect block costs nothing")
	# Hunger death through Guard
	var d := fx({"hunger": 2, "hp": 5, "start_guard": 40})
	var before := JSON.stringify(d.s)
	d.preview({"t": "feed", "iid": h(d, "sounding"), "eid": 0, "ord": 0})
	eq(JSON.stringify(d.s), before, "previewing a lethal feed changes nothing")
	d.do({"t": "feed", "iid": h(d, "sounding"), "eid": 0, "ord": 0})
	eq([d.s.over, d.s.hp], ["loss", 0], "third feed kills through 40 Guard")
	var e := fx({"hunger": 2, "hp": 6, "start_guard": 40})
	e.do({"t": "feed", "iid": h(e, "sounding"), "eid": 0, "ord": 0})
	eq([e.s.over, e.s.hp, e.s.hunger, e.s.pending], ["", 1, 0, {"k": "F", "n": 8, "from": "tithe_crab"}], "at 6 HP the same choice survives")
	# Vesper sequence
	var v := fx({"hero": "astronomer", "cards": ["ephemeris", "moon_hook", "sounding", "salt_wall", "salt_wall", "sounding", "rook_post", "salt_wall"], "hand": [0, 1, 2]})
	play(v, "ephemeris")
	eq([v.s.guard, v.s.orbit], [2, 2], "Ephemeris from Dawn enters Dark")
	var sp: int = v.s.spark
	play(v, "moon_hook")
	eq([v.s.spark, v.s.orbit], [sp, 0], "Moon Hook refunds and enters Dawn")
	play(v, "sounding")
	eq([v.s.guard, v.s.orbit], [4, 1], "Dawn again, ending in Noon")

func t_text() -> void:
	_sounds()
	_pictures()
	var kit: Array = DB.ints(JSON.parse_string(FileAccess.get_file_as_string("res://assets/source/kit/data/cards.json"))) if FileAccess.file_exists("res://assets/source/kit/data/cards.json") else []
	var bad := 0
	for k in kit:
		for u in 2:
			var got := Describe.card(DB.cards[k.id], u)
			var want: String = k.upgrade if u else k.base
			if got != want:
				bad += 1
				print("  ", k.id, "\n    kit ", want, "\n    got ", got)
	print("  kit wording differs on ", bad, " of ", kit.size() * 2)
	for c in DB.card_list:
		for u in 2:
			var t := Describe.card(c, u)
			for word in {"Briar": "gardener", "Facet": "mirror", "Ivory": "puller", "Surge": "breakwater", "Orbit": "astronomer"}: if t.contains(word) and not c.get("token", false): ok(c.pool in [{"Briar": "gardener", "Facet": "mirror", "Ivory": "puller", "Surge": "breakwater", "Orbit": "astronomer"}[word], "shared"], "%s speaks of %s: %s" % [c.id, word, t])
			ok(t != "" and not t.contains("{") and not t.contains("?"), c.id + " text: " + t)
			ok(t.split(" ").size() <= 30, "%s is long (%d words): %s" % [c.id, t.split(" ").size(), t])
		if not c.get("token", false): ok(Describe.card(c, 0) != Describe.card(c, 1) or c.cost[0] != c.cost[1], c.id + " upgrade changes nothing")

## Nothing a player can hold is missing its picture.
func _pictures() -> void:
	for c in DB.card_list: if not c.get("junk", false): ok(ResourceLoader.exists("res://assets/runtime/cards/%s.webp" % c.id), "picture for card " + c.id)
	for r in DB.relic_list: ok(ResourceLoader.exists("res://assets/runtime/relics/%s.webp" % r.id), "picture for relic " + r.id)
	for e in DB.enemy_list: for p in ["", "_windup", "_strike"]: ok(ResourceLoader.exists("res://assets/runtime/actors/%s%s.webp" % [e.id, p]), "painting %s%s" % [e.id, p])
	for e in DB.event_list: ok(not e.options.any(func(o): return o.label.contains("{")), e.id + " labels are filled in")

## Every sound the game asks for by name is one that exists.
func _sounds() -> void:
	var re := RegEx.create_from_string("sfx\\(\"([a-z_]+)\"")
	var dirs := ["res://game"]
	while not dirs.is_empty():
		var d: String = dirs.pop_back()
		for x in DirAccess.get_directories_at(d): dirs.append(d + "/" + x)
		for x in DirAccess.get_files_at(d):
			if not x.ends_with(".gd"): continue
			for m in re.search_all(FileAccess.get_file_as_string(d + "/" + x)): ok(ResourceLoader.exists("res://assets/runtime/audio/sfx/%s.ogg" % m.get_string(1)), "sound '%s' in %s" % [m.get_string(1), x])
	for id in DB.enemies:
		var e: Dictionary = DB.enemies[id]
		if e.kind in ["boss", "final"]: ok(ResourceLoader.exists("res://assets/runtime/audio/music/%s_%s.ogg" % [e.region, id]), "music for " + id)

func t_cards() -> void:
	# every card at both levels, against one and two foes, from rich and poor states; nothing may stall or leave its zone
	for card in DB.card_list:
		for u in 2:
			for foes in [[{"id": "tithe_crab", "hp": 300}], [{"id": "tithe_crab", "hp": 300, "briar": 3, "guard": 5}, {"id": "net_widow", "hp": 300, "row": 1}]]:
				for rich in 2:
					var hero: String = card.pool if DB.HEROES.has(card.pool) else "breakwater"
					var o := {"hero": hero, "up": u, "cards": [card.id, "sounding", "salt_wall", "rook_post", "sounding", "salt_wall", "salt_wall", "sounding"], "foes": foes.duplicate(true), "spark": 9, "hand": [0, 1, 2]}
					if rich: o.merge({"surge": 3, "facet": 3, "ivory": 3, "hunger": 1, "start_guard": 9, "ready": {"k": "F", "n": 8}, "orbit": 1})
					var c := fx(o)
					var total: int = c.s.cards.size()
					var e := c.do({"t": "play", "iid": "0", "target": 0 if card.target == "enemy" else -1})
					ok(e == "", "%s+%d: %s" % [card.id, u, e])
					var guard_n := 0
					while c.s.pick != null and guard_n < 5:
						c.do({"t": "pick", "ids": c.s.pick.from.slice(0, c.s.pick.n)})
						guard_n += 1
					ok(c.s.pick == null and c.s.frame == null, card.id + " resolves")
					_conserve(c, card.id)
					if card.get("burn", false) and not card.get("token", false) and c.s.over == "": ok(c.s.spent.has("0") or not c.s.cards.has("0"), card.id + " burns")
					c.do({"t": "end"})
					ok(c.s.over != "" or c.s.turn == 2, card.id + " turn passes")
					_conserve(c, card.id + " next turn")

func _conserve(c: Combat, m: String) -> void:
	var seen := {}
	for z in ["draw", "hand", "disc", "spent", "fed"]:
		for i in c.s[z]:
			ok(not seen.has(i), "%s: %s in two zones" % [m, i])
			seen[i] = 1
	if c.s.frame == null: eq(seen.size(), c.s.cards.size(), m + ": every card is in one zone")
	ok(c.s.spark >= 0 and c.s.spark <= 9 and c.s.guard >= 0 and c.s.guard <= 99 and c.s.hand.size() <= 8 and c.s.hunger in [0, 1, 2], m + ": bounds")

func t_rules() -> void:
	var c := fx({"foes": [{"id": "salt_giant", "hp": 50, "row": 2}, {"id": "the_city_that_swims", "hp": 126, "row": 2}]})
	eq(c.feed_error(h(c, "salt_wall"), 0, 0) != "", true, "wrong suit rejected")
	eq(c.feed_error(h(c, "sounding"), 1, 1).begins_with("Stitched"), true, "locked move rejected with a reason")
	var before := JSON.stringify(c.s)
	c.do({"t": "feed", "iid": h(c, "sounding"), "eid": 1, "ord": 1})
	c.do({"t": "play", "iid": "99", "target": 0})
	eq(JSON.stringify(c.s), before, "rejected commands change nothing")
	eq(c.do({"t": "end", "rev": 44}), "Out of date.", "stale revision rejected")
	c.do({"t": "feed", "iid": h(c, "sounding"), "eid": 1, "ord": 0})
	eq(c.s.pending, {"k": "F", "n": 14, "from": "the_city_that_swims"}, "Fang Memory capped at 14, and it remembers its owner")
	ok(c.feed_error(h(c, "milk_tooth"), 0, 0) != "", "one feed a turn")
	# donor death keeps the Memory
	c = fx({"foes": [{"id": "tithe_crab", "hp": 5}, {"id": "net_widow", "hp": 32}], "hand": [0, 1, 2, 5]})
	c.do({"t": "feed", "iid": h(c, "sounding"), "eid": 0, "ord": 0})
	play(c, "milk_tooth"); play(c, "riptide")
	eq(c.s.foes[0].hp, 0, "donor falls")
	c.do({"t": "end"})
	eq(c.s.ready, {"k": "F", "n": 8, "from": "tithe_crab"}, "Memory survives its donor")
	c.do({"t": "end"})
	eq([c.s.ready, c.s.st.mem_wasted], [null, 1], "unused Memory expires")
	# four card floor
	c = fx({"cards": ["sounding", "salt_wall", "salt_wall", "rook_post"]})
	ok(c.feed_error("0", 0, 0) != "", "feed floor of four")
	# full hand, multi-hit, area order, no corpse hits
	c = fx({"cards": ["rook_post", "sounding", "sounding", "sounding", "sounding", "sounding", "sounding", "sounding", "sounding", "sounding"], "hand": range(8)})
	c.do({"t": "play", "iid": "0", "target": -1})
	eq(c.s.hand.size(), 8, "hand cap")
	c = fx({"hero": "mirror", "cards": ["hairline", "sounding", "sounding", "sounding", "sounding"], "foes": [{"id": "tithe_crab", "hp": 3}]})
	play(c, "hairline")
	eq([c.s.over, c.s.st.dealt], ["win", 3], "second hit never lands on a corpse")
	# hardship: simultaneous lethal is defeat
	c = fx({"cards": ["hard_bargain", "sounding", "sounding", "sounding", "sounding"], "hp": 2, "foes": [{"id": "tithe_crab", "hp": 5}]})
	play(c, "hard_bargain")
	eq(c.s.over, "loss", "simultaneous lethal is defeat")
	# struggle
	c = fx({"cards": ["loose_change"], "hand": [0]})
	c.do({"t": "play", "iid": "0", "target": -1})
	eq(c.do({"t": "struggle", "target": 0}), "", "struggle with no cards left")
	ok(c.do({"t": "struggle", "target": 0}) != "", "struggle once a turn")
	# briar: hothouse makes two packets and one decay
	c = fx({"hero": "gardener", "foes": [{"id": "salt_giant", "hp": 50, "briar": 4}]})
	c.s.hothouse = 1
	c.do({"t": "end"})
	eq([c.s.foes[0].hp, c.s.foes[0].briar], [42, 2], "hothouse: two packets, one fade")
	c = fx({"hero": "gardener", "foes": [{"id": "salt_giant", "hp": 50, "briar": 6, "guard": 4}]})
	c.do({"t": "end"})
	eq(c.s.foes[0].hp, 48, "Briar has to get through Guard")
	# replay surcharge stops loops
	c = fx({"cards": ["chew_the_rope", "chew_the_rope", "sounding", "sounding", "sounding", "sounding"], "hand": range(6), "ready": {"k": "S", "n": 5}, "foes": [{"id": "salt_giant", "hp": 5000}]})
	var n := 0
	while n < 100:
		var done := true
		for i in c.s.hand:
			if c.def(i).id == "chew_the_rope" and c.cost(i) <= c.s.spark:
				c.do({"t": "play", "iid": i, "target": 0}); done = false; n += 1
				break
		if done: break
	ok(n < 10, "zero cost draw loop is bounded, played %d" % n)
	# Orrin's passive, Sela's shards, Maren's ivory
	c = fx({"hero": "mirror", "cards": ["sounding", "salt_wall", "salt_wall", "sounding", "sounding", "sounding"]})
	play(c, "sounding"); play(c, "salt_wall")
	eq(c.s.facet, 1, "facet from a mixed pair")
	c.do({"t": "end"})
	eq([c.s.facet, c.s.hp], [0, 72], "facet spent for 3 Guard, 8 hit fully blocked")
	c = fx({"hero": "puller", "hunger": 1})
	c.do({"t": "feed", "iid": h(c, "sounding"), "eid": 0, "ord": 0})
	eq(c.s.ivory, 2, "Ivory per lit tooth")
	# boss rules
	c = fx({"foes": [{"id": "the_dry_fleet", "hp": 118, "row": 1}], "start_guard": 12, "turn": 3})
	c.do({"t": "end"})
	eq(c.s.hp, 72 - 0, "broadside canceled, 9 hits 12 Guard")
	c = fx({"foes": [{"id": "the_noon_regent", "hp": 227}], "turn": 2})
	eq([c.s.tax, c.cost(h(c, "sounding")), c.cost(h(c, "salt_wall"))], ["F", 2, 1], "sun tax")
	c = fx({"foes": [{"id": "upside_down_king", "hp": 220}], "turn": 2})
	ok(c.feed_error(h(c, "salt_wall"), 0, 0) == "" and c.feed_error(h(c, "sounding"), 0, 0) != "", "inverted court swaps Fang and Shell")
	c = fx({"foes": [{"id": "the_city_that_swims", "hp": 60, "max": 126}]})
	c.do({"t": "end"})
	eq([c.s.foes[0].phase, c.s.foes[0].tiles[0].n], [1, 12], "phase two begins from its first row")
	c = fx({"foes": [{"id": "the_glasshouse_wolf", "hp": 160}]})
	play(c, "sounding")
	c.do({"t": "end"})
	eq(c.s.foes[0].guard, 12, "wolf reflects Fang and shells up")
	c = fx({"foes": [{"id": "ninefold_lion", "hp": 105, "max": 133, "row": 3}], "hand": [0, 1, 2, 5]})
	play(c, "riptide")
	c.do({"t": "end"})
	eq([c.s.foes[0].tiles[0].n, c.s.foes[0].flag.has("mane")], [DB.enemies.ninefold_lion.patterns[0][0][0].n + 3, false], "a torn mane adds 3 to the next first Fang only")
	# small meals, keepsakes and Stars
	c = fx({"cards": ["loose_change", "sounding", "sounding", "salt_wall", "salt_wall", "sounding"], "foes": [{"id": "kelp_hound", "hp": 36, "row": 2}]})
	eq(c.to_memory("F", 11, "0").n, 6, "a free card keeps half, rounded up")
	eq(c.to_memory("T", 9).n, 3, "Star Memory stops at 3")
	c.s.ready = c.to_memory("F", 9, "", "kelp_hound")
	c.do({"t": "mem", "target": 0})
	eq(c.s.foes[0].hp, 36 - 9 - 3, "a stolen bite carries the hound's keepsake")
	c.s.ready = {"k": "T", "n": 2}
	var hs: int = c.s.hand.size()
	var sp: int = c.s.spark
	c.do({"t": "mem", "target": -1})
	eq([c.s.spark - sp, c.s.hand.size() >= hs], [1, true], "a Star draws and gives one Spark")
	# every small enemy's habit
	c = fx({"foes": [{"id": "net_widow", "hp": 32, "row": 1}]})
	c.do({"t": "feed", "iid": h(c, "sounding"), "eid": 0, "ord": 0})
	eq([c.s.fed.size(), c.s.disc.size()], [0, 1], "catch and release")
	c = fx({"foes": [{"id": "toll_gull", "hp": 35}]})
	c.do({"t": "feed", "iid": h(c, "sounding"), "eid": 0, "ord": 0})
	eq(c.s.foes[0].power, 1, "toll")
	c = fx({"foes": [{"id": "blot_toad", "hp": 50, "row": 1}]})
	c.do({"t": "feed", "iid": h(c, "sounding"), "eid": 0, "ord": 0})
	eq(c.def(c.s.disc[0]).id, "brine", "blotted")
	# the habits only this game could have
	c = fx({"foes": [{"id": "ink_bailiff", "hp": 41}], "cards": ["sounding", "salt_wall", "milk_tooth", "rook_post", "brace", "riptide", "sounding", "salt_wall", "sounding", "sounding", "sounding", "sounding"]})
	c.do({"t": "end"})
	eq(c.s.hand.size(), 7, "a witness is paid two cards")
	c = fx({"foes": [{"id": "barrel_saint", "hp": 48}]})
	c.do({"t": "end"})
	eq(c.s.hp, 72 - (_fang("barrel_saint") - DB.enemies.barrel_saint.trait.n), "a full barrel swings softly")
	c = fx({"foes": [{"id": "barrel_saint", "hp": 48}]})
	c.do({"t": "feed", "iid": h(c, "salt_wall"), "eid": 0, "ord": 0})
	c.do({"t": "end"})
	eq(c.s.hp, 72 - _fang("barrel_saint"), "steal the Guard and he swings in full")
	c = fx({"foes": [{"id": "glass_locust", "hp": 44, "guard": 4}]})
	play(c, "sounding")
	ok(h(c, "shard") != "", "a broken husk is a Shard in hand")
	c = fx({"foes": [{"id": "shard_stag", "hp": 55}], "hand": [0, 1, 5]})
	play(c, "riptide")
	eq([c.s.foes[0].tiles[0].get("x", ""), c.s.foes[0].tiles[1].get("x", ""), c.s.pending], ["", "blocked", null], "a hit of 12 staggers the stag, with no Memory in it")
	c = fx({"foes": [{"id": "reed_ferryman", "hp": 57, "row": 2}]})
	c.do({"t": "end"})
	eq(c.s.hp, 72 - (_fangs("reed_ferryman", 2) - DB.enemies.reed_ferryman.trait.n), "fare paid in Spark")
	c = fx({"foes": [{"id": "brass_mantis", "hp": 64}]})
	var bm: int = c.s.foes[0].tiles[0].n
	play(c, "salt_wall")
	play(c, "sounding")
	eq(c.s.foes[0].tiles[0].n, bm - 1, "a Shell winds it down by 2, a Fang winds it up by 1")
	c = fx({"foes": [{"id": "gold_usher", "hp": 68, "row": 1}]})
	ok(c.feed_error(h(c, "sounding"), 0, 1) == "" and c.feed_error(h(c, "sounding"), 0, 0) != "", "the rope guards his first move") if c.s.foes[0].tiles[1].k == "F" and c.s.foes[0].tiles[0].k == "F" else ok(c.feed_error(h(c, "rook_post"), 0, 0) != "", "the rope guards his first move")
	play(c, "brace")
	play(c, "milk_tooth")
	ok(c.feed_error(h(c, "sounding"), 0, 0) == "" or c.s.foes[0].tiles[0].k != "F", "and lifts after two cards")
	c = fx({"foes": [{"id": "page_of_suns", "hp": 60}]})
	c.do({"t": "feed", "iid": h(c, "salt_wall"), "eid": 0, "ord": 1})
	eq(c.s.foes[0].tiles[0].k, "S", "steal the page's Shell and the Fang turns about")
	c = fx({"foes": [{"id": "lens_bearer", "hp": 73}]})
	c.do({"t": "end"})
	eq(c.s.foes[0].tiles[0].n, DB.enemies.lens_bearer.patterns[0][1][0].n + 2, "left alone, it finds its focus")
	c = fx({"foes": [{"id": "candle_thief", "hp": 58}]})
	c.do({"t": "feed", "iid": h(c, "rook_post"), "eid": 0, "ord": 1})
	ok(c.s.pending != null, "a Star in the pocket")
	c.do({"t": "end"})
	eq(c.s.ready, null, "and out of it again, because he drew blood")
	c = fx({"foes": [{"id": "star_louse", "hp": 62}]})
	play(c, "sounding")
	play(c, "milk_tooth")
	eq(c.s.foes[0].hp, 62 - 6 - 5, "the second hit finds more of them")
	c = fx({"foes": [{"id": "well_keeper", "hp": 68}]})
	c.do({"t": "feed", "iid": h(c, "salt_wall"), "eid": 0, "ord": 0})
	eq(c.s.foes[0].tiles[1].n, DB.enemies.well_keeper.patterns[0][0][1].n - 5, "slack rope")
	c = fx({"foes": [{"id": "coal_angel", "hp": 64, "row": 1}]})
	c.do({"t": "feed", "iid": h(c, "sounding"), "eid": 0, "ord": 0})
	c.do({"t": "end"})
	ok(h(c, "sounding") == "" or c.feed_error(h(c, "sounding"), 0, 0) == "It will not fall for the same suit twice running.", "once burned")
	c = fx({"foes": [{"id": "pocket_choir", "hp": 38, "row": 0}], "spark": 5})
	play(c, "sounding")
	play(c, "salt_wall")
	play(c, "rook_post")
	eq(c.s.foes[0].tiles.back().get("x", ""), "blocked", "three suits, one harmony")
	c = fx({"foes": [{"id": "wet_accountant", "hp": 52, "row": 2}]})
	c.do({"t": "feed", "iid": h(c, "sounding"), "eid": 0, "ord": 0})
	c.do({"t": "end"})
	ok(c.s.foes[0].tiles.any(func(x): return x.k == "F" and x.n == 8 + 8), "half of 16 goes on the bill")
	c = fx({"foes": [{"id": "lidless", "hp": 66}]})
	c.do({"t": "end"})
	eq(c.s.hp, 72 - DB.enemies.lidless.patterns[0][0][0].n - DB.enemies.lidless.patterns[0][0][1].n - 10, "it saw five cards")
	# a boss always lives to change
	c = fx({"foes": [{"id": "weather_seller", "hp": 70, "max": 126}], "spark": 9, "surge": 4, "surge_cap": 4, "cards": ["riptide", "riptide", "riptide", "sounding", "salt_wall", "salt_wall", "sounding", "sounding"]})
	for i in 3: play(c, "riptide")
	eq([c.s.foes[0].hp, c.s.foes[0].phase], [ceili(126 * 0.35), 0], "no further than the floor before it changes")
	c.do({"t": "end"})
	eq(c.s.foes[0].phase, 1, "and then it changes")
	eq(c.in_fog(), true, "the second day is fog")
	ok(c.s.hand.any(func(i): return c.def(i).suit != "F" and c.s.foes[0].tiles[0].k == "F" and c.feed_error(i, 0, 0) == "") or c.s.foes[0].tiles[0].lock, "in fog any suit will do")
	c = fx({"foes": [{"id": "kite_eel", "hp": 33}]})
	play(c, "sounding")
	eq(c.s.foes[0].hp, 30, "float halves the first hit")
	for id in DB.LURK: ok(DB.BONDS.has(DB.bond([id, "tithe_crab"])), id + " is never merely beside somebody")
	c = fx({"foes": [{"id": "salt_giant", "hp": 50}]})
	c.s.foes[0].guard = 4
	c._hit(c.s.foes[0], 3, {})
	ok(not c.s.next.has("spark"), "ice that holds pays nothing")
	c._hit(c.s.foes[0], 3, {})
	eq(int(c.s.next.get("spark", 0)), 1, "breaking the Salt Giant's ice pays a Spark")
	eq(int(c.s.foes[0].hp), 48, "and the rest goes through")
	c = fx({"foes": [{"id": "splinter_ray", "hp": 33}]})
	c.do({"t": "end"})
	eq(c.s.hand.filter(func(i): return c.def(i).id == "shard").size(), 2, "take the hit and keep the splinters")
	c = fx({"foes": [{"id": "salt_giant", "hp": 50}]})
	c.do({"t": "end"})
	c.do({"t": "end"})
	eq(c.s.foes[0].guard, 4, "slow thaw keeps half")
	c = fx({"foes": [{"id": "crane_knight", "hp": 52}]})
	play(c, "sounding")
	c.do({"t": "end"})
	eq(c.s.hp, 72 - (_fang("crane_knight") - 6), "one Fang card is a fair duel")
	c = fx({"foes": [{"id": "crane_knight", "hp": 52}]})
	play(c, "sounding")
	play(c, "milk_tooth")
	c.do({"t": "end"})
	eq(c.s.hp, 72 - _fang("crane_knight"), "two is a brawl")
	c = fx({"foes": [{"id": "stilt_walker", "hp": 40}]})
	play(c, "milk_tooth")
	eq(c.s.foes[0].tiles[0].n, _fang("stilt_walker") - 2, "a small hit rocks the stilts")
	play(c, "sounding")
	eq(c.s.foes[0].tiles[0].n, _fang("stilt_walker") - 2, "a big one does not")
	c = fx({"foes": [{"id": "pruner", "hp": 58}], "spark": 6})
	play(c, "salt_wall")
	play(c, "brace")
	eq(c.s.spent.size(), 0, "two cards are safe from the shears")
	play(c, "sounding")
	eq(c.s.spent.size(), 1, "the third is cut back")
	c = fx({"foes": [{"id": "soot_moth", "hp": 47}], "hunger": 2})
	c.do({"t": "end"})
	ok(c.s.foes[0].tiles.any(func(x): return x.k == "F" and x.n == 12 + 4), "two lit teeth draw the moth in")
	c = fx({"foes": [{"id": "envelope_bat", "hp": 45}]})
	play(c, "salt_wall")
	eq(c.s.foes[0].guard, 2, "a carbon copy of 5 Guard is 2")
	c = fx({"foes": [{"id": "blind_cartographer", "hp": 66, "row": 1}]})
	c.do({"t": "end"})
	eq(c.s.hp, 72 - (_fangs("blind_cartographer", 1) - 6), "nothing played is an even number")
	c = fx({"foes": [{"id": "blind_cartographer", "hp": 66, "row": 1}]})
	play(c, "sounding")
	c.do({"t": "end"})
	eq(c.s.hp, 72 - _fangs("blind_cartographer", 1), "one is not")
	c = fx({"foes": [{"id": "moon_calf", "hp": 72}]})
	c.do({"t": "end"})
	eq(c.s.foes[0].tiles[0].n, _fang("moon_calf", 1) + 4, "full on the second night")
	c = fx({"foes": [{"id": "grave_hen", "hp": 4}]})
	play(c, "sounding")
	eq([c.s.over, c.s.foes[0].hp], ["", 10], "the egg hatches")
	c.s.foes[0].hp = 3
	play(c, "milk_tooth")
	eq(c.s.over, "win", "only once")
	c = fx({"foes": [{"id": "tithe_crab", "hp": 4}, {"id": "kelp_hound", "hp": 30}]})
	eq(c.bond(), "nerve", "the crab and the hound")
	play(c, "sounding", 0)
	eq(c.s.foes[1].tiles.back().get("x", ""), "blocked", "the hound loses its nerve")
	c = fx({"foes": [{"id": "ink_bailiff", "hp": 41}, {"id": "splinter_ray", "hp": 33}]})
	play(c, "sounding", 0)
	c.do({"t": "end"})
	ok(c.ev.any(func(e): return e.k == "sharpen" and e.eid == 1 and e.n == 3) and not c.ev.any(func(e): return e.k == "sharpen" and e.eid == 0), "the one you overlooked hits harder")
	c = fx({"foes": [{"id": "matchbox_king", "hp": 62}], "hp": 72, "max_hp": 72})
	c.s.turn = 4
	c.do({"t": "end"})
	eq(c.s.foes[0].tiles.map(func(x): return [x.k, x.n]), [["F", 20]], "the fuse reaches the box")
	c.do({"t": "end"})
	eq(c.s.over, "win", "and there is no king")
	c = fx({"foes": [{"id": "drowned_librarian", "hp": 104}], "spark": 6})
	play(c, "salt_wall")
	play(c, "sounding")
	eq(c.s.foes[0].power, 0, "a change of suit is quiet")
	play(c, "milk_tooth")
	eq(c.s.foes[0].power, 2, "hush")
	c = fx({"foes": [{"id": "kelp_hound", "hp": 36}]})
	c.do({"t": "end"})
	eq(c.s.hp, 72 - _fangs("kelp_hound") - DB.enemies.kelp_hound.trait.n, "scent")
	c = fx({"foes": [{"id": "moth_broker", "hp": 20, "max": 36, "row": 2}]})
	c.do({"t": "end"})
	eq(c.s.foes[0].hp, 24, "commission")
	c = fx({"foes": [{"id": "bark_witch", "hp": 3}], "hp": 4})
	play(c, "sounding")
	eq([c.s.over, c.s.hp], ["win", 1], "last word hurts but never kills")
	c = fx({"foes": [{"id": "wax_sentinel", "hp": 60}]})
	play(c, "milk_tooth")
	eq(c.s.foes[0].tiles[0].n, 12 - 3, "running wax")
	# groups fight together
	var salt := func(a: String, b: String) -> Combat: return fx({"foes": [{"id": a, "hp": 40}, {"id": b, "hp": 40}], "cards": ["sounding", "salt_wall", "sounding", "salt_wall", "milk_tooth"]})
	c = salt.call("salt_giant", "net_widow")
	play(c, "sounding", 1)
	eq(c.s.foes[1].hp, 37, "the one in front takes 3 off")
	play(c, "sounding", 0)
	eq(c.s.foes[0].hp, 40 - maxi(0, 6 - c.s.foes[0].guard), "but not for himself")
	c = salt.call("tithe_crab", "salt_giant")
	var gave := 0
	for t in c.s.foes[0].tiles + c.s.foes[1].tiles: if t.k == "S": gave += t.n / 2
	c.do({"t": "end"})
	ok(gave > 0 and c.s.foes[0].guard + c.s.foes[1].guard > gave, "shoulder to shoulder")
	c = salt.call("net_widow", "kelp_hound")
	var bite: int = c.s.foes[1].tiles[0].n
	for o in c.s.foes[0].tiles.size(): for i in c.s.hand: if not c.s.fed_turn and c.feed_error(i, 0, o) == "": c.do({"t": "feed", "iid": i, "eid": 0, "ord": o})
	eq([c.s.fed_turn, c.s.foes[1].tiles[0].n], [true, bite - 3], "roped together")
	c = fx({"foes": [{"id": "kelp_hound", "hp": 3}, {"id": "splinter_ray", "hp": 40}]})
	play(c, "sounding", 0)
	eq(c.s.foes[1].power, 3, "blood price")
	# what waits for a turn without a Feed
	c = fx({"cards": ["long_slack", "sounding", "salt_wall", "salt_wall", "salt_wall"]})
	play(c, "long_slack")
	c.do({"t": "end"})
	eq(c.s.surge, 2, "long slack pays at the end of a hungry turn")
	c = fx({"cards": ["long_slack", "sounding", "salt_wall", "salt_wall", "salt_wall"]})
	play(c, "long_slack")
	c.do({"t": "feed", "iid": h(c, "sounding"), "eid": 0, "ord": 0})
	c.do({"t": "end"})
	eq(c.s.surge, 0, "and not after a Feed")
	# a loss is reported as what was really lost
	c = fx({"hp": 3, "relics": ["salted_wound"]})
	c._op({"op": "bleed", "n": [4, 4]}, {"up": 0, "target": -1})
	eq([c.s.hp, c.ev[-1].n], [1, 2], "the wound stops at 1 and says so")
	# a big move changes size on its way through the sun
	c = fx({"foes": [{"id": "the_city_that_swims", "hp": 100, "max": 136, "phase": 1, "row": 2}]})
	for o in c.s.foes[0].tiles.size(): for i in c.s.hand: if not c.s.fed_turn and c.feed_error(i, 0, o) == "": c.do({"t": "feed", "iid": i, "eid": 0, "ord": o})
	for e in c.ev: if e.k == "feed": ok(e.was > e.n, "the event remembers %d became %d" % [e.was, e.n])
	# every relic: acquire, fight a scripted turn, nothing breaks
	for r in DB.relic_list:
		var x := fx({"relics": [r.id], "foes": [{"id": "longshore_judge", "hp": 73}, {"id": "tithe_crab", "hp": 20, "row": 1}]})
		for i in 200:
			var l := x.legal()
			if l.is_empty(): break
			x.do(l[(i * 7) % l.size()])
		ok(x.s.over != "", r.id + " fight finishes")
	# every formation resolves
	for reg in DB.REGIONS:
		for kind in ["normal", "elite", "boss", "final"]:
			for f in DB.formations(reg, kind):
				var foes := []
				for id in f: foes.append({"id": id, "hp": DB.enemies[id].hp, "half": f.size() == 2, "trio": f.size() == 3, "row": foes.size()})
				var y := fx({"foes": foes, "cards": ["sounding", "salt_wall", "milk_tooth", "rook_post", "brace", "riptide", "sounding", "salt_wall"], "teeth": ["sounding", "brace"]})
				for i in 600:
					var l := y.legal()
					if l.is_empty(): break
					y.do(l[(i * 5) % l.size()])
				ok(y.s.over != "", "%s finishes" % [f])

## Promises the screen makes: the coming row, the damage on the end-turn button, who falls, what a card can steal.
func t_promises() -> void:
	_advice()
	_light()
	_last_fangs()
	for d in DB.enemy_list:
		var c := fx({"foes": [{"id": d.id, "hp": d.hp}], "hp": 400, "max_hp": 400})
		for i in 6:
			if c.s.over != "" or c.living().is_empty(): break
			while c.s.pick != null and not c.legal().is_empty(): c.do(c.legal()[0])
			var want: Array = c.next_tiles(0).map(func(t): return [t.k, int(t.n)])
			var f := c.forecast()
			var hp: int = c.s.hp
			c.do({"t": "end"})
			if c.s.over != "": break
			eq(c.s.foes[0].tiles.map(func(t): return [t.k, int(t.n)]), want, "%s shows the row it promised, turn %d" % [d.id, i + 1])
			eq(hp - c.s.hp, f.loss, "%s costs what the forecast said, turn %d" % [d.id, i + 1])
	# the Upside-Down King swaps what a suit can take, and says so
	var u := fx({"foes": [{"id": "upside_down_king", "hp": 220}]})
	eq([u.feeds_on("F"), u.feeds_on("T")], ["F", "T"], "odd turns are ordinary")
	u.do({"t": "end"})
	eq([u.feeds_on("F"), u.feeds_on("S"), u.feeds_on("T")], ["S", "F", "T"], "even turns are inverted, Stars never")
	# Contempt
	var j := fx({"foes": [{"id": "longshore_judge", "hp": 73}], "ready": {"k": "F", "n": 5}})
	var pw: int = j.s.foes[0].power
	for t in j.s.foes[0].tiles: if t.k == "T": pw += t.n
	j.do({"t": "end"})
	eq(j.s.foes[0].power, pw + 1, "a Memory left to fade is contempt of court")
	# Briar that will finish somebody is announced
	var b := fx({"foes": [{"id": "tithe_crab", "hp": 3, "briar": 5}]})
	eq([b.forecast().falls, b.forecast().loss], [[0], 0], "Briar finishes it first, so nothing lands")
	# winning can still cost something, and the forecast says how much
	for id in ["bark_witch"]:
		var w := fx({"foes": [{"id": id, "hp": 4, "briar": 4}], "hp": 40})
		var fl: int = w.forecast().loss
		w.do({"t": "end"})
		eq([w.s.over, 40 - w.s.hp], ["win", fl], id + " leaves with the last word it promised")
		ok(fl > 0, id + " costs something")
	# what heals on the way is part of the answer
	var sp := fx({"foes": [{"id": "bark_witch", "hp": 4, "briar": 4}, {"id": "fruit_thief", "hp": 40}], "hp": 4, "guard": 0, "relics": ["marrow_spoon"]})
	for t in sp.s.foes[1].tiles: t.n = 2 if t.k == "F" else t.n
	while sp.s.foes[1].tiles.filter(func(t): return t.k == "F").size() > 1: sp.s.foes[1].tiles.pop_back()
	var sf := sp.forecast()
	sp.do({"t": "end"})
	eq([sf.dies, sf.left, sp.s.over], [false, 1, ""], "Marrow Spoon heals before the last blow, and the forecast knows")
	eq(sp.s.hp, 1, "and that is what is left")
	# the thief who takes a Memory back is the one named, whoever was robbed
	var th := fx({"foes": [{"id": "moon_calf", "hp": 60, "row": 0}, {"id": "candle_thief", "hp": 58, "row": 1}], "cards": ["salt_wall", "sounding", "sounding", "sounding", "sounding"]})
	for o in th.s.foes[0].tiles.size(): if th.feed_error("0", 0, o) == "":
		var tp := th.preview({"t": "feed", "iid": "0", "eid": 0, "ord": o})
		eq([tp.taken_back, tp.thief], [true, 1], "Candle Thief is named, not Moon Calf")
		break
	# a tax announced for next turn is the one that comes, change of form or not
	for hp in [204, 99]:
		var rg := fx({"foes": [{"id": "the_noon_regent", "hp": hp, "max": 204}], "hp": 300, "max_hp": 300, "turn": 4})
		var said: String = rg.after().s.tax
		rg.do({"t": "end"})
		eq(rg.s.tax, said, "the next tax at %d HP" % hp)
	# an engraved card cools the sun before it goes in
	var eh := fx({"foes": [{"id": "the_first_hunger", "hp": 200}], "teeth": ["sounding"], "hunger": 2, "cards": ["sounding", "sounding", "sounding", "salt_wall", "salt_wall"], "lit": "sounding", "turn": 2})
	eh.s.lit = "sounding"
	for o in eh.s.foes[0].tiles.size():
		if eh.feed_error("0", 0, o) == "":
			var pv := eh.preview({"t": "feed", "iid": "0", "eid": 0, "ord": o})
			eq([pv.bite, pv.hunger], [false, 2], "no bite, two teeth")
			break
	# a card that opens another choice still previews
	for id in ["cut_the_line", "compost", "leaf_mold", "deep_dig"]:
		var op := fx({"cards": [id, "sounding", "milk_tooth", "brace", "salt_wall"], "spark": 9})
		for x in ["brace", "salt_wall"]: if id == "deep_dig": op.do({"t": "play", "iid": h(op, x), "target": -1})
		var q := op.preview({"t": "play", "iid": h(op, id), "target": 0})
		ok(q.has("foes") and q.open and not q.dies, "%s previews with a choice still open" % id)
	# feeding to death is told as death, and healing on the way is told as healing
	var fd := fx({"hp": 4, "hunger": 2, "cards": ["sounding", "sounding", "sounding", "brace", "brace"]})
	for o in fd.s.foes[0].tiles.size(): if fd.feed_error("0", 0, o) == "":
		var q := fd.preview({"t": "feed", "iid": "0", "eid": 0, "ord": o})
		eq([q.over, q.dies, q.left], ["loss", true, 0], "the third tooth at 4 HP")
		break
	var nh := fx({"foes": [{"id": "tithe_crab", "hp": 4, "briar": 4}, {"id": "fruit_thief", "hp": 40}], "hp": 30, "max_hp": 72, "guard": 30, "relics": ["marrow_spoon"]})
	for o in nh.s.foes[1].tiles.size(): if nh.feed_error(h(nh, "sounding"), 1, o) == "":
		var q := nh.preview({"t": "feed", "iid": h(nh, "sounding"), "eid": 1, "ord": o})
		nh.do({"t": "feed", "iid": h(nh, "sounding"), "eid": 1, "ord": o})
		nh.do({"t": "end"})
		eq([q.left, q.loss], [nh.s.hp, maxi(0, 30 - nh.s.hp)], "healing on the way counts")
		ok(q.left > 30, "and can leave more than there was")
		break
	# no delayed keepsake says when twice
	for d in DB.enemy_list:
		var k := Describe.keepsake(d.id).to_lower()
		ok(not ("next turn" in k), "%s: %s" % [d.id, k])
	# whoever steals Memories back is announced before the card is spent
	var ct := fx({"foes": [{"id": "candle_thief", "hp": 58, "row": 1}]})
	eq(ct.preview({"t": "feed", "iid": h(ct, "sounding"), "eid": 0, "ord": 0}).taken_back, true, "light fingers are announced")
	# satchels
	for hero in DB.HERO_ORDER:
		var st: Array = DB.starter(hero, true)
		eq(st.size(), DB.starter(hero, false).size(), hero + " satchel keeps the deck size")
		for id in DB.SATCHELS[hero]["in"]: ok(DB.cards.has(id) and st.count(id) == 1 + DB.HEROES[hero].deck.count(id), "%s packs %s" % [hero, id])
		var r := Run.create({"hero": hero, "seed": "satchel", "satchel": true})
		eq(r.s.deck.map(func(x): return x.id), st, hero + " sails with the satchel")
	# gold is quoted as a range and paid inside it
	for i in 12:
		var r := Run.create({"hero": "breakwater", "seed": "gold%d" % i})
		var g: Array = r.gold_range("normal")
		ok(g[0] >= 17 and g[1] >= g[0], "a real range")
		for k in 300:
			if r.s.phase == "reward" or r.s.phase == "over": break
			r.s.hp = r.s.max_hp
			if r.fight != null: r.fight.s.hp = 72
			r.do(Bot.choose(r, "greedy", k))
		if r.s.phase == "reward": ok(r.s.reward.gold >= g[0] and r.s.reward.gold <= g[1], "paid %d, promised %s" % [r.s.reward.gold, g])
	# three at once pay more, and the chart says how much
	var many := Run.create({"hero": "breakwater", "seed": "three"})
	for crown in [0, 1]: for m in [[], ["giants"]]:
		var pay := Run.create({"hero": "breakwater", "seed": "pay", "mods": m})
		if crown: pay.s.relics.append({"id": "crooked_crown", "n": 0})
		for roll in 7: ok(pay.gold_for("normal", "ambush", roll) >= pay.gold_for("normal", "", roll, 3), "an ambush never pays less than three in the open")
	eq(many.gold_range("normal", "", 3)[0] - many.gold_range("normal", "", 2)[0], Run.TRIO_GOLD, "three pay more than two")
	many._begin_fight({"foes": ["pruner", "glass_locust", "soot_moth"], "kind": "normal", "stage": "stage_orchard_1"})
	for f in many.fight.s.foes: f.hp = 1
	for k in 60:
		if many.s.phase != "combat": break
		many.fight.s.hp = 72
		many.do(Bot.choose(many, "greedy", k))
	ok(many.s.phase == "reward" and many.s.reward.gold >= many.gold_range("normal", "", 3)[0] and many.s.reward.gold <= many.gold_range("normal", "", 3)[1], "and that is what is paid")
	# loose ends only for threads that were opened and never met again
	var le := Run.create({"hero": "breakwater", "seed": "loose"})
	eq(le.loose_ends(), [], "nothing opened, nothing owed")
	for e in DB.event_list:
		if e.needs == "" or not Run.LOOSE.has(e.needs): continue
		le.s.flags[e.needs] = 1
		ok(le.loose_ends().has(Run.LOOSE[e.needs]), e.needs + " is remembered at the end")
		le.s.seen_events.append(e.id)
		ok(not le.loose_ends().has(Run.LOOSE[e.needs]), e.needs + " is settled once met")
		le.s.flags.erase(e.needs)
	# every contract solves inside its limit
	for p in Contracts.all():  # the written-out answer has to name the numbers really on the board
		var y := Contracts.build(p)
		for m in p.solution:
			if m.t == "feed":
				var t: Dictionary = y.foe(int(m.eid)).tiles[int(m.ord)]
				ok("to %s %d" % [DB.SUIT_NAME[t.k], t.n] in p.hints[-1], "%s: last hint names %s %d" % [p.id, DB.SUIT_NAME[t.k], t.n])
			y.do(m)
		eq(y.s.over, "win", "%s: stored answer wins" % p.id)
	for p in Contracts.all():
		var x := Contracts.build(p)
		for m in p.solution: if x.s.over == "": x.do(m)
		ok(x.s.over == "win" and x.s.turn <= int(p.first) + int(p.turns) - 1, p.name + " is payable")

func t_run() -> void:
	for hero in DB.HERO_ORDER:
		for i in 6:
			var r := Bot.voyage({"hero": hero, "seed": "run%d" % i}, "random")
			ok(r.s.phase == "over", "%s seed %d ends (%s)" % [hero, i, r.s.phase])
	# offers respect the rules
	var r := Run.create({"seed": "offers", "hero": "mirror", "locked": ["hall_of_mirrors"]})
	for i in 400:
		var o := r.make_offer("uncommon" if i % 5 == 0 else "")
		var ids := o.map(func(c): return c.id)
		ok(o.size() == 3 and ids[0] != ids[1] and ids[1] != ids[2] and ids[0] != ids[2], "three distinct")
		ok(o.any(func(c): return DB.cards[c.id].cost[c.up] <= 1), "one affordable card")
		if i % 5 == 0: ok(DB.cards[ids[0]].rarity != "common", "guaranteed uncommon")
		for id in ids: ok(DB.cards[id].pool in ["shared", "mirror"] and DB.cards[id].rarity != "starter" and id != "hall_of_mirrors", "eligible " + id)
	# every story option from a rich state
	for e in DB.event_list:
		for i in e.options.size():
			var q := Run.create({"seed": e.id, "hero": "gardener"})
			q.s.gold = 200
			q.s.hp = 50
			if e.options[i].req.any(func(z): return z[0] == "hunger" and z[1] == ">"): q.s.hunger = 1
			for id in ["graft", "deadhead", "read_the_wind"]: q._add_card(id)
			q.open_event(e.id)
			var err := q.do({"t": "option", "i": i})
			ok(err == "", "%s option %d: %s" % [e.id, i, err])
			var g := 0
			while q.s.pick != null and g < 8:
				q.do({"t": "pick", "ids": [q.s.pick.from[0]]})
				g += 1
			ok(q.s.phase == "combat" or q.s.story.result != "", e.id + " concludes")
			ok(q.s.hp > 0 and q.s.deck.size() >= 7, e.id + " bounds")
	# company walks for exactly as many fights as promised
	var fr := Run.create({"seed": "dog", "hero": "breakwater"})
	fr.s.friend = {"id": "somebodys_dog", "left": 2}
	for i in 2:
		fr._begin_fight({"foes": ["kelp_hound"], "kind": "normal", "stage": "stage_salt_1"})
		eq(fr.fight.s.foes[0].hp, fr.fight.s.foes[0].max - 4, "the dog bites first")
		fr.fight.s.foes[0].hp = 1
		fr.do({"t": "combat", "cmd": {"t": "end"}})
		eq(fr.s.phase, "reward", "the dog finishes it")
		fr.s.reward = null
		fr.s.phase = "map"
	ok(fr.s.friend == null, "and goes home")
	# debts hurt from the hand, can be fed, cannot be improved
	var db := fx({"cards": ["old_grief", "sounding", "salt_wall", "salt_wall", "brace", "sounding"], "foes": [{"id": "salt_giant", "hp": 50}]})
	eq(db.feed_error(h(db, "old_grief"), 0, 0), "", "the sun takes a debt")
	var hp0: int = db.s.hp
	db.do({"t": "end"})
	eq(db.s.hp, hp0 - 2 - _fangs("salt_giant"), "a debt in hand costs 2")
	fr._add_card("bad_star")
	ok(not fr._upgradable("any").has(fr.s.deck[-1].iid) and not fr._dupable().has(fr.s.deck[-1].iid) and fr._removable("nonstarter").has(fr.s.deck[-1].iid), "debts only leave")
	# repainting the signpost changes who waits, and only that
	var sp := Run.create({"seed": "sign", "hero": "breakwater"})
	var was: String = sp.boss_ahead().id
	sp.open_event("signpost_painter")
	sp.do({"t": "option", "i": 0})
	ok(sp.boss_ahead().id != was and sp.boss_ahead().region == sp.region() and sp.s.story.reveal, "the other fellow")
	# economy
	var m := Run.create({"seed": "shop", "hero": "breakwater"})
	m.s.gold = 500
	m._open_shop()
	var g0: int = m.s.gold
	var p := m.price("card", 0)
	eq(m.do({"t": "buy", "what": "card", "i": 0}), "", "buy")
	eq(m.s.gold, g0 - p, "exact price")
	ok(m.do({"t": "buy", "what": "card", "i": 0}) != "", "no double purchase")
	eq(m.price("remove"), 45, "first removal")
	m.do({"t": "buy", "what": "remove", "iid": 1})
	eq(m.price("remove"), 65, "second removal")

## Everything in the content files that can change how a voyage plays, without the words.
func _rules_of(x):
	if x is Dictionary:
		var o := {}
		for k in x: if not k in ["text", "rule", "name", "brief", "art", "quote", "why", "title", "scene", "line"]: o[k] = _rules_of(x[k])
		return o
	return x.map(_rules_of) if x is Array else x
func t_save() -> void:
	# A saved voyage is only finished under the rules it began with, so new numbers need a new version number.
	var mark := JSON.stringify([_rules_of(DB.card_list), _rules_of(DB.enemy_list), _rules_of(DB.relic_list), _rules_of(DB.event_list), _rules_of(DB.powers), DB.HEROES.values().map(func(x): return [x.hp, x.deck]), DB.read_json("res://game/content/formations.json")], "", true).md5_text()
	var known: Dictionary = DB.read_json("res://tests/fixtures/rules.json")
	if OS.get_environment("STAMP_RULES") == "1":
		var old = known.get(str(DB.CONTENT_VERSION), mark)
		ok(old == mark, "version %d already means other rules: raise DB.CONTENT_VERSION, never stamp over it" % DB.CONTENT_VERSION)
		known[str(DB.CONTENT_VERSION)] = old
		var f := FileAccess.open("res://tests/fixtures/rules.json", FileAccess.WRITE)
		f.store_string(JSON.stringify(known, "\t") + "\n")
	eq(mark, known.get(str(DB.CONTENT_VERSION), "none"), "content changed: raise DB.CONTENT_VERSION, then run this test once with STAMP_RULES=1")
	# a save taken after every command must replay to an identical future
	for hero in DB.HERO_ORDER:
		var r := Run.create({"hero": hero, "seed": "save-" + hero})
		var log := []
		for i in 700:
			if r.s.phase == "over": break
			var cmd := Bot.choose(r, "greedy", i)
			if i % 9 == 0:
				var text := JSON.stringify(r.s)
				var back := Run.load_state(DB.ints(JSON.parse_string(text)))
				eq(JSON.stringify(back.s), text, "round trip")
				var a := r.fork()
				a.do(cmd)
				back.do(cmd)
				ok(JSON.stringify(a.s) == JSON.stringify(back.s), "%s step %d replays equally (%s)" % [hero, i, cmd])
			log.append(cmd)
			var e := r.do(cmd)
			ok(e == "", "bot command legal: %s %s" % [cmd, e])
		var again := Run.create({"hero": hero, "seed": "save-" + hero})
		for cmd in log: again.do(cmd)
		ok(JSON.stringify(again.s) == JSON.stringify(r.s), hero + " full voyage replays from its command log")

func t_charts() -> void:
	var n := 0
	for i in 10000:
		var rng := {"route": Rng.seed_from("r%d" % i), "encounter": Rng.seed_from("e%d" % i)}
		var idx := i % 3
		var reg: String = [["salt", "market"], ["orchard", "marsh"], ["noon", "under"]][idx][(i / 3) % 2]
		var m := Run.make_map(rng, reg, idx, {})
		n += 1
		var good: bool = m[-1].kind == "boss" and m[0].stop == 0
		var used := {}
		for x in m:
			if x.stop == 4: good = good and x.kind == "refuge"
			if x.kind in ["normal", "elite", "boss", "ambush"]:
				if x.foes == null or x.foes.is_empty() or x.foes[0] == null or used.has(str(x.foes)): good = false
				used[str(x.foes)] = 1
			if x.kind != "boss":
				good = good and not x.to.is_empty() and x.to.all(func(t): return m[t].stop == x.stop + 1)
			if x.stop > 0: good = good and m.any(func(p): return p.to.has(x.id))
		# walk every road: battles, elites and merchants met on the way
		var open := [[0, 0, 0, 0]]
		var roads := []
		while not open.is_empty():
			var p: Array = open.pop_back()
			var x: Dictionary = m[p[0]]
			var q := [0, p[1] + int(x.kind in ["normal", "elite", "boss", "ambush"]), p[2] + int(x.kind == "elite"), p[3] + int(x.kind == "shop")]
			if x.kind == "boss": roads.append(q)
			for t in x.to: open.append([t, q[1], q[2], q[3]])
		var b := roads.map(func(q): return q[1])
		var el := roads.map(func(q): return q[2])
		var sh := roads.map(func(q): return q[3])
		ok(good and b.min() >= 4 and b.max() <= 6 and el.min() == 0 and el.max() >= 1 and sh.max() >= 1, "chart %d %s battles %d-%d elites %d-%d merchants %d-%d" % [i, reg, b.min(), b.max(), el.min(), el.max(), sh.min(), sh.max()])
	print("  charts generated: ", n)

## Whole voyages recorded by tools/record.gd: the same seed and commands must end the same way.
func t_voyages() -> void:
	var rec = load("res://tools/record.gd")
	var l := DirAccess.get_files_at("res://tests/fixtures/voyages")
	ok(l.size() >= 11, "a win and a loss for every hero, and one at rank 10")
	for f in l:
		var d: Dictionary = DB.read_json("res://tests/fixtures/voyages/" + f)
		ok(d.content == DB.CONTENT_VERSION, f + " belongs to these rules")
		eq(rec.replay(d), d.hash, f + " replays")
