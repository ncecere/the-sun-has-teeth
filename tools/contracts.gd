extends SceneTree
## Puzzle contracts: search for tight two-turn fixtures, and prove every shipped one.
##   godot --headless --path . -s tools/contracts.gd -- find <region> <tries> <salt>
##   godot --headless --path . -s tools/contracts.gd -- verify [index]
func _init() -> void:
	DB.load_all()
	var a := OS.get_cmdline_user_args()
	if a[0] == "find": _find(a[1], int(a[2]), a[3], a[4] if a.size() > 4 else "", a[5] if a.size() > 5 else "two")
	elif a[0] == "trim": _trim()
	elif a[0] == "refit": _refit(int(a[1]))
	else: _verify(int(a[1]) if a.size() > 1 else -1)
	quit()

static func build(p: Dictionary) -> Combat: return Contracts.build(p)

static func sig(c: Combat) -> String:
	var s := c.s
	var h: Array = s.hand.map(func(i): return s.cards[i].id + str(s.cards[i].up))
	h.sort()
	return str([s.turn, s.hp, s.guard, s.spark, s.surge, s.facet, s.ivory, s.orbit, s.darks, s.hunger, h, s.foes.map(func(f): return [f.hp, f.guard, f.briar, f.power, f.tiles]), s.ready, s.pending, s.powers.size(), s.next, s.mem_count, s.lim, s.limt, s.plays.size() if s.plays.is_empty() else [s.plays.size(), s.plays[-1]], s.draw.size(), s.wild, s.fed_turn])

## All positions reachable this turn. Returns end-of-turn successors as [combat, line].
static func turn(c: Combat, line: Array, cap: int, stats: Dictionary) -> Array:
	var open := [[c, line]]
	var seen := {sig(c): true}
	var ends := []
	var es := {}
	while not open.is_empty() and stats.n < cap:
		var x: Array = open.pop_back()
		var node: Combat = x[0]
		for m in node.legal():
			if m.t == "struggle": continue
			var f := node.fork()
			if f.do(m) != "": continue
			stats.n += 1
			var l: Array = x[1] + [m]
			if f.s.over == "loss": continue
			if m.t == "end" or f.s.over == "win":
				var k := sig(f)
				if not es.has(k):
					es[k] = true
					ends.append([f, l])
				continue
			var k2 := sig(f)
			if seen.has(k2): continue
			seen[k2] = true
			open.append([f, l])
	return ends

static func left(c: Combat) -> int:
	var n := 0
	for f in c.s.foes: n += maxi(0, f.hp)
	return n

## Best total damage within the turn limit. beam <= 0 means exhaustive.
static func best(p: Dictionary, beam: int, cap: int) -> Dictionary:
	var c := build(p)
	var stats := {"n": 0}
	var front := [[c, []]]
	var out := {"left": left(c), "line": [], "wins": 0, "ends": 0}
	for t in int(p.turns):
		var nxt := []
		for x in front:
			for e in turn(x[0], x[1], cap, stats):
				if e[0].s.over == "win" or left(e[0]) < out.left:
					out.left = 0 if e[0].s.over == "win" else left(e[0])
					out.line = e[1]
				if e[0].s.over == "win": out.wins += 1
				else: nxt.append(e)
		out.ends += nxt.size()
		if beam > 0 and nxt.size() > beam:
			nxt.sort_custom(func(a, b): return _rank(a[0]) > _rank(b[0]))
			nxt = nxt.slice(0, beam)
		front = nxt
	out["n"] = stats.n
	return out
static func _rank(c: Combat) -> int:
	var v := -left(c) * 10 - (int(c.s.hunger) * 6)
	if c.s.ready != null: v += int(c.s.ready.n) * 9 if c.s.ready.k == "F" else 40
	return v + c.s.surge * 14 + c.s.ivory * 12 + c.s.facet * 8 + c.s.powers.size() * 40 + c.s.foes.reduce(func(a, f): return a + mini(12, f.briar) * 9, 0) + c.s.spark * 5 + c.s.hand.size() * 6

static func bot(p: Dictionary, policy: String) -> int:
	var c := build(p)
	var i := 0
	while c.s.over == "" and c.s.turn <= p.first + p.turns - 1 and i < 60:
		c.do(Bot._fight(c, policy, i))
		i += 1
	return 999 if c.s.over == "loss" else left(c)

static func say(p: Dictionary, line: Array) -> String:
	var c := build(p)
	var out := []
	for m in line:
		var n: String = c.def(m.iid).name if m.has("iid") else ""
		match m.t:
			"play": out.append(n + ("" if m.get("target", -1) < 0 or p.foes.size() < 2 else " @%d" % m.target))
			"feed":
				var tl: Dictionary = c.foe(m.eid).tiles[m.ord]
				out.append("FEED %s -> %s%d" % [n, tl.k, tl.n])
			"mem": out.append("MEMORY %s%d" % [c.s.ready.k, c.s.ready.n])
			_: out.append(m.t.to_upper() + (" " + str(m.get("ids", "")) if m.t == "pick" else ""))
		c.do(m)
	return " > ".join(out) + "  [hp %d, left %d, %s]" % [c.s.hp, left(c), c.s.over]

func _find(reg: String, tries: int, salt: String, who: String = "", shape: String = "two") -> void:
	var r := RandomNumberGenerator.new()
	r.seed = hash(reg + salt)
	var foes: Array = DB.region_enemies(reg, "normal") + DB.region_enemies(reg, "elite")
	if shape in ["boss", "boss3"]: foes = DB.region_enemies(reg, "boss")
	if shape == "pair": foes = DB.region_enemies(reg, "normal")
	var until := Time.get_ticks_msec() + tries * 1000
	while Time.get_ticks_msec() < until:
		var hero: String = who if who != "" and who != "any" else DB.HERO_ORDER[r.randi() % 5]
		var pool: Array = DB.pool(hero).filter(func(d): return not d.get("token", false)) 
		var sh: Array = DB.pool("shared").filter(func(d): return not d.get("junk", false))
		var pick := func(n: int) -> Array:
			var o := []
			while o.size() < n:
				var d: Dictionary = pool[r.randi() % pool.size()] if r.randf() < 0.62 else sh[r.randi() % sh.size()]
				if not o.has(d.id): o.append(d.id)
			return o
		var fs: Array = [foes[r.randi() % foes.size()]]
		var p := {"hero": hero, "region": reg, "foes": [{"id": fs[0], "hp": 900, "row": r.randi() % 4}], "hand": pick.call(4), "draw": pick.call(5), "hp": 90, "hunger": r.randi() % 2, "turns": 2, "first": 3, "surge": r.randi() % 3 if hero == "breakwater" else 0, "facet": r.randi() % 3 if hero == "mirror" else 0, "ivory": r.randi() % 3 if hero == "puller" else 0}
		match shape:
			"one": # everything happens now, with a Memory already in hand
				p.turns = 1
				p.hand = pick.call(6)
				p.draw = pick.call(3)
				p["ready"] = {"k": "FST"[r.randi() % 3], "n": 2 + r.randi() % 2}
				if p.ready.k != "T": p.ready.n = 6 + r.randi() % 7
				p.foes[0]["guard"] = 6 + r.randi() % 8
			"three":
				p.turns = 3
				p.hand = pick.call(3)
				p.draw = pick.call(8)
			"pair":
				var o: String = foes[r.randi() % foes.size()]
				if o == fs[0]: continue
				p.foes[0]["half"] = true
				p.foes.append({"id": o, "hp": 900, "row": r.randi() % 4, "half": true})
			"boss":
				p.foes[0]["max"] = 70
			"boss3": # hold on through the change, then finish it
				p.turns = 3
				p.hand = pick.call(3)
				p.draw = pick.call(8)
				p.foes[0]["max"] = 60
			"wasted": # the best use of one theft is only that it does not happen to you
				p.turns = 3
				p.hand = pick.call(3)
				p.draw = pick.call(8)
			"order": # two who fight together
				var gs: Array = DB.groups[reg].filter(func(g): return g.foes.size() == 2 and g.bond != "")
				var gr: Dictionary = gs[r.randi() % gs.size()]
				p.foes = [{"id": gr.foes[0], "hp": 20, "row": r.randi() % 3, "half": true}, {"id": gr.foes[1], "hp": 20, "row": r.randi() % 3, "half": true}]
			"third": # two teeth lit, and the bite is part of the plan
				p.hunger = 2
			"unfed":
				var u: Array = (pool + sh).filter(func(d): return d.fx.any(func(f): return f.get("if", "") == "unfed" or f.get("bif", "") == "unfed"))
				if u.is_empty(): continue
				p.hand[0] = u[r.randi() % u.size()].id
				p.hunger = 2
		if shape == "boss":
			p.foes[0].hp = 37 + r.randi() % 12
		if shape == "boss3": p.foes[0].hp = 40 + r.randi() % 16
		var c := build(p)
		var loss := c.forecast_loss()
		if loss < 6: continue
		p.hp = maxi(3, loss - r.randi() % 6) if r.randf() < 0.75 else loss + 5
		if shape == "third": p.hp = loss + r.randi() % 4 if loss > 7 else 9 + r.randi() % 4
		if shape == "unfed": p.hp = mini(loss, 3 + r.randi() % 3)
		var b := best(p, 40 if p.turns < 3 else 8, 45000 if p.turns < 3 else 90000)
		if b.line.is_empty(): continue
		if shape == "boss3":
			if b.left == 0 and b.line.any(func(m): return m.t == "feed") and b.line.size() <= 15 and not b.line.any(func(m): return m.t == "pick") and bot(p, "smart") > 0 and bot(p, "greedy") > 0: print("FOUND ", JSON.stringify({"line": b.line, "p": p, "wins": b.wins, "say": say(p, b.line), "n": b.n}))
			continue
		if shape in ["pair", "boss", "order"]:
			_pairs(p, b, r, shape)
			continue
		var dmg: int = 900 - int(b.left)
		var g := mini(bot(p, "smart"), bot(p, "greedy"))
		var gd := 0 if g == 999 else 900 - g
		var fed := 0
		var mem := 0
		var two := false
		for m in b.line:
			if m.t == "feed": fed += 1
			if m.t == "mem": mem += 1
		if shape == "third" and not b.line.any(func(m): return m.t == "feed"): continue
		if shape == "wasted":
			# the first theft must be let go
			var kinds: Array = b.line.map(func(m): return m.t)
			var f1 := kinds.find("feed")
			var e1 := kinds.find("end", f1)
			if f1 < 0 or e1 < 0: continue
			var e2 := kinds.find("end", e1 + 1)
			if e2 < 0 or kinds.slice(e1, e2).has("mem"): continue
		if dmg < 24 or gd * 100 > dmg * (88 if p.turns == 3 else 80) or (fed == 0 or mem == 0) and shape in ["two", "three"] or fed > 0 and shape == "unfed" or mem == 0 and shape == "one" or p.turns < 3 and b.n >= 45000 or b.line.size() > (10 if p.turns < 3 else 16) or b.line.any(func(m): return m.t == "pick"): continue
		p.foes[0].hp = dmg
		print("FOUND ", JSON.stringify({"line": b.line, "p": p, "smart": gd, "best": dmg, "say": say(p, b.line), "n": b.n}))

## Two enemies, or a boss about to change: keep drawing HP totals until the search wins and the quick bots do not.
func _pairs(p: Dictionary, _b: Dictionary, r: RandomNumberGenerator, shape: String) -> void:
	for k in 5:
		if shape != "boss": for f in p.foes: f.hp = 12 + r.randi() % 16
		var b := best(p, 40, 45000)
		if b.left > 0 or b.line.is_empty() or b.line.size() > 14: 
			if shape == "boss": return
			continue
		if b.wins > 300 or b.line.any(func(m): return m.t == "pick") or not b.line.any(func(m): return m.t == "feed"): continue
		if bot(p, "smart") == 0 or bot(p, "greedy") == 0: continue
		print("FOUND ", JSON.stringify({"line": b.line, "p": p, "wins": b.wins, "say": say(p, b.line), "n": b.n}))
		return

## Cut steps after the win and write the last hint out in words.
func _trim() -> void:
	var list: Array = DB.read_json("res://game/content/contracts.json")
	for p in list:
		var c := build(p)
		var keep := []
		var words := []
		for m in p.solution:
			if c.s.over != "": break
			var n: String = c.def(m.iid).name if m.has("iid") else ""
			match m.t:
				"play": words.append(n)
				"feed": words.append("feed %s to %s %d" % [n, DB.SUIT_NAME[c.foe(m.eid).tiles[m.ord].k], c.foe(m.eid).tiles[m.ord].n])
				"mem": words.append("play the Memory")
				"end": words.append("end the turn")
			c.do(m)
			keep.append(m)
		p.solution = keep
		p.hints[2] = "The whole line: " + ", ".join(words) + "."
	var f := FileAccess.open("res://game/content/contracts.json", FileAccess.WRITE)
	f.store_string("[\n" + ",\n".join(list.map(func(p): return JSON.stringify(p))) + "\n]\n")

func _verify(only: int) -> void:
	var list: Array = DB.read_json("res://game/content/contracts.json")
	var bad := 0
	for i in list.size():
		if only >= 0 and i != only: continue
		var p: Dictionary = list[i]
		var c := build(p)
		for m in p.solution:
			var e := c.do(m)
			if e != "":
				print("BAD ", p.id, " step refused: ", m, " ", e)
				bad += 1
				break
		if c.s.over != "win": print("  (does not win)")
		var ok: bool = c.s.over == "win" and c.s.turn <= p.first + p.turns - 1
		if not ok: bad += 1
		print("%s %s  %s" % ["ok " if ok else "BAD", p.name, say(p, p.solution)])
		if only >= 0:
			var t := Time.get_ticks_msec()
			var b := best(p, 0, 3000000)
			print("  exhaustive: positions %d, distinct winning ends %d, other ends %d, %.1f s; bots leave smart %d greedy %d; line %s" % [b.n, b.wins, b.ends, (Time.get_ticks_msec() - t) / 1000.0, bot(p, "smart"), bot(p, "greedy"), say(p, b.line)])
			print("BEST ", JSON.stringify(b.line))
	print("contracts bad: ", bad)

## After a rules change: find each contract's best line again and set the enemy's HP to exactly that.
func _refit(i: int) -> void:
	var p: Dictionary = DB.read_json("res://game/content/contracts.json")[i]
	var hp0: int = p.foes[0].hp
	var hp := 900
	for pass_ in 4:
		p.foes[0].hp = hp
		var b := best(p, 60, 60000)
		if b.line.is_empty(): break
		var dmg: int = hp - int(b.left)
		if b.left == 0 and pass_ > 0:
			var g := mini(bot(p, "smart"), bot(p, "greedy"))
			print("REFIT ", JSON.stringify({"i": i, "id": p.id, "was": hp0, "hp": hp, "bot_left": g, "line": b.line, "say": say(p, b.line), "n": b.n}))
			return
		hp = dmg
	print("REFIT ", JSON.stringify({"i": i, "id": p.id, "was": hp0, "hp": 0}))
