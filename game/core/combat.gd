class_name Combat
extends RefCounted
## Deterministic battle rules. State is one JSON-safe dictionary of integers, strings and arrays.
## No nodes, clock, input or audio. Callers submit commands through do(); the UI plays back `ev`.

const HAND_CAP := 8
const SPARK_CAP := 9
const GUARD_CAP := 99
const BRIAR_CAP := 12  ## half fades after each harvest; see docs/DECISIONS.md
const FACET_CAP := 6
const IVORY_CAP := 8
const MEM_CAP := {"F": 14, "S": 12}
const ACTION_BUDGET := 400

var s: Dictionary
var ev: Array = []
var streams: Dictionary
var _depth := 0

# ---------------------------------------------------------------- setup
static func start(o: Dictionary) -> Combat:
	var c := Combat.new()
	c.streams = o.streams
	var cards := {}
	var draw: Array = []
	for d in o.deck:
		cards[str(d.iid)] = {"id": d.id, "up": int(d.up)}
		draw.append(str(d.iid))
	c.s = {"v": 1, "rev": 0, "turn": 0, "hero": o.hero, "hp": o.hp, "max_hp": o.max_hp, "hunger": o.hunger, "guard": 0, "spark": 0,
		"surge": 0, "surge_cap": 4, "facet": 0, "ivory": 0, "orbit": 0, "darks": 0, "cards": cards, "draw": draw, "hand": [], "disc": [], "spent": [], "fed": [],
		"foes": [], "ready": null, "pending": null, "next": {}, "powers": [], "regen": [], "lim": {}, "limt": {}, "cnt": {}, "plays": [], "used": {},
		"fed_turn": false, "mem_turn": 0, "mem_count": 0, "wild": 0, "hothouse": 0, "nodecay": 0, "bank": false, "pairs": 0, "struggled": false,
		"pick": null, "frame": null, "over": "", "relics": o.relics.duplicate(), "kind": o.get("kind", "normal"), "rank": o.get("rank", 0),
		"nid": 0, "actions": 0, "stolen": {"F": 0, "S": 0, "T": 0}, "relic_log": {}, "discount": o.get("discount", 0), "penalty": o.get("penalty", 0),
		"open_draw": o.get("open_draw", 0), "open_guard": o.get("open_guard", 0), "teeth": o.get("teeth", []), "lit": "", "lot": "", "tax": "", "tax_next": "", "tax_used": false,
		"weather": 0, "hp_start": o.hp, "goal": o.get("goal", {}),
		"st": {"shell_left": 0, "shell_n": 0, "bites": 0, "mem_wasted": 0, "taken": 0, "blocked": 0, "dealt": 0, "fed": 0, "plays": 0, "mem": 0, "worst": 0, "worst_by": "", "last_by": "", "last_n": 0, "changed": 0},
		"fed_ids": [], "played_ids": {}}
	var eid := 0
	for f in o.foes:
		var def: Dictionary = DB.enemies[f.id]
		var foe := {"eid": eid, "id": f.id, "hp": f.hp, "max": f.get("max", f.hp), "guard": f.get("guard", 0), "power": f.get("power", 0), "briar": f.get("briar", 0), "row": f.get("row", 0), "phase": f.get("phase", 0),
			"half": f.get("half", false), "trio": f.get("trio", false), "tiles": [], "flag": {}}
		if f.has("moves"): foe["moves"] = f.moves
		if f.id == "glassblower": foe.guard = 10
		if f.id == "the_bride_of_thorns": foe.flag["fruit"] = 3
		if f.id == "the_debt_collector" or f.id == "debt_collector": foe.flag["coins"] = 0
		if def.kind != "normal" and c.s.kind == "normal": c.s.kind = def.kind
		c.s.foes.append(foe)
		eid += 1
	c.s["bond"] = DB.bond(c.s.foes.map(func(f): return f.id))
	if o.has("order"):
		c.s.draw = o.order.duplicate()
	elif not o.get("fixed", false):
		Rng.shuffle(c.streams, "deck", c.s.draw)
	c._restat()
	if c.s.hero == "puller": c.s.ivory = 3
	if o.has("hand"):
		c._fixture(o)
	else:
		c._start_turn()
	c._settle()
	return c

## Puzzle and regression fixtures place the exact hand instead of drawing it.
func _fixture(o: Dictionary) -> void:
	s.turn = o.get("turn", 1)
	s.spark = o.get("spark", 3)
	s.guard = o.get("start_guard", 0)
	for k in ["surge", "facet", "ivory", "orbit", "darks"]: s[k] = o.get(k, 0)
	s.ready = o.get("ready", null)
	for iid in o.hand:
		s.hand.append(str(iid))
		s.draw.erase(str(iid))
	for f in s.foes: _reveal(f)
	_foe_rules_turn()

func _restat() -> void:
	var t := {}
	for r in s.relics:
		var d: Dictionary = DB.relics[r].get("stat", {})
		for k in d: t[k] = int(t.get(k, 0)) + int(d[k])
	for p in s.powers:
		var k: String = DB.powers[p.id].stat
		if k != "": t[k] = int(t.get(k, 0)) + int(p.n)
	s["stat"] = t

func stat(k: String) -> int:
	return int(s.stat.get(k, 0))

static func load_state(state: Dictionary, st: Dictionary) -> Combat:
	var c := Combat.new()
	c.s = state
	c.streams = st
	return c

func fork() -> Combat:
	var c := load_state(s.duplicate(true), streams.duplicate())
	c.aside = true
	return c
var aside := false  ## a copy played out to see what would happen

# ---------------------------------------------------------------- queries
func def(iid: String) -> Dictionary: return DB.cards[s.cards[iid].id]
func up(iid: String) -> int: return int(s.cards[iid].up)
func foe(eid: int) -> Dictionary: return s.foes[eid]
func living() -> Array:
	var a := []
	for f in s.foes:
		if f.hp > 0: a.append(f)
	return a
func boss(id: String) -> Variant:
	for f in s.foes:
		if f.id == id and f.hp > 0: return f
	return null

func recyclable() -> int:
	var n := 0
	for z in [s.draw, s.disc, s.hand]:
		for i in z:
			if not s.cards[i].has("temp"): n += 1
	return n

func cost(iid: String) -> int:
	var d := def(iid)
	var c := int(d.cost[up(iid)]) + int(s.used.get(iid, 0))
	if s.tax == d.suit and not s.tax_used: c += 1
	if s.lot == iid: c -= 1
	if int(d.cost[up(iid)]) >= 2 and stat("big_first") > 0 and not s.lim.has("big_first"): c -= 1
	return maxi(0, c)

func suit_matches(card_suit: String, tile_suit: String, iid: String = "") -> bool:
	if any_feeds() or (iid != "" and def(iid).get("motley", false)): return true
	return card_suit == feeds_on(tile_suit)
## Any card at all may be fed right now.
func any_feeds() -> bool: return s.wild > 0 or in_fog()
## In the Weather Seller's fog nothing looks like itself: any card steals any move.
func in_fog() -> bool: return s.weather == 1 and boss("weather_seller") != null
## The suit of card that steals this kind of move right now.
func feeds_on(tile_suit: String) -> String:
	if tile_suit != "T" and s.turn % 2 == 0 and boss("upside_down_king") != null: return "S" if tile_suit == "F" else "F"
	return tile_suit

## What a stolen move becomes. It keeps its size up to the cap, and its owner's keepsake.
## A card that costs nothing is a small meal: the Memory keeps half, rounded up.
func to_memory(k: String, n: int, iid: String = "", from: String = "") -> Dictionary:
	var m := {"k": k, "n": clampi(n, 1, 3) if k == "T" else clampi(n, 0, maxi(1, int(MEM_CAP[k]) + stat("cap_f" if k == "F" else "cap_s")))}
	if iid != "" and small_meal(iid):
		m.n = ceili(m.n / 2.0)
		m["small"] = 1
	if from != "": m["from"] = from
	return m
func small_meal(iid: String) -> bool: return int(def(iid).cost[up(iid)] if def(iid).cost is Array else def(iid).cost) == 0

## What a Memory is worth when it is played, with everything that adds to it.
func mem_total(m: Dictionary) -> int: return int(m.n) + (stat("mem_fang") if m.k == "F" else 0)
func bond() -> String: return s.get("bond", "")
func trait_of(t: Dictionary, k: String) -> bool: return DB.enemies[t.id].get("trait", {}).get("k", "") == k
func trait_n(t: Dictionary) -> int: return int(DB.enemies[t.id].trait.n)

func bite_cost() -> int:
	var n := 5 + stat("feed_loss") - stat("feed_loss_minus") + int(s.penalty) - (2 if s.hero == "puller" else 0)
	return maxi(0, n - (int(s.discount) if n > 0 else 0))

## Why this feed is not allowed, or "" when it is.
func feed_error(iid: String, eid: int, ord: int) -> String:
	if s.over != "": return "The fight is over."
	if s.pick != null: return "Finish choosing a card first."
	if s.fed_turn: return "You have already fed the sun this turn."
	if not s.hand.has(iid): return "That card is not in your hand."
	if s.cards[iid].has("temp"): return "Only cards from your deck can be fed."
	if recyclable() - 1 < 4: return "You need at least four cards left to keep fighting."
	if eid < 0 or eid >= s.foes.size() or foe(eid).hp <= 0: return "That enemy is gone."
	var tiles: Array = foe(eid).tiles
	if ord < 0 or ord >= tiles.size(): return "No such move."
	var t: Dictionary = tiles[ord]
	if t.get("x", "") != "": return "That move is already canceled."
	if t.lock: return "Stitched shut. This move cannot be stolen."
	if not suit_matches(def(iid).suit, t.k, iid): return "Needs a %s card." % DB.SUIT_NAME[feeds_on(t.k)]
	if trait_of(foe(eid), "wary") and foe(eid).flag.get("wary", "") == def(iid).suit: return "It will not fall for the same suit twice running."
	if trait_of(foe(eid), "rope") and ord == 0 and s.plays.size() < trait_n(foe(eid)): return "Make %d plays first, Memories included. Then he lets you near it." % trait_n(foe(eid))
	return ""

func play_error(iid: String, target: int) -> String:
	if s.over != "": return "The fight is over."
	if s.pick != null: return "Finish choosing a card first."
	if not s.hand.has(iid): return "That card is not in your hand."
	if cost(iid) > s.spark: return "Not enough Spark."
	if def(iid).target == "enemy" and (target < 0 or target >= s.foes.size() or foe(target).hp <= 0): return "Choose an enemy."
	return ""

func mem_error(target: int) -> String:
	if s.over != "": return "The fight is over."
	if s.pick != null: return "Finish choosing a card first."
	if s.ready == null: return "No Memory is ready."
	if s.ready.k == "F" and (target < 0 or target >= s.foes.size() or foe(target).hp <= 0): return "Choose an enemy."
	return ""

func legal() -> Array:
	var out := []
	if s.over != "": return out
	if s.pick != null:
		for i in s.pick.from: out.append({"t": "pick", "ids": [i]})
		return out
	var tg := []
	for f in living(): tg.append(f.eid)
	for iid in s.hand:
		if cost(iid) <= s.spark:
			if def(iid).target == "enemy":
				for e in tg: out.append({"t": "play", "iid": iid, "target": e})
			else: out.append({"t": "play", "iid": iid, "target": -1})
	if not s.fed_turn:
		for iid in s.hand:
			for e in tg:
				for o in foe(e).tiles.size():
					if feed_error(iid, e, o) == "": out.append({"t": "feed", "iid": iid, "eid": e, "ord": o})
	if s.ready != null:
		if s.ready.k == "F":
			for e in tg: out.append({"t": "mem", "target": e})
		else: out.append({"t": "mem", "target": -1})
	if recyclable() == 0 and not s.struggled:
		for e in tg: out.append({"t": "struggle", "target": e})
	out.append({"t": "end"})
	return out

# ---------------------------------------------------------------- commands
## Returns "" on success or a player-readable reason. A rejected command changes nothing.
func do(cmd: Dictionary) -> String:
	ev = []
	if cmd.has("rev") and int(cmd.rev) != s.rev: return "Out of date."
	var err := ""
	match cmd.get("t", ""):
		"play": err = play_error(cmd.iid, int(cmd.get("target", -1)))
		"feed": err = feed_error(cmd.iid, int(cmd.eid), int(cmd.ord))
		"mem": err = mem_error(int(cmd.get("target", -1)))
		"pick": err = _pick_error(cmd.get("ids", []))
		"struggle":
			var t := int(cmd.get("target", -1))
			if s.over != "" or s.pick != null or recyclable() > 0 or s.struggled or t < 0 or t >= s.foes.size() or foe(t).hp <= 0: err = "You can only struggle when no cards remain."
		"end":
			if s.over != "": err = "The fight is over."
			elif s.pick != null: err = "Finish choosing a card first."
		_: err = "Unknown command."
	if err != "": return err
	s.rev += 1
	s.actions += 1
	match cmd.t:
		"play": _play(cmd.iid, int(cmd.get("target", -1)))
		"feed": _feed(cmd.iid, int(cmd.eid), int(cmd.ord))
		"mem": _play_memory(int(cmd.get("target", -1)))
		"pick": _pick(cmd.ids)
		"struggle":
			s.struggled = true
			_hit(foe(int(cmd.target)), 4, {"direct": true})
			_settle()
		"end": _end_turn()
	return ""

func _pick_error(ids: Array) -> String:
	if s.pick == null: return "Nothing to choose."
	if ids.size() != int(s.pick.n): return "Choose %d." % s.pick.n
	var seen := {}
	for i in ids:
		if not s.pick.from.has(i) or seen.has(i): return "That card cannot be chosen."
		seen[i] = true
	return ""

func _play(iid: String, target: int) -> void:
	var d := def(iid)
	var price := cost(iid)
	if s.tax == d.suit and not s.tax_used:
		s.tax_used = true
		if boss("the_noon_regent") != null and _blunt(boss("the_noon_regent"), 5): ev.append({"k": "rule", "eid": boss("the_noon_regent").eid, "text": "Tax paid"})
	if int(d.cost[up(iid)]) >= 2 and stat("big_first") > 0: s.lim["big_first"] = 1
	s.spark -= price
	s.hand.erase(iid)
	if s.lot == iid: s.lot = ""
	s.used[iid] = int(s.used.get(iid, 0)) + 1
	s.st.plays += 1
	s.played_ids[d.id] = int(s.played_ids.get(d.id, 0)) + 1
	ev.append({"k": "play", "iid": iid, "id": d.id, "suit": d.suit, "target": target, "cost": price})
	_begin({"iid": iid, "id": d.id, "suit": d.suit, "up": up(iid), "target": target, "zero": price == 0, "mem": false}, d.fx)

func _play_memory(target: int) -> void:
	var m: Dictionary = s.ready
	s.ready = null
	var n := mem_total(m)
	var fx: Array
	match m.k:
		"F": fx = [{"op": "deal", "n": [n, n]}]
		"S": fx = [{"op": "guard", "n": [n, n]}]
		_: fx = [{"op": "draw", "n": [n, n]}, {"op": "spark", "n": [1, 1]}]
	if m.has("from") and not m.has("small"): fx = fx + DB.enemies[m.from].get("gift", [])
	s.st.mem += 1
	ev.append({"k": "memory", "suit": m.k, "n": n, "target": target, "from": m.get("from", "")})
	_begin({"iid": "", "id": "", "suit": m.k, "up": 0, "target": target, "zero": false, "mem": true}, fx)

func _begin(ctx: Dictionary, fx: Array) -> void:
	ctx.merge({"phase": s.orbit, "edge": 0, "spent": 0, "landed": 0, "killed": false, "steps": 1, "enter": -1, "direct": true, "prev": s.plays[-1] if s.plays.size() > 0 else ""})
	if s.hero == "astronomer":
		if s.orbit == 0: _guard(2 + 0)
		elif s.orbit == 1: ctx.edge += 2 + stat("noon_edge")
	if ctx.suit == "F" and boss("mother_of_tides") != null and s.turn % 2 == 0 and not s.limt.has("tide"):
		s.limt["tide"] = 1
		ctx.edge += 3
	_trigger("preplay", ctx)
	s.frame = {"ctx": ctx, "fx": fx, "i": 0}
	_run()

func _run() -> void:
	while s.frame != null and s.pick == null:
		var f: Dictionary = s.frame
		if s.hp <= 0: break
		if f.i >= f.fx.size():
			s.frame = null
			_finish(f.ctx)
			break
		var e: Dictionary = f.fx[f.i]
		f.i += 1
		_op(e, f.ctx)
	if s.pick == null: _settle()

func _finish(ctx: Dictionary) -> void:
	if int(ctx.get("sting", 0)) > 0: _lose(ctx.sting, "Spines")
	if ctx.iid != "":
		var d: Dictionary = DB.cards[ctx.id]
		s.limt["cards"] = int(s.limt.get("cards", 0)) + 1
		var shears = null
		for f in living(): if trait_of(f, "cutback") and s.limt.cards == trait_n(f): shears = f
		if shears != null and not d.get("burn", false): ev.append({"k": "rule", "eid": shears.eid, "text": "Cut back"})
		if d.get("burn", false) or shears != null:
			if s.cards[ctx.iid].has("temp"): s.cards.erase(ctx.iid)
			else: s.spent.append(ctx.iid)
			ev.append({"k": "burn", "iid": ctx.iid})
			_trigger("burn", ctx)
		else: s.disc.append(ctx.iid)
		if s.lit != "" and s.lit == ctx.id:
			var fh = boss("the_first_hunger")
			if fh != null:
				s.lit = ""
				ev.append({"k": "rule", "eid": fh.eid, "text": "The tooth cracks"})
				_hit(fh, 8, {})
	if s.hero == "astronomer":
		if ctx.phase == 2:
			s.darks += 1
			if s.darks % 3 == 0: _draw(1)
		var before := int(s.orbit)
		s.orbit = ctx.enter if ctx.enter >= 0 else posmod(s.orbit + ctx.steps, 3)
		ev.append({"k": "orbit", "from": before, "to": s.orbit})
	s.plays.append(ctx.suit)
	var total := int(s.cnt.get("plays", 0)) + 1
	s.cnt["plays"] = total
	if ctx.suit == "F": s.cnt["fang_turn"] = 1
	if s.hero == "mirror" and ctx.prev != "" and ctx.prev != ctx.suit and s.pairs < 1 + stat("pair_limit"):
		s.pairs += 1
		_facet(1)
		_trigger("pair", ctx)
	_trigger("play", ctx)
	if ctx.mem:
		s.mem_turn += 1
		s.mem_count += 1
		_trigger("mem", ctx)
		var j = boss("longshore_judge")
		if j != null and s.mem_turn == 1: _foe_guard(j, 3, "Objection")
		var b = boss("the_bride_of_thorns")
		if b != null and s.mem_turn == 1 and int(b.flag.fruit) > 0:
			b.flag.fruit -= 1
			ev.append({"k": "rule", "eid": b.eid, "text": "A fruit falls"})
			_hit(b, 6, {})
		if boss("postmistress") != null and s.mem_turn == 1:
			_make("brine", "disc")
			ev.append({"k": "rule", "eid": boss("postmistress").eid, "text": "Returned to sender"})
	if s.plays.size() == 4:
		for f in living(): if trait_of(f, "hurry"): _foe_guard(f, trait_n(f), "Hurried")
	for f in living():
		if trait_of(f, "harmony") and not s.limt.has("harmony%d" % f.eid) and s.plays.has("F") and s.plays.has("S") and s.plays.has("T"):
			s.limt["harmony%d" % f.eid] = 1
			_stop_last(f, "In harmony")
		if trait_of(f, "clockwork"):
			if ctx.suit == "S": _blunt(f, trait_n(f))
			elif ctx.suit == "F": _blunt(f, -1)
	if s.plays.size() == 4 and boss("grandfather_winch") != null: _foe_guard(boss("grandfather_winch"), 5, "Ratchet")
	if ctx.prev == ctx.suit and boss("drowned_librarian") != null and not s.limt.has("hush"):
		s.limt["hush"] = 1
		_foe_power(boss("drowned_librarian"), 2, "Hush")
	var l = boss("unsent_letter")
	if l != null and ctx.suit == "T":
		l.flag["folds"] = int(l.flag.get("folds", 0)) + 1
		ev.append({"k": "rule", "eid": l.eid, "text": "Fold %d of 3" % l.flag.folds})
		if l.flag.folds >= 3:
			l.flag.folds = 0
			l.guard = 0
			_hit(l, 10, {})

func _settle() -> void:
	if s.over != "": return
	if s.hp <= 0:
		s.hp = 0
		s.over = "loss"
		s.pick = null
		s.frame = null
		ev.append({"k": "over", "win": false})
	elif living().is_empty():
		s.over = "win"
		s.pick = null
		s.frame = null
		ev.append({"k": "over", "win": true, "hp": s.hp})

# ---------------------------------------------------------------- effects
func _cond(c: String, ctx: Dictionary) -> bool:
	var t: Dictionary = foe(ctx.target) if ctx.target >= 0 else {}
	match c:
		"fed": return s.fed_turn
		"unfed": return not s.fed_turn
		"mem_ready": return s.ready != null
		"mem_played": return s.mem_turn > 0
		"guard": return s.guard > 0
		"tguard": return not t.is_empty() and t.guard > 0
		"tbriar": return not t.is_empty() and t.briar > 0 and t.hp > 0
		"field": return _src("field", ctx) > 0
		"low": return s.hp * 2 <= s.max_hp
		"small": return recyclable() + (1 if ctx.iid != "" else 0) <= 6
		"kill": return ctx.killed
		"combo": return ctx.prev != "" and ctx.prev != ctx.suit
		"prevF": return ctx.prev == "F"
		"prevS": return ctx.prev == "S"
		"prevT": return ctx.prev == "T"
		"play3": return s.plays.size() == 2
		"landed2": return ctx.landed >= 2
		"spent": return ctx.spent > 0
		"surge2": return s.surge >= 2
		"surge3": return s.surge >= 3
		"facet3": return s.facet >= 3
		"hungry": return s.hunger >= 1
		"hunger2": return s.hunger >= 2
		"dawn": return ctx.phase == 0
		"noon": return ctx.phase == 1
		"dark": return ctx.phase == 2
	push_error("unknown condition " + c)
	return false

func _src(k: String, ctx: Dictionary, t: Dictionary = {}) -> int:
	match k:
		"surge": return s.surge
		"facet": return s.facet
		"ivory": return s.ivory
		"hunger": return s.hunger
		"guard": return s.guard
		"tbriar":
			var x: Dictionary = t if not t.is_empty() else (foe(ctx.target) if ctx.target >= 0 else {})
			return 0 if x.is_empty() else int(x.briar)
		"field":
			var n := 0
			for f in living(): n += f.briar
			return n
		"spent": return ctx.spent
		"landed": return ctx.landed
		"plays": return s.plays.size()
		"fedcount": return s.fed.size()
		"darks": return s.darks
		"enemies": return living().size()
	return 0

func _val(e: Dictionary, ctx: Dictionary, t: Dictionary = {}) -> int:
	var u: int = ctx.get("up", 0)
	var n: int = e.n[u] if e.has("n") else 0
	if e.has("src"):
		var add: int = int(e.per[u]) * _src(e.src, ctx, t)
		n += mini(add, int(e.cap)) if e.has("cap") else add
	if e.has("bif") and _cond(e.bif, ctx): n += int(e.bonus[u])
	if ctx.has("N") and e.has("N"): n = ctx.N
	return n

func _op(e: Dictionary, ctx: Dictionary) -> void:
	if e.has("if") and not _cond(e["if"], ctx): return
	var n := _val(e, ctx)
	match e.op:
		"deal":
			var hits := int(e.get("hits", 1))
			if e.has("hif") and not _cond(e.hif, ctx): hits = 1
			if e.has("hits_src"): hits = 1 + _src(e.hits_src, ctx)
			var ts := _targets(e, ctx)
			for h in hits:
				for t in ts:
					if t.hp <= 0: continue
					var amt := _val(e, ctx, t) + int(ctx.edge)
					ctx.edge = 0
					ctx.landed += 1
					_hit(t, amt, ctx)
		"hurt":
			if e.get("all", false):
				for t in living(): _hit(t, n, {})
			elif not living().is_empty(): _hit(living()[0], n, {})
		"wound":
			for t in living():
				t.hp = maxi(1, t.hp - n)
				ev.append({"k": "dmg", "eid": t.eid, "n": n, "blocked": 0, "hp": t.hp})
		"riposte":
			if ctx.target >= 0 and foe(ctx.target).hp > 0: _hit(foe(ctx.target), n, {})
		"guard": _guard(n - (stat("shell_minus") if ctx.get("suit", "") == "S" and ctx.get("direct", false) and not ctx.get("mem", false) else 0) + _tide_shell(ctx))
		"heal":
			var h := mini(n, s.max_hp - s.hp)
			if h > 0:
				s.hp += h
				ev.append({"k": "heal", "n": h})
		"draw": _draw(n)
		"spark": _spark(n)
		"next":
			s.next[e.what] = int(s.next.get(e.what, 0)) + n
			ev.append({"k": "next", "what": e.what, "n": n})
		"regen": s.regen.append({"what": e.what, "n": n, "turns": int(e.turns[ctx.get("up", 0)])})
		"surge": _surge(n)
		"surgecap": s.surge_cap += n
		"facet": _facet(n)
		"ivory": _ivory(n)
		"briar":
			if e.get("all", false):
				for t in living(): _briar(t, n)
			elif e.get("left", false):
				if not living().is_empty(): _briar(living()[0], n)
			elif ctx.target >= 0: _briar(foe(ctx.target), n)
		"briardouble":
			for t in living():
				if t.briar > 0: _briar(t, t.briar)
		"spend":
			var have := _src(e.what, ctx) if e.what != "briar" else (int(foe(ctx.target).briar) if ctx.target >= 0 else 0)
			var use := mini(have, n)
			if e.what == "briar":
				foe(ctx.target).briar -= use
				ev.append({"k": "briar", "eid": ctx.target, "n": -use})
			else:
				s[e.what] -= use
				ev.append({"k": "res", "what": e.what, "n": -use})
			ctx.spent = use
			if e.what == "surge" and use > 0: _trigger("spend_surge", ctx, use)
		"orbit": ctx.steps += n
		"hold": ctx.steps = 0
		"back": ctx.steps = -1
		"enter": ctx.enter = int(e.phase)
		"wild":
			s.wild += 1
			ev.append({"k": "note", "text": "Next Feed takes any suit"})
		"recall":
			if s.ready == null and s.pending != null:
				s.ready = s.pending
				s.pending = null
				ev.append({"k": "ready"})
		"memup":
			if s.ready != null and s.ready.k != "T":
				s.ready.n = int(s.ready.n) + n
				ev.append({"k": "ready"})
		"blunt":
			for t in _targets(e, ctx): _blunt(t, n)
		"still":
			if s.fed_turn: return
			if not s.has("still"): s["still"] = []
			s.still.append({"fx": e.fx, "up": int(ctx.get("up", 0))})
			ev.append({"k": "still"})
		"blunt_first":
			for t in living():
				if _blunt(t, n): break
		"unpower":
			for t in living(): t.power = maxi(0, t.power - n)
		"power":
			s.powers.append({"id": e.id, "n": n})
			_restat()
			ev.append({"k": "power", "id": e.id, "n": n})
		"hothouse": s.hothouse += n
		"nodecay": s.nodecay += n
		"bank": s.bank = true
		"edge": ctx.edge += n
		"hunger":
			if n > 0:
				for i in n: _hunger()
			elif s.hunger > 0:
				s.hunger = maxi(0, s.hunger + n)
				ev.append({"k": "hunger", "n": s.hunger, "cool": true})
		"losehp": _lose(n, DB.relics[_by].name if _by != "" else (def(ctx.iid).name if ctx.get("iid", "") != "" else "Your own card"), true)
		"bleed":
			var cut := mini(n, int(s.hp) - 1)
			s.hp -= cut
			if cut > 0: ev.append({"k": "lose", "n": cut, "why": DB.relics[_by].name if _by != "" else (def(ctx.iid).name if ctx.get("iid", "") != "" else "Your own card")})
		"make":
			for i in n: _make(e.id, "hand")
		"discard", "burnhand", "recover":
			if n <= 0 or living().is_empty(): return
			var from: Array = (s.disc if e.op == "recover" else s.hand).duplicate()
			if from.is_empty(): return
			var want := mini(n, from.size())
			if from.size() == want: _picked(e.op, from)
			else: s.pick = {"kind": e.op, "n": want, "from": from}
		_: push_error("unknown op " + str(e.op))

func _tide_shell(ctx: Dictionary) -> int:
	if ctx.get("suit", "") == "S" and s.turn % 2 == 1 and boss("mother_of_tides") != null and not s.limt.has("tide"):
		s.limt["tide"] = 1
		return 3
	return 0

func _pick(ids: Array) -> void:
	var kind: String = s.pick.kind
	s.pick = null
	_picked(kind, ids)
	_run()

func _picked(kind: String, ids: Array) -> void:
	for i in ids:
		match kind:
			"discard":
				s.hand.erase(i)
				if s.cards[i].has("temp") and def(i).get("junk", false) == false: s.cards.erase(i)
				else: s.disc.append(i)
				ev.append({"k": "discard", "iid": i})
			"burnhand":
				s.hand.erase(i)
				if s.cards[i].has("temp"): s.cards.erase(i)
				else: s.spent.append(i)
				ev.append({"k": "burn", "iid": i})
				_trigger("burn", {"target": -1})
			"recover":
				if s.hand.size() < HAND_CAP:
					s.disc.erase(i)
					s.hand.append(i)
					ev.append({"k": "draw", "iid": i, "from": "disc"})

func _targets(e: Dictionary, ctx: Dictionary) -> Array:
	if e.get("all", false): return living()
	if e.get("others", false):
		var o := []
		for f in living():
			if f.eid != ctx.target: o.append(f)
		return o
	if ctx.target >= 0 and foe(ctx.target).hp > 0: return [foe(ctx.target)]
	return []

func _hit(t: Dictionary, amt: int, ctx: Dictionary) -> void:
	if t.hp <= 0: return
	amt = maxi(0, amt)
	if ctx.get("direct", false):
		s.limt["struck%d" % t.eid] = 1
		if bond() == "front" and t.eid != 0 and s.foes[0].hp > 0: amt = maxi(0, amt - 3)
		if trait_of(t, "float") and not s.limt.has("float%d" % t.eid):
			s.limt["float%d" % t.eid] = 1
			amt = ceili(amt / 2.0)
		if trait_of(t, "spines") and ctx.get("suit", "") == "F" and ctx.get("iid", "") != "" and not s.limt.has("spines%d" % t.eid):
			s.limt["spines%d" % t.eid] = 1
			ctx["sting"] = int(ctx.get("sting", 0)) + trait_n(t)
		if trait_of(t, "duel") and ctx.get("suit", "") == "F" and ctx.get("iid", "") != "" and not ctx.has("dueled%d" % t.eid):
			ctx["dueled%d" % t.eid] = 1
			s.limt["duel%d" % t.eid] = int(s.limt.get("duel%d" % t.eid, 0)) + 1
		if trait_of(t, "wobble") and amt > 0 and amt <= 5: _blunt(t, trait_n(t))
		if trait_of(t, "melts") and amt > 0:
			var ran := false
			for x in t.tiles: if x.k == "S" and x.get("x", "") == "" and x.n > 0:
				x.n = maxi(0, x.n - trait_n(t))
				ran = true
			if ran: ev.append({"k": "blunt", "eid": t.eid, "n": trait_n(t)})
		if trait_of(t, "swarm"):
			if s.limt.has("swarm%d" % t.eid): amt += trait_n(t)
			s.limt["swarm%d" % t.eid] = 1
		if trait_of(t, "stagger") and amt >= trait_n(t) and not s.limt.has("stagger%d" % t.eid):
			s.limt["stagger%d" % t.eid] = 1
			_stop_last(t, "Staggered")
	var g := mini(int(t.guard), amt)
	var had := int(t.guard)
	t.guard -= g
	if g > 0 and t.guard == 0 and trait_of(t, "shellback") and not s.limt.has("thaw%d" % t.eid):
		s.limt["thaw%d" % t.eid] = 1
		s.next["spark"] = int(s.next.get("spark", 0)) + 1
		ev.append({"k": "rule", "eid": t.eid, "text": "It cracks. +1 Spark next turn"})
	var hurt := mini(amt - g, int(t.hp))
	var was := int(t.hp)
	if hurt > 0 and was - hurt < hp_floor(t):
		hurt = maxi(0, was - hp_floor(t))
		if not s.limt.has("holds%d" % t.eid):
			s.limt["holds%d" % t.eid] = 1
			ev.append({"k": "holds", "eid": t.eid})
	t.hp -= hurt
	var hatch: bool = t.hp <= 0 and trait_of(t, "egg") and not t.flag.has("egg")
	if hatch:
		t.flag["egg"] = 1
		t.hp = trait_n(t)
	s.st.dealt += hurt
	ev.append({"k": "dmg", "eid": t.eid, "n": hurt, "blocked": g, "hp": t.hp, "suit": ctx.get("suit", "")})
	if hatch: ev.append({"k": "rule", "eid": t.eid, "text": "The egg hatches"})
	if hurt > 0: t.flag["hurt"] = 1
	if had > 0 and t.guard == 0:
		if t.id == "glassblower" and ctx.get("direct", false) and not t.flag.has("broken"):
			t.flag["broken"] = 1
			ev.append({"k": "rule", "eid": t.eid, "text": "The casing shatters"})
			_draw(1)
		if trait_of(t, "husk") and t.hp > 0 and ctx.get("direct", false) and not s.limt.has("husk%d" % t.eid):
			s.limt["husk%d" % t.eid] = 1
			ev.append({"k": "rule", "eid": t.eid, "text": "The husk splits"})
			_make("shard", "hand")
		if t.id == "excavator" and t.hp > 0 and not s.limt.has("undermined"):
			s.limt["undermined"] = 1
			ev.append({"k": "rule", "eid": t.eid, "text": "Undermined"})
			_hit(t, 8, {})
	if t.id == "ninefold_lion" and t.hp > 0:
		for q in [75, 50, 25]:
			if was * 100 > t.max * q and t.hp * 100 <= t.max * q:
				t.flag["mane"] = int(t.flag.get("mane", 0)) + 1
				ev.append({"k": "rule", "eid": t.eid, "text": "A mane tears away"})
	if t.hp <= 0:
		if ctx.has("killed"): ctx.killed = true
		t.tiles = []
		t.guard = 0
		t.briar = 0
		ev.append({"k": "die", "eid": t.eid})
		if trait_of(t, "parting"):
			var pg := mini(s.guard, trait_n(t))
			var ph := mini(trait_n(t) - pg, maxi(0, s.hp - 1))
			s.guard -= pg
			s.hp -= ph
			s.st.taken += ph
			s.st.blocked += pg
			ev.append({"k": "rule", "eid": t.eid, "text": "One last blow"})
			ev.append({"k": "hurt", "eid": t.eid, "n": ph, "blocked": pg, "hp": s.hp, "guard": s.guard})
		if bond() == "nerve": for f in living(): _stop_last(f, "Lost Nerve")
		if bond() == "avenge": for f in living(): _foe_power(f, 3, "Blood Price")
		_trigger("kill", {"target": -1})

func _guard(n: int) -> void:
	if n <= 0: return
	var was := int(s.guard)
	s.guard = mini(GUARD_CAP, s.guard + n)
	ev.append({"k": "guard", "n": s.guard - was, "over": n - (s.guard - was)})
	if s.hero == "breakwater" and s.guard >= 5 and not s.limt.has("breakwater"):
		s.limt["breakwater"] = 1
		_surge(1)
	for f in living(): if trait_of(f, "copy") and not s.limt.has("copy%d" % f.eid):
		s.limt["copy%d" % f.eid] = 1
		_foe_guard(f, n / 2, "Carbon copy")
	_trigger("guard", {"target": -1, "amount": n})

func _surge(n: int) -> void:
	var g := mini(n, s.surge_cap - s.surge)
	if g > 0:
		s.surge += g
		ev.append({"k": "res", "what": "surge", "n": g})
func _facet(n: int) -> void:
	var g := mini(n, FACET_CAP - s.facet)
	if g > 0:
		s.facet += g
		ev.append({"k": "res", "what": "facet", "n": g})
func _ivory(n: int) -> void:
	var g := mini(n, IVORY_CAP - s.ivory)
	if g > 0:
		s.ivory += g
		ev.append({"k": "res", "what": "ivory", "n": g})
		_trigger("ivory", {"target": -1})
func _spark(n: int) -> void:
	var g := clampi(n, -int(s.spark), SPARK_CAP - s.spark)
	s.spark += g
	if g != 0: ev.append({"k": "spark", "n": g})
func _briar(t: Dictionary, n: int) -> void:
	if t.hp <= 0: return
	var g := mini(n, BRIAR_CAP - int(t.briar))
	t.briar += g
	ev.append({"k": "briar", "eid": t.eid, "n": g, "over": n - g})
func _foe_guard(t: Dictionary, n: int, why: String = "") -> void:
	if t.hp <= 0 or n <= 0: return
	t.guard = mini(GUARD_CAP, t.guard + n)
	ev.append({"k": "fguard", "eid": t.eid, "n": n, "text": why})
func _foe_power(t: Dictionary, n: int, why: String = "") -> void:
	if t.hp <= 0 or n <= 0: return
	t.power += n
	ev.append({"k": "fpower", "eid": t.eid, "n": n, "text": why})
func _blunt(t: Dictionary, n: int) -> bool:
	for x in t.tiles:
		if x.k == "F" and x.get("x", "") == "" and x.n > 0:
			x.n = maxi(0, x.n - n)
			ev.append({"k": "blunt" if n >= 0 else "sharpen", "eid": t.eid, "n": absi(n)})
			return true
	return false

## Its last move still to come is called off. Nothing was fed, so there is no Memory in it.
func _stop_last(t: Dictionary, why: String) -> bool:
	for i in range(t.tiles.size() - 1, -1, -1):
		if t.tiles[i].get("x", "") == "":
			t.tiles[i]["x"] = "blocked"
			ev.append({"k": "rule", "eid": t.eid, "text": why})
			return true
	return false

func _draw(n: int) -> void:
	for i in n:
		if s.hand.size() >= HAND_CAP:
			ev.append({"k": "note", "text": "Hand is full"})
			return
		if s.draw.is_empty():
			if s.disc.is_empty(): return
			s.draw = s.disc
			s.disc = []
			Rng.shuffle(streams, "deck", s.draw)
			ev.append({"k": "shuffle"})
			_trigger("shuffle", {"target": -1})
		var c: String = s.draw.pop_front()
		s.hand.append(c)
		ev.append({"k": "draw", "iid": c, "from": "draw"})

func _make(id: String, zone: String) -> void:
	var iid := "t%d" % s.nid
	s.nid += 1
	s.cards[iid] = {"id": id, "up": 0, "temp": 1}
	if zone == "hand" and s.hand.size() < HAND_CAP: s.hand.append(iid)
	elif zone == "top": s.draw.push_front(iid)
	else: s.disc.append(iid)
	ev.append({"k": "make", "iid": iid, "zone": zone})

var _by := ""  ## the relic whose effect is being carried out
func _lose(n: int, why: String, own: bool = false) -> void:
	if n <= 0: return
	var was := int(s.hp)
	s.hp = maxi(0, s.hp - n)
	s.st.last_by = why
	s.st["last_own"] = own
	s.st.last_n = n
	ev.append({"k": "lose", "n": n, "why": why})
	_half(was)

func _half(was: int) -> void:
	if s.hp > 0 and was * 2 > s.max_hp and s.hp * 2 <= s.max_hp: _trigger("half", {"target": -1})

func _hunger() -> void:
	if s.hp <= 0: return
	s.hunger += 1
	if s.hunger < 3:
		ev.append({"k": "hunger", "n": s.hunger})
		return
	s.hunger = 0
	var n := bite_cost()
	if s.discount > 0:
		s.discount = 0
		s["discount_used"] = 1
	s.st.bites += 1
	ev.append({"k": "bite", "n": n})
	_lose(n, "The sun's bite")
	if s.hp > 0: _trigger("bite", {"target": -1})

# ---------------------------------------------------------------- feeding
func _feed(iid: String, eid: int, ord: int) -> void:
	var t := foe(eid)
	var tile: Dictionary = t.tiles[ord]
	var d := def(iid)
	s.hand.erase(iid)
	if s.lot == iid: s.lot = ""
	if trait_of(t, "cling") and not t.flag.has("cling"):
		t.flag["cling"] = 1
		s.disc.append(iid)
		ev.append({"k": "rule", "eid": eid, "text": "The card comes back"})
	else: s.fed.append(iid)
	s.fed_ids.append(d.id)
	tile["x"] = "stolen"
	s.fed_turn = true
	s["still"] = []
	if s.wild > 0 and d.suit != tile.k and not in_fog(): s.wild = 0
	s.st.fed += 1
	s.stolen[tile.k] += 1
	s.pending = to_memory(tile.k, tile.n, iid, t.id)
	ev.append({"k": "feed", "iid": iid, "eid": eid, "ord": ord, "suit": tile.k, "n": s.pending.n, "was": tile.n, "kept": s.disc.has(iid)})
	if s.lit != "" and s.lit == d.id and boss("the_first_hunger") != null:
		s.hunger = maxi(0, s.hunger - 1)
		s.lit = ""
	_hunger()
	if s.hp <= 0:
		_settle()
		return
	if s.hero == "gardener": _briar(t, 1)
	if s.hero == "puller": _ivory(3 if s.hunger == 0 else s.hunger)
	_trigger("feed", {"target": eid, "suit": d.suit, "iid": iid})
	for f in living(): if trait_of(f, "jealous"): _foe_power(f, trait_n(f), "Jealous")
	if trait_of(t, "brine"): _make("brine", "disc")
	if t.hp > 0 and t.has("tiles"): _stolen_from(t, tile, ord, d.suit)
	if bond() == "cover" or bond() == "rope":
		for f in living():
			if f.eid != eid and _blunt(f, 3 if bond() == "rope" else -3) and bond() == "rope": ev.append({"k": "rule", "eid": f.eid, "text": "The rope goes tight"})
	var dc = boss("debt_collector")
	if dc != null: dc.flag.coins = int(dc.flag.get("coins", 0)) + 1
	if t.id == "horizon_engine" and tile.k == "T" and t.hp > 0:
		t.power = maxi(0, t.power - 3)
		ev.append({"k": "rule", "eid": t.eid, "text": "Gears slip"})
	if t.id == "the_city_that_swims":
		t.flag["w" + tile.k] = 1
		if not t.flag.has("lit") and t.flag.has("wF") and t.flag.has("wS") and t.flag.has("wT"):
			t.flag["lit"] = 1
			ev.append({"k": "rule", "eid": t.eid, "text": "Every window is lit"})
	_settle()

## What a theft does to the rest of its victim's turn, and to its next one.
func _stolen_from(t: Dictionary, tile: Dictionary, ord: int, suit: String) -> void:
	t.flag.erase("ripe")
	if trait_of(t, "wary"): t.flag["wary"] = suit
	if trait_of(t, "bill"): t.flag["bill"] = maxi(1, int(tile.n) / 2)
	for i in t.tiles.size():
		var x: Dictionary = t.tiles[i]
		if i == ord or x.get("x", "") != "": continue
		if trait_of(t, "turncoat") and x.k != "T":
			x.k = "S" if x.k == "F" else "F"
			ev.append({"k": "turned", "eid": t.eid, "ord": i, "suit": x.k})
		if trait_of(t, "knot") and x.k != "T":
			x.n = maxi(0, x.n + (trait_n(t) if i < ord else -trait_n(t)))
			ev.append({"k": "sharpen" if i < ord else "blunt", "eid": t.eid, "n": trait_n(t)})

# ---------------------------------------------------------------- triggers
func _trigger(on: String, ctx: Dictionary, times: int = 1) -> void:
	if _depth > 6: return
	_depth += 1
	for r in s.relics.duplicate():
		var ts: Array = DB.relics[r].get("t", [])
		for i in ts.size(): _fire(ts[i], "%s:%d" % [r, i], on, ctx, times, 0, r)
	for p in s.powers.duplicate():
		for tr in DB.powers[p.id].t: _fire(tr, "", on, ctx, times, int(p.n), "")
	_depth -= 1

func _fire(tr: Dictionary, key: String, on: String, ctx: Dictionary, times: int, n: int, relic: String) -> void:
	if tr.on != on or s.hp <= 0: return
	if tr.has("suit") and ctx.get("suit", "") != tr.suit: return
	if tr.has("turn") and s.turn != tr.turn: return
	if tr.has("nth") and s.plays.size() != tr.nth: return
	if tr.has("count") and int(s.cnt.get("plays", 0)) != tr.count: return
	if tr.has("min") and int(ctx.get("amount", 0)) < tr.min: return
	if tr.has("hunger") and s.hunger < tr.hunger: return
	if tr.has("zero") and (not ctx.get("zero", false) or ctx.get("mem", false)): return
	if tr.has("phase") and (s.hero != "astronomer" or int(ctx.get("phase", -1)) != tr.phase): return
	if tr.has("nofed") and s.fed_turn: return
	if tr.has("nofang") and s.cnt.has("fang_turn"): return
	if tr.has("big") and s.kind == "normal": return
	if tr.get("lim", "") == "combat":
		if s.lim.has(key): return
		s.lim[key] = 1
	elif tr.get("lim", "") == "turn":
		if s.limt.has(key): return
		s.limt[key] = 1
	if tr.has("every"):
		s.cnt[key] = int(s.cnt.get(key, 0)) + 1
		if s.cnt[key] % int(tr.every) != 0: return
	if relic != "":
		s.relic_log[relic] = int(s.relic_log.get(relic, 0)) + 1
		ev.append({"k": "relic", "id": relic})
	var c: Dictionary = ctx if on == "preplay" else {"target": ctx.get("target", -1), "up": 0, "iid": "", "suit": "", "spent": 0, "landed": 0, "killed": false, "edge": 0, "phase": -1, "prev": ""}
	if n > 0: c["N"] = n
	var was := _by
	_by = relic
	for k in (times if tr.has("times") else 1):
		for e in tr.fx: _op(e, c)
	_by = was
	c.erase("N")

# ---------------------------------------------------------------- turn flow
func _end_turn() -> void:
	ev.append({"k": "end"})
	s.st["spare"] = ""
	for i in s.hand: if def(i).suit == "S" and cost(i) <= s.spark and not def(i).get("junk", false): s.st.spare = def(i).name
	if not aside: _regret()
	if s.hero == "mirror" and not s.bank and stat("facet_bank") == 0:
		var f := mini(2, s.facet)
		if f > 0:
			s.facet -= f
			ev.append({"k": "res", "what": "facet", "n": -f})
			for i in f: _guard(3 + stat("facet_guard"))
	# What was set aside for a turn without a Feed is paid out now, or not at all.
	if not s.fed_turn:
		for q in s.get("still", []):
			ev.append({"k": "still_paid"})
			_op(q.fx, {"target": -1, "up": q.up, "iid": "", "suit": "", "spent": 0, "landed": 0, "killed": false, "edge": 0, "phase": -1, "prev": ""})
	s["still"] = []
	_trigger("end", {"target": -1})
	if not s.fed_turn:
		for f in living(): if trait_of(f, "manners"): _guard(trait_n(f))
	if boss("the_last_shadow") != null and s.turn % 2 == 0 and s.mem_turn == 0:
		ev.append({"k": "rule", "eid": boss("the_last_shadow").eid, "text": "The pact is kept"})
		_guard(6)
	for f in living():
		if trait_of(f, "duel") and int(s.limt.get("duel%d" % f.eid, 0)) == 1 and _blunt(f, trait_n(f)): ev.append({"k": "rule", "eid": f.eid, "text": "A fair duel"})
		if trait_of(f, "even") and s.plays.size() % 2 == 0 and _blunt(f, trait_n(f)): ev.append({"k": "rule", "eid": f.eid, "text": "Off his reckoning"})
		if bond() == "slight" and not s.limt.has("struck%d" % f.eid) and _blunt(f, -3): ev.append({"k": "rule", "eid": f.eid, "text": "Overlooked"})
		if trait_of(f, "stare") and s.hand.size() > 0: _blunt(f, -trait_n(f) * s.hand.size())
		if trait_of(f, "fare") and s.spark > 0 and _blunt(f, trait_n(f)): ev.append({"k": "rule", "eid": f.eid, "text": "Fare paid"})
		if trait_of(f, "ripen") and not f.tiles.any(func(x): return x.get("x", "") == "stolen"): f.flag["ripe"] = mini(4, int(f.flag.get("ripe", 0)) + 1)
	var sl = boss("sleepless")
	if sl != null: _foe_power(sl, mini(3, s.spark), "Insomnia")
	var au = boss("auctioneer")
	if au != null and s.lot != "" and s.hand.has(s.lot): _foe_power(au, 1, "Sold")
	s.lot = ""
	if s.ready != null:
		s.ready = null
		s.st.mem_wasted += 1
		ev.append({"k": "expire"})
		if boss("longshore_judge") != null: _foe_power(boss("longshore_judge"), 1, "Contempt")
		_trigger("expire", {"target": -1})
		if s.hp <= 0:
			_settle()
			return
	if living().is_empty():
		_settle()
		return
	var fl = boss("the_dry_fleet")
	if fl != null and fl.flag.has("broad") and s.guard >= 8:
		var x: Dictionary = fl.tiles[int(fl.flag.broad)]
		if x.get("x", "") == "":
			x["x"] = "blocked"
			ev.append({"k": "rule", "eid": fl.eid, "text": "Broadside broken"})
	for i in s.hand:
		if s.hp > 0 and def(i).has("hold"): _lose(int(def(i).hold), def(i).name)
	if s.hp <= 0:
		_settle()
		return
	if not (s.turn == 1 and stat("keep_turn1") > 0):
		var keep := []
		for i in s.hand:
			if def(i).get("keep", false): keep.append(i)
			else: s.disc.append(i)
		s.hand = keep
	ev.append({"k": "discard_hand"})
	for t in living():
		if t.id == "keel_eater" and t.guard >= 3: _foe_power(t, mini(3, int(t.guard) / 3), "Swallowed armor")
	for t in living():
		if t.briar <= 0: continue
		for i in (2 if s.hothouse > 0 else 1):
			if t.hp <= 0: break
			var b := int(t.briar)
			ev.append({"k": "thorn", "eid": t.eid})
			_hit(t, b, {})
			_trigger("briar", {"target": -1})
		if t.hp > 0 and s.nodecay == 0:
			t.briar = int(t.briar) / 2
	for t in living(): t.guard = int(t.guard) / 2 if trait_of(t, "shellback") else 0
	var w = boss("the_glasshouse_wolf")
	if w != null and not s.plays.is_empty():
		match s.plays[-1]:
			"F": _foe_guard(w, 4, "Reflects Fang")
			"S": s.next["spark"] = int(s.next.get("spark", 0)) + 1
			"T": s.next["draw"] = int(s.next.get("draw", 0)) + 1
	s.hothouse = maxi(0, s.hothouse - 1)
	s.nodecay = maxi(0, s.nodecay - 1)
	_settle()
	if s.over != "": return
	var hp_before := int(s.hp)
	for t in s.foes:
		if t.hp <= 0: continue
		var blood := false
		for o in t.tiles.size():
			if t.hp <= 0 or s.hp <= 0: break
			var x: Dictionary = t.tiles[o]
			if x.get("x", "") != "": continue
			ev.append({"k": "act", "eid": t.eid, "ord": o, "suit": x.k, "n": x.n})
			match x.k:
				"F":
					var was := int(s.hp)
					_take(maxi(0, int(x.n) + (trait_n(t) if blood and trait_of(t, "pack") else 0) - (trait_n(t) if t.guard > 0 and trait_of(t, "heavy") else 0)), t, x.lock)
					if s.hp < was and not blood:
						blood = true
						if trait_of(t, "sheds") and s.hp > 0:
							ev.append({"k": "rule", "eid": t.eid, "text": "It splinters"})
							for q in trait_n(t): _make("shard", "hand")
						if trait_of(t, "snatch") and s.pending != null and s.hp > 0:
							s.pending = null
							ev.append({"k": "snatch", "eid": t.eid})
						if trait_of(t, "feast") and s.hp > 0 and t.hp > 0:
							var fed := mini(trait_n(t), int(t.max) - int(t.hp))
							t.hp += fed
							if fed > 0: ev.append({"k": "rule", "eid": t.eid, "text": "It feeds. +%d" % fed})
				"S":
					_foe_guard(t, x.n)
					if bond() == "lean":
						for f in living(): if f.eid != t.eid: _foe_guard(f, int(x.n) / 2, "Shoulder to Shoulder")
					s.st.shell_left += x.n
					s.st.shell_n += 1
				"T":
					_foe_power(t, x.n)
					if trait_of(t, "fee"):
						s.next["draw"] = int(s.next.get("draw", 0)) + trait_n(t)
						ev.append({"k": "rule", "eid": t.eid, "text": "Witness fee"})
			x["x"] = "done"
		if s.hp <= 0: break
		if t.hp > 0 and trait_of(t, "fuse") and s.turn == 5:
			t.hp = 0
			t.tiles = []
			t.guard = 0
			t.briar = 0
			ev.append({"k": "rule", "eid": t.eid, "text": "Burned out"})
			ev.append({"k": "die", "eid": t.eid})
	ev.append({"k": "phase_end", "lost": hp_before - s.hp, "hp": s.hp})
	_settle()
	if s.over != "": return
	var gr = boss("granny_graft")
	if gr != null and not gr.flag.has("hurt") and int(gr.flag.get("heals", 0)) < 3:
		gr.flag["heals"] = int(gr.flag.get("heals", 0)) + 1
		gr.hp = mini(gr.max, gr.hp + 4)
		ev.append({"k": "rule", "eid": gr.eid, "text": "Good stock"})
	for t in living(): t.row += 1
	_start_turn()
	_settle()

## What the best theft still open would really have saved, played out on copies. Only the defeat page reads it.
func _regret() -> void:
	s.st["missed"] = 0
	if s.fed_turn: return
	var now := forecast()
	if now.loss < 6: return
	var tried := {}
	for m in legal():
		if m.t != "feed": continue
		var key := "%s%d/%d/%d" % [def(m.iid).id, up(m.iid), m.eid, m.ord]
		if tried.has(key): continue
		tried[key] = 1
		var p := preview(m)
		if p.has("error") or p.open or p.dies or p.over == "loss": continue
		var kept: int = p.left - now.left
		if kept > int(s.st.missed): s.st.merge({"missed": kept, "could_c": def(m.iid).name, "could_by": DB.enemies[foe(m.eid).id].name}, true)
	if s.st.missed > int(s.st.get("miss_n", 0)): s.st.merge({"miss_n": s.st.missed, "miss_t": s.turn, "miss_c": s.st.could_c, "miss_by": s.st.could_by}, true)

func _take(n: int, t: Dictionary, locked: bool) -> void:
	if locked: n = maxi(0, n - stat("locked_less"))
	var g := mini(s.guard, n)
	s.guard -= g
	var hurt := n - g
	if hurt > 0 and stat("salt_heart") > 0 and not s.lim.has("salt_heart"):
		s.lim["salt_heart"] = 1
		hurt = maxi(0, hurt - stat("salt_heart"))
		s.relic_log["relic_15"] = int(s.relic_log.get("relic_15", 0)) + 1
	var was := int(s.hp)
	s.hp = maxi(0, s.hp - hurt)
	s.st.blocked += g
	s.st.taken += hurt
	if hurt > 0:
		# the most expensive turn, and what was left in hand while it happened
		if int(s.st.get("on_t", 0)) != s.turn: s.st.merge({"on_t": s.turn, "on_n": 0}, true)
		s.st.on_n += hurt
		if s.st.on_n > int(s.st.get("hard_n", 0)): s.st.merge({"hard_n": s.st.on_n, "hard_t": s.turn, "hard_c": s.st.get("spare", "")}, true)
		s.st.last_by = DB.enemies[t.id].name
		s.st["last_own"] = false
		s.st.last_n = hurt
	if hurt > s.st.worst:
		s.st.worst = hurt
		s.st.worst_by = DB.enemies[t.id].name
	ev.append({"k": "hurt", "eid": t.eid, "n": hurt, "blocked": g, "hp": s.hp, "guard": s.guard})
	_half(was)
	if n > 0 and hurt == 0 and s.hp > 0: _trigger("blocked", {"target": t.eid})

func escalation_turn() -> int:
	return 10 if s.rank >= 9 and s.kind != "normal" else 13

func tiles_for(t: Dictionary, row: int, phase: int) -> Array:
	var pats: Array = t.get("moves", DB.enemies[t.id].patterns)  # a contract keeps the moves it was written with
	var p: Array = pats[mini(phase, pats.size() - 1)]
	var out := []
	for x in p[row % p.size()]:
		var n := int(x.n)
		if x.k == "F":
			if t.half: n = ceili(n * 0.65 - 0.0001)
			elif t.get("trio", false): n = ceili(n * 0.44 - 0.0001)
			n += int(t.power)
		elif x.k == "S" and t.get("trio", false): n = ceili(n * 0.6 - 0.0001)
		out.append({"k": x.k, "n": n, "lock": x.lock})
	return out

## A boss always lives to show its second form: it cannot be taken further than this before it changes.
func hp_floor(t: Dictionary) -> int:
	if t.phase != 0 or DB.enemies[t.id].patterns.size() < 2 or s.rank < 0: return 0
	return ceili(t.max * (0.45 if s.rank >= 10 else 0.35) - 0.0001)
func wants_phase_two(t: Dictionary) -> bool:
	var pct := 60 if s.rank >= 10 else 50
	return t.phase == 0 and DB.enemies[t.id].patterns.size() > 1 and t.hp * 100 <= t.max * pct

func _reveal(t: Dictionary) -> void:
	t.flag.erase("hurt")
	t.flag.erase("broad")
	t.tiles = tiles_for(t, t.row, t.phase)
	var first := -1
	for i in t.tiles.size():
		if t.tiles[i].k == "F" and first < 0: first = i
	if first >= 0:
		if t.flag.has("mane"): t.tiles[first].n += 3 * int(t.flag.mane)
		if s.rank >= 3 and s.kind == "elite": t.tiles[first].n += 1
		if t.id == "debt_collector" and s.turn % 3 == 0:
			t.tiles[first].n += 2 * int(t.flag.get("coins", 0))
			t.flag.coins = 0
	t.flag.erase("mane")
	if first >= 0 and t.flag.has("bill"): t.tiles[first].n += int(t.flag.bill)
	t.flag.erase("bill")
	if t.flag.has("ripe"):
		for x in t.tiles: if x.k == "F": x.n += trait_n(t) * int(t.flag.ripe)
	if trait_of(t, "fuse") and s.turn == 5: t.tiles = [{"k": "F", "n": trait_n(t), "lock": false}]
	if trait_of(t, "drawn") or trait_of(t, "waxing"):
		var up_: int = trait_n(t) * int(s.hunger) if trait_of(t, "drawn") else (trait_n(t) if s.turn % 2 == 0 else -2)
		for x in t.tiles: if x.k == "F": x.n = maxi(0, x.n + up_)
	if trait_of(t, "fury") and t.hp * 2 <= t.max:
		for x in t.tiles: if x.k == "F": x.n += trait_n(t)
	if t.id == "the_dry_fleet" and s.turn % 3 == 0:
		for i in t.tiles.size():
			if t.tiles[i].k == "F" and not t.tiles[i].lock:
				t.flag["broad"] = i
				break
	if t.id == "weather_seller":
		s.weather = (s.turn - 1) % 3
		for x in t.tiles:
			if x.k == "F": x.n = maxi(0, x.n + [2, -2, 0][s.weather])

func _start_turn() -> void:
	s.turn += 1
	ev.append({"k": "turn", "n": s.turn})
	for t in living():
		if wants_phase_two(t):
			t.phase = 1
			t.row = 0
			ev.append({"k": "phase", "eid": t.eid, "flag": t.flag.duplicate()})
			if t.id == "the_bride_of_thorns" and int(t.flag.fruit) > 0:
				_foe_guard(t, 4 * int(t.flag.fruit), "The veil closes")
				t.flag.fruit = 0
		if s.turn >= escalation_turn(): _foe_power(t, 2, "The sun leans closer")
		_reveal(t)
	if s.turn == escalation_turn() - 3: ev.append({"k": "warn", "text": "In 3 turns every enemy starts gaining Power."})
	if living().any(func(t): return t.phase == 1): s.st["changed"] = int(s.st.get("changed", 0)) + 1
	# player reset
	s.guard = mini(s.guard, stat("guard_keep") + int(s.next.get("keepguard", 0)))
	s.fed_turn = false
	s.mem_turn = 0
	s.plays = []
	s.used = {}
	s.limt = {}
	s.pairs = 0
	s.bank = false
	s.struggled = false
	s.wild = 0
	s.cnt.erase("fang_turn")
	s.spark = 0
	_foe_rules_turn()
	var sp := 3 + stat("spark") + int(s.next.get("spark", 0))
	if s.turn == 1: sp += stat("spark_turn1")
	if s.turn >= 6: sp += stat("spark_late")
	if s.weather == 0 and boss("weather_seller") != null: sp += 1
	s.spark = clampi(sp, 0, SPARK_CAP)
	var nx: Dictionary = s.next
	s.next = {}
	if s.pending != null:
		s.ready = s.pending
		s.pending = null
		ev.append({"k": "ready"})
	if int(nx.get("guard", 0)) > 0: _guard(nx.guard)
	if int(nx.get("surge", 0)) > 0: _surge(nx.surge)
	if int(nx.get("facet", 0)) > 0: _facet(nx.facet)
	if int(nx.get("ivory", 0)) > 0: _ivory(nx.ivory)
	if int(nx.get("briarall", 0)) > 0:
		for t in living(): _briar(t, nx.briarall)
	var keep := []
	for r in s.regen:
		match r.what:
			"facet": _facet(r.n)
			"spark": _spark(r.n)
			"surge": _surge(r.n)
		r.turns -= 1
		if r.turns > 0: keep.append(r)
	s.regen = keep
	if s.turn == 1:
		if s.open_guard > 0: _guard(s.open_guard)
		_trigger("combat", {"target": -1})
	var city = boss("the_city_that_swims")
	if city != null and city.flag.get("lit", 0) == 1:
		city.flag.lit = 2
		_guard(8)
	_trigger("turn", {"target": -1})
	var dr := 5 + stat("draw") + int(nx.get("draw", 0))
	if s.turn == 1: dr += int(s.open_draw) + stat("draw_turn1")
	if s.weather == 1 and boss("weather_seller") != null: dr -= 1
	_draw(maxi(0, dr))
	if boss("auctioneer") != null:
		s.lot = ""
		var best := -1
		for i in s.hand:
			if not s.cards[i].has("temp") and cost(i) > best:
				best = cost(i)
				s.lot = i
	ev.append({"k": "begin"})

func _foe_rules_turn() -> void:
	var rg = boss("the_noon_regent")
	s.tax = ""
	s.tax_next = ""
	s.tax_used = false
	if rg != null:
		var order: Array = ["F", "S", "T"] if rg.phase == 0 else ["T", "S", "F"]
		if s.turn >= 2: s.tax = order[(s.turn - 2) % 3]
		s.tax_next = order[(s.turn - 1) % 3]
	if boss("ink_tide") != null and s.turn % 2 == 0: _make("brine", "top")
	if boss("the_first_hunger") != null and s.teeth.size() > 0:
		s.lit = s.teeth[((s.turn / 2) - 1) % s.teeth.size()] if s.turn % 2 == 0 else ""

# ---------------------------------------------------------------- previews (share the same reducer)
## If the turn ended right now: the HP the player loses, and who falls before getting to act.
func forecast() -> Dictionary:
	# A card that asks for another choice is not finished: nothing after it can be told yet, and the screen says so.
	if s.over != "" or s.pick != null: return {"loss": 0, "falls": [], "dies": s.over == "loss", "left": s.hp if s.over != "loss" else 0, "open": s.pick != null}
	var c := fork()
	c.do({"t": "end"})
	var falls := []
	for e in c.ev:
		if e.k == "act" or e.k == "phase_end": break
		if e.k == "die": falls.append(e.eid)
	# What is left when the last blow has landed, healing on the way included. What the next turn or a win gives back is not promised.
	var left: int = c.s.hp
	for e in c.ev:
		if e.k == "phase_end" or e.k == "over" and e.win:
			left = e.hp
			break
	var dies: bool = c.s.over == "loss"
	return {"loss": s.hp if dies else maxi(0, s.hp - left), "falls": falls, "dies": dies, "left": 0 if dies else left, "open": false}
## The position after this turn as things stand: for showing what comes, never for choosing it.
func after() -> Combat:
	var c := fork()
	c.do({"t": "end"})
	return c
func forecast_loss() -> int: return forecast().loss
## What an enemy will show next turn as things stand: the enemy phase is played out on a copy, so its Stars, its next form and every rule of its own are counted. Empty if it will not be there.
func next_tiles(eid: int) -> Array:
	if s.over != "" or s.pick != null: return []
	var c := fork()
	c.do({"t": "end"})
	var t := c.foe(eid)
	return t.tiles if c.s.over == "" and t.hp > 0 else []

## What each enemy would lose, without revealing any hidden draw.
func preview(cmd: Dictionary) -> Dictionary:
	var c := fork()
	var err := c.do(cmd)
	if err != "": return {"error": err}
	var fc := c.forecast()
	var out := {"foes": {}, "bite": c.ev.any(func(e): return e.k == "bite"), "taken_back": false, "thief": -1, "guard": c.s.guard - s.guard, "hp": c.s.hp - s.hp, "hunger": c.s.hunger, "over": c.s.over, "loss": fc.loss, "dies": fc.dies, "left": fc.left, "open": fc.open, "lost": []}
	for e in c.ev: if e.k == "lose": out.lost.append([e.n, e.get("why", "")])
	if cmd.t == "feed" and c.s.over == "" and c.living().any(func(f): return trait_of(f, "snatch")):
		var c2 := c.fork()
		c2.do({"t": "end"})
		for e in c2.ev: if e.k == "snatch" and c2.s.over == "":
			out.taken_back = true
			out.thief = e.eid
	for i in s.foes.size(): out.foes[i] = {"hp": c.s.foes[i].hp, "dead": s.foes[i].hp > 0 and c.s.foes[i].hp <= 0}
	return out
