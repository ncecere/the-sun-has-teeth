class_name Run
extends RefCounted
## One voyage. Same contract as Combat: JSON-safe state, validated commands, seeded streams.

const V := 1
const MIN_DECK := 7
const MODS := {
	"double_draw": ["Full Hands", "Your opening hand always fills to 8."],
	"one_suit": ["Specialist Merchants", "Each merchant sells cards of a single suit."],
	"hungry": ["Already Hungry", "Every region begins with two teeth lit."],
	"giants": ["Tall Tales", "Enemies have 25% more HP. Victories pay 50% more gold."],
	"crowds": ["Crowded Roads", "Every normal fight is against two foes."],
	"relic_start": ["Heavy Pockets", "Begin with 2 random relics and 20 less maximum HP."],
	"rare_air": ["Rare Air", "Drafts are far more likely to hold rares. Skipping pays nothing."],
}
var s: Dictionary
var fight: Combat = null
var ev: Array = []

static func create(o: Dictionary) -> Run:
	var r := Run.new()
	var hero: String = o.get("hero", "breakwater")
	var seed_text: String = str(o.get("seed", "1"))
	var h: Dictionary = DB.HEROES[hero]
	var rng := {}
	for k in ["route", "encounter", "deck", "draft", "shop", "story", "relic"]: rng[k] = Rng.seed_from(seed_text + "/" + k)
	var rank := int(o.get("rank", 0))
	r.s = {"v": V, "content": DB.CONTENT_VERSION, "rev": 0, "seed": seed_text, "hero": hero, "rank": rank, "mods": o.get("mods", []), "assist": o.get("assist", {}), "mode": o.get("mode", "voyage"),
		"locked": o.get("locked", []), "tutorial": o.get("tutorial", false), "gold": 45, "hp": h.hp, "max_hp": h.hp, "hunger": 1 if rank >= 6 else 0, "deck": [], "relics": [], "nid": 1,
		"region_i": 0, "regions": [], "map": [], "path": [], "at": -1, "phase": "map", "combat": null, "reward": null, "shop": null, "story": null, "pick": null, "q": [], "bargain": null,
		"flags": {}, "rng": rng, "rare_bonus": 0, "removals": 0, "seen_events": [], "seen_foes": [], "region_used": {}, "stolen": {"F": 0, "S": 0, "T": 0}, "fed": {}, "played": {}, "secret": o.get("secret", false),
		"result": "", "won": false, "node": {}, "last_text": "", "stats": {"fights": 0, "wins": 0, "elites": 0, "bosses": 0, "fed": 0, "bites": 0, "dealt": 0, "taken": 0, "blocked": 0, "mem": 0, "wasted": 0, "gold": 0, "turns": 0, "plays": 0, "worst": 0, "worst_by": ""},
		"history": [], "shapes": [], "demo": o.get("demo", false)}
	if r.s.assist.get("hp", false):
		r.s.max_hp += 15
		r.s.hp += 15
	r.s["satchel"] = bool(o.get("satchel", false))
	for id in DB.starter(hero, r.s.satchel): r._add_card(id, 0, true)
	if o.has("regions"): r.s.regions = o.regions.duplicate()
	else:
		var base := [["salt", "market"], ["orchard", "marsh"], ["noon", "under"]]
		for pair in base:
			r.s.regions.append(pair[0] if o.get("classic", false) else pair[Rng.below(rng, "route", 2)])
		if o.get("tutorial", false): r.s.regions[0] = "salt"
	if r.has_mod("relic_start"):
		r.s.max_hp -= 20
		r.s.hp = r.s.max_hp
		for i in 2:
			var pool := r._relic_pool("common")
			r._gain_relic(pool[Rng.below(rng, "relic", pool.size())])
	r._enter_region()
	return r

static func load_state(d: Dictionary) -> Run:
	var r := Run.new()
	r.s = d
	if d.combat != null: r.fight = Combat.load_state(d.combat, d.rng)
	return r

func fork() -> Run: return load_state(s.duplicate(true))
func has_mod(m: String) -> bool: return s.mods.has(m)
func region() -> String: return s.regions[s.region_i]
func hero() -> Dictionary: return DB.HEROES[s.hero]
func has_relic(id: String) -> bool:
	for r in s.relics:
		if r.id == id: return true
	return false
func stat(k: String) -> int:
	var n := 0
	for r in s.relics: n += int(DB.relics[r.id].get("stat", {}).get(k, 0))
	return n
func count(id: String) -> int:
	var n := 0
	for c in s.deck:
		if c.id == id: n += 1
	return n
func card(iid: int) -> Dictionary:
	for c in s.deck:
		if c.iid == iid: return c
	return {}

func _add_card(id: String, up: int = 0, starter: bool = false) -> void:
	s.deck.append({"iid": s.nid, "id": id, "up": up, "starter": starter})
	s.nid += 1
func _gain_relic(id: String) -> void:
	s.relics.append({"id": id, "n": 0})
	var p: Dictionary = DB.relics[id].get("pickup", {})
	if p.has("max_hp"):
		s.max_hp = maxi(1, s.max_hp + p.max_hp)
		s.hp = clampi(s.hp + maxi(0, p.max_hp), 1, s.max_hp)
	if p.has("gold"): _gold(p.gold)
	if p.has("upgrade_starters"):
		for c in s.deck:
			if c.starter: c.up = 1
	ev.append({"k": "gain_relic", "id": id})
func _gold(n: int) -> void:
	s.gold = maxi(0, s.gold + n)
	if n > 0: s.stats.gold += n
	ev.append({"k": "gold", "n": n})
func _heal(n: int) -> void:
	var g := mini(n, s.max_hp - s.hp)
	s.hp += maxi(0, g)
	if g > 0: ev.append({"k": "heal", "n": g})

# ---------------------------------------------------------------- charts
func _enter_region() -> void:
	s.map = make_map(s.rng, region(), s.region_i, s)
	s.path = []
	s.at = -1
	s.region_used = {}
	s.phase = "map"
	if has_mod("hungry"): s.hunger = 2
	if s.region_i > 0:
		_gold(stat("gold_region"))
		if s.flags.has("letter"):
			s.flags.erase("letter")
			s.flags["letter_done"] = 1
			_queue([["relic", 2]], "The letter is addressed to this place after all. Someone has left payment for the postage.")
	ev.append({"k": "region", "id": region()})

## Five chart shapes. Each stop lists its lanes from top to bottom.
## N normal, E elite, S story, M merchant, R refuge, H hoard, A ambush, B boss.
## Gaps between stops: "x" joins every lane, "=" keeps to your own lane, "~" also lets you cross to the next lane over.
const SHAPES := {
	"braid": {"rows": ["N", "NS", "MN", "EN", "R", "SM", "AE", "RS", "B"], "gaps": "xxxxxxxx"},
	"two_roads": {"rows": ["N", "NS", "EM", "NA", "R", "MS", "NE", "SR", "B"], "gaps": "x==xx==x"},
	"three_ways": {"rows": ["N", "NSN", "MAH", "NEN", "R", "SM", "EN", "RS", "B"], "gaps": "x=~xxxxx"},
	"long_fork": {"rows": ["N", "SN", "NM", "ME", "RR", "AS", "EH", "SN", "B"], "gaps": "x===x==x"},
	"islands": {"rows": ["N", "SA", "NM", "EN", "R", "NMH", "ESN", "SR", "B"], "gaps": "x==xx=~x"},
}
const LANES := [[0], [-10, 10], [-17, 0, 17]]
const KINDS := {"N": "normal", "E": "elite", "S": "story", "M": "shop", "R": "refuge", "H": "hoard", "A": "ambush", "B": "boss"}

static func make_map(rng: Dictionary, reg: String, index: int, run: Dictionary) -> Array:
	var names: Array = SHAPES.keys().filter(func(k): return not run.get("shapes", []).has(k))
	var shape: String = names[Rng.below(rng, "route", names.size())]
	if run.get("tutorial", false) and index == 0: shape = "braid"
	if run.has("shapes"): run.shapes.append(shape)
	var gaps: String = SHAPES[shape].gaps
	var rows: Array = SHAPES[shape].rows.map(func(r): return Array(r.split("")))
	# Mirror the whole chart, and shuffle single forks that nothing depends on.
	var flip := Rng.below(rng, "route", 2) == 1
	for i in rows.size():
		var free: bool = i > 0 and i < 8 and gaps[i - 1] == "x" and gaps[i] == "x"
		if (free and Rng.below(rng, "route", 2) == 1) or (not free and flip): rows[i].reverse()
	var by := {1: [], 2: [], 3: []}
	for f in DB.formations(reg, "normal"): by[f.size()].append(f)
	for k in by: Rng.shuffle(rng, "encounter", by[k])
	var elites := DB.region_enemies(reg, "elite")
	Rng.shuffle(rng, "encounter", elites)
	var bosses := DB.region_enemies(reg, "boss")
	var stages: Array = DB.REGIONS[reg].stages.duplicate()
	Rng.shuffle(rng, "route", stages)
	if run.get("tutorial", false) and index == 0:
		by[1].erase(["tithe_crab"])
		by[1].push_front(["tithe_crab"])
		stages.erase("stage_salt_1")
		stages.push_front("stage_salt_1")
	var out := []
	var crowds: bool = run.get("mods", []).has("crowds")
	for i in rows.size():
		for l in rows[i].size():
			var n := {"id": out.size(), "stop": i, "lane": l, "y": LANES[rows[i].size() - 1][l], "to": [], "kind": KINDS[rows[i][l]], "foes": [], "stage": stages[(i / 2 + l * 2) % stages.size()], "wob": Rng.below(rng, "route", 100)}
			match n.kind:
				"normal", "ambush":
					# Solo foes teach. Pairs arrive from the third stop on, trios from the second region.
					var roll := Rng.below(rng, "encounter", 100)
					var size := 1
					if n.kind == "ambush": size = 3 if roll < 50 else 2
					elif crowds: size = 2
					elif i >= 2: size = 3 if roll < 22 else (2 if roll < 66 else 1)
					for k in [size, 2, 1, 3]:
						if not by[k].is_empty():
							n.foes = by[k].pop_front()
							break
					if n.kind == "ambush": n.foes[0] = DB.region_enemies(reg, "ambush")[0]
				"elite": n.foes = [elites.pop_front()]
				"boss":
					n.foes = [bosses[Rng.below(rng, "encounter", bosses.size())]]
					n.stage = DB.REGIONS[reg].boss_stage
			out.append(n)
	for a in out:
		for b in out:
			if b.stop != a.stop + 1: continue
			var dy := absi(a.y - b.y)
			var alone: bool = rows[a.stop].size() == 1 or rows[b.stop].size() == 1
			if gaps[a.stop] == "x" or alone or dy <= (9 if gaps[a.stop] == "=" else 17): a.to.append(b.id)
	return out

func next_nodes() -> Array:
	return s.map.filter(func(n): return n.stop == 0) if s.at < 0 else s.map.filter(func(n): return s.map[s.at].to.has(n.id))
## Every stop still reachable from here.
func ahead() -> Dictionary:
	var out := {}
	var open := next_nodes()
	while not open.is_empty():
		var n: Dictionary = open.pop_back()
		if out.has(n.id): continue
		out[n.id] = true
		for t in n.to: open.append(s.map[t])
	return out

# ---------------------------------------------------------------- commands
func do(cmd: Dictionary) -> String:
	ev = []
	if cmd.has("rev") and int(cmd.rev) != s.rev: return "Out of date."
	if s.phase == "over": return "This voyage has ended."
	if s.pick != null and not cmd.get("t", "") in ["pick", "pass", "abandon"]: return "Finish choosing first."
	var err := _dispatch(cmd)
	if err == "": s.rev += 1
	return err

func _dispatch(cmd: Dictionary) -> String:
	match cmd.get("t", ""):
		"travel":
			if s.phase != "map": return "You are busy here."
			for n in next_nodes():
				if n.id == int(cmd.node):
					_arrive(n)
					return ""
			return "You cannot reach that from here."
		"combat":
			if s.phase != "combat": return "There is no fight."
			var e := fight.do(cmd.cmd)
			if e == "" and fight.s.over != "": _combat_over()
			return e
		"take":
			if s.phase != "reward": return "Nothing to take."
			var r: Dictionary = s.reward
			var i := int(cmd.i)
			if r.done or i < 0 or i >= r.cards.size() or r.cards[i].get("gone", false): return "That offer is closed."
			_add_card(r.cards[i].id, r.cards[i].up)
			s.history.append({"k": "take", "id": r.cards[i].id, "from": r.cards.map(func(c): return c.id)})
			r.cards[i]["gone"] = true
			ev.append({"k": "gain_card", "id": r.cards[i].id, "up": r.cards[i].up})
			if stat("letter_home") > 0 and not s.region_used.has("letter_home") and r.cards.size() > 1: s.region_used["letter_home"] = 1
			else: r.done = true
			return ""
		"skip":
			if s.phase != "reward" or s.reward.done: return "Nothing to skip."
			s.reward.done = true
			var any_taken := false
			for c in s.reward.cards: any_taken = any_taken or c.get("gone", false)
			if not any_taken:
				s.history.append({"k": "skip", "from": s.reward.cards.map(func(c): return c.id)})
				if not has_mod("rare_air"): _gold(5 + stat("skip_gold"))
				if stat("green_flash") > 0 and not s.region_used.has("green_flash") and s.deck.size() > MIN_DECK:
					s.region_used["green_flash"] = 1
					s.pick = {"kind": "remove", "from": s.deck.map(func(c): return c.iid), "n": 1, "optional": true, "why": "Green Flash"}
			return ""
		"take_relic":
			if s.phase != "reward" or s.reward.relics.is_empty(): return "No relic here."
			var ri := int(cmd.i)
			if ri < 0 or ri >= s.reward.relics.size(): return "No such relic."
			_gain_relic(s.reward.relics[ri])
			s.reward.relic_picks -= 1
			s.reward.relics.remove_at(ri)
			if s.reward.relic_picks <= 0: s.reward.relics = []
			return ""
		"leave":
			match s.phase:
				"reward":
					if not s.reward.done: return "Take a card or skip the draft first."
					if not s.reward.relics.is_empty(): return "Choose a relic first."
					s.reward = null
				"shop": s.shop = null
				"story":
					if not s.q.is_empty(): return "Finish choosing first."
					s.story = null
				"refuge":
					if not s.flags.has("rested"): pass
					s.flags.erase("rested")
				_: return "You cannot leave now."
			s.phase = "map"
			return ""
		"buy": return _buy(cmd)
		"rest": return _rest(cmd)
		"option": return _option(int(cmd.i))
		"pick": return _picked(cmd.get("ids", []))
		"pass":
			if s.pick == null or not s.pick.get("optional", false): return "You have to choose."
			s.pick = null
			_drain()
			return ""
		"bargain":
			if s.phase != "bargain": return "No bargain here."
			var bi := int(cmd.i)
			if bi >= s.bargain.relics.size(): return "No such bargain."
			if bi >= 0:
				if int(DB.relics[s.bargain.relics[bi]].get("pickup", {}).get("max_hp", 0)) + s.max_hp <= 0: return "That would kill you."
				_gain_relic(s.bargain.relics[bi])
			s.bargain = null
			_after_bargain()
			return ""
		"gate":
			if s.phase != "gate": return "There is no way in."
			if cmd.go:
				s.region_i = 3
				s.regions.append("sun")
				_heal(ceili(s.max_hp * 0.3))
				_begin_fight({"foes": ["the_first_hunger"], "kind": "final", "stage": "stage_sun"})
			else: _finish("win")
			return ""
		"abandon":
			_finish("abandon")
			return ""
	return "Unknown command."

func _arrive(n: Dictionary) -> void:
	s.at = n.id
	s.path.append(n.id)
	s.node = {"kind": n.kind, "stop": n.stop}
	match n.kind:
		"normal", "elite", "boss": _begin_fight(n)
		"ambush": _begin_fight({"foes": n.foes, "kind": "normal", "stage": n.stage, "reward": "ambush"})
		"hoard":
			open_event("hoard_" + region())
		"shop": _open_shop()
		"refuge":
			s.phase = "refuge"
			s.flags.erase("rested")
			if stat("refuge_enter") > 0: _heal(stat("refuge_enter"))
		"story": _open_story(n)

# ---------------------------------------------------------------- fights
func foe_setup(ids: Array, kind: String) -> Array:
	var out := []
	var rows: Array = DB.START_ROWS.get("+".join(ids), [0, 1, 2])
	for i in ids.size():
		var d: Dictionary = DB.enemies[ids[i]]
		var hp := float(d.hp)
		hp *= [1.0, 0.7, 0.52][ids.size() - 1]
		if s.rank >= 1 and kind == "normal": hp *= 1.08
		if s.rank >= 5 and (kind == "boss" or kind == "final"): hp *= 1.1
		if has_mod("giants"): hp *= 1.25
		out.append({"id": ids[i], "hp": ceili(hp - 0.0001), "half": ids.size() == 2, "trio": ids.size() > 2, "row": rows[i]})
	return out

func _begin_fight(n: Dictionary) -> void:
	var foes := foe_setup(n.foes, n.kind)
	var open_draw := int(s.flags.get("open_draw", 0)) + (1 if s.assist.get("draw", false) else 0) + (3 if has_mod("double_draw") else 0)
	var o := {"streams": s.rng, "hero": s.hero, "hp": s.hp, "max_hp": s.max_hp, "hunger": s.hunger, "deck": s.deck, "relics": s.relics.map(func(r): return r.id) + ([s.friend.id] if s.get("friend", null) != null else []), "foes": foes, "kind": n.kind, "rank": s.rank,
		"open_draw": open_draw, "open_guard": int(s.flags.get("open_guard", 0)), "penalty": (1 if s.rank >= 8 else 0) - (2 if s.assist.get("hunger", false) else 0),
		"discount": stat("feed_discount_region") if not s.region_used.has("shed") else 0, "teeth": teeth() if n.kind == "final" else []}
	s.flags.erase("open_draw")
	s.flags.erase("open_guard")
	if s.tutorial and s.stats.fights == 0 and n.foes == ["tithe_crab"] and s.hero == "breakwater":
		# The first lesson uses a fixed order. Every later shuffle is real.
		var want := ["sounding", "salt_wall", "milk_tooth", "brace", "riptide", "sounding", "salt_wall", "tow_line", "rook_post", "oilskin"]
		var left: Array = s.deck.duplicate()
		var order := []
		for w in want:
			for c in left:
				if c.id == w:
					order.append(str(c.iid))
					left.erase(c)
					break
		if order.size() == s.deck.size(): o["order"] = order
	fight = Combat.start(o)
	ev.append_array(fight.ev)
	s.combat = fight.s
	s["fight_info"] = {"foes": n.foes, "kind": n.kind, "stage": n.get("stage", "stage_salt_1"), "reward": n.get("reward", "")}
	s.phase = "combat"
	s.stats.fights += 1
	if fight.s.over != "": _combat_over()

func teeth() -> Array:
	var ids: Array = s.fed.keys()
	ids.sort_custom(func(a, b): return s.fed[a][0] > s.fed[b][0] or (s.fed[a][0] == s.fed[b][0] and s.fed[a][1] < s.fed[b][1]))
	ids = ids.slice(0, 3)
	var pl: Array = s.played.keys()
	pl.sort_custom(func(a, b): return s.played[a] > s.played[b] or (s.played[a] == s.played[b] and a < b))
	for p in pl:
		if ids.size() >= 3: break
		if not ids.has(p) and not DB.cards[p].get("token", false): ids.append(p)
	for c in s.deck:
		if ids.size() >= 3: break
		if not ids.has(c.id): ids.append(c.id)
	return ids

func _combat_over() -> void:
	var c := fight.s
	s.hp = c.hp
	s.hunger = c.hunger
	if c.has("discount_used"): s.region_used["shed"] = 1
	for k in c.stolen: s.stolen[k] += c.stolen[k]
	for id in c.fed_ids:
		if s.fed.has(id): s.fed[id][0] += 1
		else: s.fed[id] = [1, s.stats.fed]
		s.stats.fed += 1
	for id in c.played_ids: s.played[id] = int(s.played.get(id, 0)) + c.played_ids[id]
	for r in s.relics: r.n += int(c.relic_log.get(r.id, 0))
	for p in [["dealt", "dealt"], ["taken", "taken"], ["blocked", "blocked"], ["mem", "mem"], ["mem_wasted", "wasted"], ["bites", "bites"], ["plays", "plays"]]: s.stats[p[1]] += int(c.st[p[0]])
	s.stats.turns += c.turn
	if c.st.worst > s.stats.worst:
		s.stats.worst = c.st.worst
		s.stats.worst_by = c.st.worst_by
	var info: Dictionary = s.fight_info
	s.history.append({"k": "fight", "foes": info.foes, "turns": c.turn, "win": c.over == "win", "hp": c.hp, "lost": c.hp_start - c.hp, "kind": info.kind, "changed": int(c.st.get("changed", 0))})
	s["last_fight"] = {"st": c.st, "foes": info.foes, "turn": c.turn, "kind": info.kind, "late": fight.escalation_turn()}
	s.combat = null
	var won: bool = c.over == "win"
	if won and s.get("friend", null) != null:
		s.friend.left -= 1
		if s.friend.left <= 0:
			ev.append({"k": "farewell", "id": s.friend.id})
			s["friend"] = null
	fight = null
	if not won:
		_finish("secret_loss" if info.kind == "final" else "loss")
		return
	s.stats.wins += 1
	_heal(stat("heal_win"))
	if info.kind == "final":
		_finish("secret")
		return
	var gold := gold_for(info.kind, info.reward, Rng.below(s.rng, "draft", 7 if info.kind == "normal" else 9) if info.kind != "boss" else 0, info.foes.size())
	match info.kind:
		"elite":
			s.stats.elites += 1
			_heal(stat("heal_elite") + int(s.flags.get("elite_heal", 0)))
			s.flags.erase("elite_heal")
		"boss": s.stats.bosses += 1
	_gold(gold)
	if info.kind == "boss":
		if s.demo or s.region_i >= 2:
			s.won = not s.demo
			_heal(ceili((s.max_hp - s.hp) * 0.25))
			if s.demo: _finish("demo")
			elif s.secret and s.stolen.F > 0 and s.stolen.S > 0 and s.stolen["T"] > 0: s.phase = "gate"
			else: _finish("win")
			return
		var pool := _relic_pool("boss")
		Rng.shuffle(s.rng, "relic", pool)
		s.bargain = {"relics": pool.slice(0, 3), "gold": gold}
		s.phase = "bargain"
		return
	s.reward = {"gold": gold, "cards": make_offer("uncommon" if info.kind == "elite" or info.reward in ["uncommon", "ambush"] else ""), "done": false, "relics": [], "relic_picks": 0, "kind": info.kind}
	if info.kind == "elite" or info.reward == "relic":
		# What an elite carries always changes how fights go. Shop, purse and refuge comforts are found elsewhere.
		var rp := _relic_pool("common")
		Rng.shuffle(s.rng, "relic", rp)
		var useful := rp.filter(func(i): return DB.fights(i) and i != "fishermans_thumb")
		if info.kind == "elite": rp = useful + rp.filter(func(i): return not useful.has(i))
		var extra := stat("elite_extra") if info.kind == "elite" else 0
		s.reward.relics = rp.slice(0, 2 + extra)
		s.reward.relic_picks = mini(1 + extra, s.reward.relics.size())
	s.phase = "reward"

## What a won fight pays, for a given roll. The chart shows the lowest and highest.
const TRIO_GOLD := 12  ## three at once is the hardest ordinary fight there is, so it pays more
func gold_for(kind: String, reward: String, roll: int, many: int = 1) -> int:
	var gold: int = {"normal": 17 + stat("gold_normal"), "elite": 32 + stat("gold_elite"), "boss": 45}[kind] + roll
	var trio := gold + TRIO_GOLD
	if kind == "normal" and many > 2 and reward != "ambush": gold = trio
	if has_mod("giants"):
		gold = gold * 3 / 2
		trio = trio * 3 / 2
	if reward == "gold35": gold += 35
	if reward == "ambush": gold = maxi(gold * 3 / 2 + 6, trio)  # never less than three met in the open, whatever a relic takes
	if s.rank >= 2: gold = floori(gold * 0.9)
	return maxi(0, gold)
func gold_range(kind: String, reward: String = "", many: int = 1) -> Array: return [gold_for(kind, reward, 0, many), gold_for(kind, reward, {"normal": 6, "elite": 8}.get(kind, 0), many)]

func _after_bargain() -> void:
	_heal(ceili((s.max_hp - s.hp) * 0.25))
	s.region_i += 1
	_enter_region()

func _finish(result: String) -> void:
	s.result = result
	s.phase = "over"
	s.pick = null
	s.combat = null
	fight = null
	ev.append({"k": "run_over", "result": result})

# ---------------------------------------------------------------- offers
func eligible(pool: String, rarity: String, taken: Array) -> Array:
	var out := []
	for c in DB.card_list:
		if c.pool != pool or c.rarity != rarity or taken.has(c.id) or s.locked.has(c.id) or c.get("junk", false): continue
		if count(c.id) >= 2: continue
		out.append(c.id)
	return out

func _roll_rarity(floor_uncommon: bool) -> String:
	var rare: int = 5 + s.rare_bonus + (20 if has_mod("rare_air") else 0)
	var roll := Rng.below(s.rng, "draft", 100)
	if roll < rare: return "rare"
	if roll < rare + 27 or floor_uncommon: return "uncommon"
	return "common"

func _roll_card(pool: String, rarity: String, taken: Array, filter: Callable = Callable(), stream: String = "draft") -> String:
	var other: String = s.hero if pool == "shared" else "shared"
	for p in [pool, other]:
		for r in {"common": ["common", "uncommon", "rare"], "uncommon": ["uncommon", "common", "rare"], "rare": ["rare", "uncommon", "common"]}[rarity]:
			var e := eligible(p, r, taken)
			if filter.is_valid(): e = e.filter(filter)
			if not e.is_empty(): return e[Rng.below(s.rng, stream, e.size())]
	return ""

func make_offer(floor_rarity: String = "") -> Array:
	var out := []
	var taken := []
	var n := 3 + stat("draft_plus")
	var forced := floor_rarity == "uncommon"
	for i in n:
		var pool: String = s.hero if i == 0 else ("shared" if i == 1 else (s.hero if Rng.below(s.rng, "draft", 100) < 70 else "shared"))
		var id := _roll_card(pool, _roll_rarity(forced and i == 0), taken)
		if id == "": continue
		taken.append(id)
		var up := 1 if Rng.below(s.rng, "draft", 100) < [0, 15, 25, 25][s.region_i] or stat("auto_upgrade") > 0 else 0
		out.append({"id": id, "up": up})
	var cheap := false
	for c in out: cheap = cheap or int(DB.cards[c.id].cost[c.up]) <= 1
	if not cheap and out.size() > 0:
		var keep := taken.slice(0, taken.size() - 1)
		var id := _roll_card(s.hero, "common", keep, func(x): return int(DB.cards[x].cost[0]) <= 1)
		if id != "": out[-1] = {"id": id, "up": out[-1].up}
	s.rare_bonus = 0 if out.any(func(c): return DB.cards[c.id].rarity == "rare") else mini(10, s.rare_bonus + 2)
	return out

func _relic_pool(tier: String) -> Array:
	var out := []
	for r in DB.relic_list:
		if r.tier == tier and not has_relic(r.id): out.append(r.id)
	return out

# ---------------------------------------------------------------- merchant
func _open_shop() -> void:
	var taken := []
	var cards := []
	var suit := "FST"[Rng.below(s.rng, "shop", 3)] if has_mod("one_suit") else ""
	for i in 5:
		var roll := Rng.below(s.rng, "shop", 100)
		var rar := "rare" if roll < 12 else ("uncommon" if roll < 45 else "common")
		var pool: String = s.hero if i < 3 else "shared"
		var id := _roll_card(pool, rar, taken, func(x): return suit == "" or DB.cards[x].suit == suit, "shop")
		if id == "": continue
		taken.append(id)
		cards.append({"id": id, "up": 1 if stat("auto_upgrade") > 0 else 0, "price": {"common": 35, "uncommon": 55, "rare": 85}[DB.cards[id].rarity], "sold": false})
	var rp := _relic_pool("common")
	Rng.shuffle(s.rng, "shop", rp)
	var rel := []
	for id in rp.slice(0, 2): rel.append({"id": id, "price": 100, "sold": false})
	s.shop = {"cards": cards, "relics": rel, "upgraded": false, "bought": 0}
	if s.flags.has("shop_gold"):
		_gold(s.flags.shop_gold)
		s.flags.erase("shop_gold")
	s.phase = "shop"

func price(what: String, i: int = 0) -> int:
	match what:
		"card":
			var p: int = s.shop.cards[i].price - stat("shop_card_off") - int(s.flags.get("shop_off", 0))
			if s.shop.bought == 0: p -= stat("shop_first_off")
			return maxi(0, p)
		"relic": return s.shop.relics[i].price
		"upgrade": return 55
		"remove": return maxi(0, (60 if s.rank >= 7 else 45) + 20 * s.removals - stat("removal_off"))
	return 0

func buy_error(cmd: Dictionary) -> String:
	if s.phase != "shop": return "There is no merchant here."
	var w: String = cmd.get("what", "")
	var i := int(cmd.get("i", 0))
	if w == "card" and (i < 0 or i >= s.shop.cards.size() or s.shop.cards[i].sold): return "Sold."
	if w == "relic" and (i < 0 or i >= s.shop.relics.size() or s.shop.relics[i].sold): return "Sold."
	if w == "upgrade" and s.shop.upgraded: return "One upgrade per visit."
	if not w in ["card", "relic", "upgrade", "remove"]: return "Not for sale."
	if price(w, i) > s.gold: return "You need %d more gold." % (price(w, i) - s.gold)
	if w == "remove" and s.deck.size() <= MIN_DECK: return "Your deck cannot go below %d cards." % MIN_DECK
	if w in ["upgrade", "remove"] and cmd.has("iid"):
		var c := card(int(cmd.iid))
		if c.is_empty(): return "You do not own that card."
		if w == "upgrade" and c.up == 1: return "Already upgraded."
		if w == "upgrade" and not mendable(c): return "That one does not get better."
	return ""

func _buy(cmd: Dictionary) -> String:
	var e := buy_error(cmd)
	if e != "": return e
	var w: String = cmd.what
	var i := int(cmd.get("i", 0))
	if w in ["upgrade", "remove"] and not cmd.has("iid"): return "Choose a card."
	_gold(-price(w, i))
	match w:
		"card":
			s.shop.cards[i].sold = true
			s.shop.bought += 1
			s.flags.erase("shop_off")
			_add_card(s.shop.cards[i].id, s.shop.cards[i].up)
		"relic":
			s.shop.relics[i].sold = true
			_gain_relic(s.shop.relics[i].id)
		"upgrade":
			s.shop.upgraded = true
			card(int(cmd.iid)).up = 1
		"remove":
			s.removals += 1
			s.deck.erase(card(int(cmd.iid)))
	return ""

# ---------------------------------------------------------------- refuge
func rest_amount() -> int:
	var n := ceili(s.max_hp * (0.2 if s.rank >= 4 else 0.25))
	if stat("rest_half") > 0: n = ceili(n * 0.5)
	return n + stat("refuge_heal")

func _rest(cmd: Dictionary) -> String:
	if s.phase != "refuge": return "There is no fire here."
	if s.flags.has("rested"): return "The fire has burned down."
	match cmd.get("what", ""):
		"heal": _heal(rest_amount())
		"upgrade":
			var c := card(int(cmd.get("iid", -1)))
			if c.is_empty(): return "Choose a card."
			if c.up == 1: return "Already upgraded."
			if not mendable(c): return "That one does not get better."
			c.up = 1
			_heal(stat("refuge_upgrade_heal"))
		"cool":
			s.hunger = 0
			s.flags["open_draw"] = int(s.flags.get("open_draw", 0)) + 1
		_: return "Unknown rest."
	s.flags["rested"] = 1
	return ""

# ---------------------------------------------------------------- stories
func _open_story(n: Dictionary) -> void:
	var follow := []
	var open := []
	for e in DB.event_list:
		if s.seen_events.has(e.id): continue
		if not (e.regions.has("any") or e.regions.has(region())): continue
		if e.id.begins_with("hoard_"): continue
		if e.needs != "":
			if s.flags.has(e.needs): follow.append(e.id)
		else: open.append(e.id)
	var id: String
	if not follow.is_empty(): id = follow[Rng.below(s.rng, "story", follow.size())]
	elif not open.is_empty(): id = open[Rng.below(s.rng, "story", open.size())]
	else:
		var any := DB.event_list.filter(func(e): return not e.id.begins_with("hoard_"))
		id = any[Rng.below(s.rng, "story", any.size())].id
	open_event(id)
	s.story["basic_heal"] = int(n.get("stop", 0)) == 7
	if stat("story_heal") > 0: _heal(stat("story_heal"))

func open_event(id: String) -> void:
	s.seen_events.append(id)
	var foes: Array = DB.region_enemies(region(), "normal")
	s.story = {"id": id, "foe": foes[Rng.below(s.rng, "story", foes.size())] if not foes.is_empty() else "tithe_crab", "result": "", "basic_heal": false, "reveal": false}
	s.phase = "story"

func req_ok(o: Dictionary) -> String:
	for r in o.req:
		var v := 0
		match r[0]:
			"gold": v = s.gold
			"hp": v = s.hp
			"hunger": v = s.hunger
			"deck": v = s.deck.size()
			"nonstarter":
				var any := false
				for c in s.deck: any = any or not c.starter
				if not any: return "Needs a card you have added."
				continue
		var ok: bool = {">=": v >= r[2], ">": v > r[2], "<": v < r[2]}[r[1]]
		if not ok:
			match r[0]:
				"gold": return "Needs %d gold." % r[2]
				"hp": return "Needs more than %d HP." % r[2]
				"hunger": return "Hunger is too high." if r[1] == "<" else "No tooth is lit."
				"deck": return "Your deck is already as small as it can be."
	for f in o.fx:
		if f[0] == "upgrade" and _upgradable(f[1]).is_empty(): return "Nothing left to upgrade."
		if f[0] == "remove" and _removable(f[1]).is_empty(): return "No card fits."
		if f[0] == "dup" and _dupable().is_empty(): return "Nothing can be copied."
	return ""

func _option(i: int) -> String:
	if s.phase != "story" or s.story.result != "": return "This story is over."
	var e: Dictionary = DB.events[s.story.id]
	if i == -1: # walk on
		s.story.result = "You keep walking. Some stories are fine without you."
		return ""
	if i == -2:
		if not s.story.basic_heal: return "There is nowhere to rest."
		_heal(ceili(s.max_hp * 0.1))
		s.story.result = "You sit with your back to it for an hour. It helps more than it should."
		return ""
	if i < 0 or i >= e.options.size(): return "No such choice."
	var o: Dictionary = e.options[i]
	var err := req_ok(o)
	if err != "": return err
	s.history.append({"k": "story", "id": e.id, "i": i})
	_queue(o.fx, o.result)
	return ""

func _queue(fx: Array, text: String) -> void:
	s.q = fx.duplicate(true)
	s["q_text"] = text
	_drain()

## Debts cannot be improved or copied, only removed, fed or carried.
static func mendable(c: Dictionary) -> bool: return int(c.up) == 0 and not DB.cards[c.id].get("junk", false)
func _upgradable(f: String) -> Array:
	var out := []
	for c in s.deck:
		if mendable(c) and (f == "any" or DB.cards[c.id].suit == f): out.append(c.iid)
	return out
func _removable(f: String) -> Array:
	var out := []
	if s.deck.size() <= MIN_DECK: return out
	for c in s.deck:
		if f == "any" or (f == "starter" and c.starter) or (f == "nonstarter" and not c.starter): out.append(c.iid)
	return out
func _dupable() -> Array:
	var out := []
	for c in s.deck:
		if not c.starter and count(c.id) < 2 and not DB.cards[c.id].get("junk", false): out.append(c.iid)
	return out

func _drain() -> void:
	while not s.q.is_empty() and s.pick == null:
		var f: Array = s.q.pop_front()
		match f[0]:
			"gold": _gold(f[1])
			"heal": _heal(f[1])
			"hurt":
				s.hp = maxi(1, s.hp - f[1])
				ev.append({"k": "lose", "n": f[1]})
			"maxhp":
				s.max_hp = maxi(10, s.max_hp + f[1])
				s.hp = clampi(s.hp + maxi(0, f[1]), 1, s.max_hp)
			"hunger": s.hunger = clampi(s.hunger + f[1], 0, 2)
			"cool": s.hunger = 0
			"flag": s.flags[f[1]] = int(s.flags.get(f[1], 0)) + f[2] if f[1] in ["open_draw", "open_guard", "shop_gold", "shop_off", "elite_heal"] else f[2]
			"reveal":
				if s.story != null: s.story.reveal = true
				s.flags["reveal"] = s.region_i
			"friend":
				s["friend"] = {"id": f[1], "left": int(f[2])}
				ev.append({"k": "friend", "id": f[1]})
			"curse": _add_card(f[1], 0)
			"boss":
				for n in s.map:
					if n.kind == "boss":
						for b in DB.region_enemies(region(), "boss"):
							if b != n.foes[0]:
								n.foes = [b]
								break
				if s.story != null: s.story.reveal = true
				s.flags["reveal"] = s.region_i
			"remove": _ask("remove", _removable(f[1]))
			"upgrade": _ask("upgrade", _upgradable(f[1]))
			"dup": _ask("dup", _dupable())
			"swap":
				var o := []
				for c in s.deck:
					if not c.starter and not DB.cards[c.id].get("junk", false): o.append(c.iid)
				_ask("swap", o)
			"relic":
				var rp := _relic_pool("common")
				Rng.shuffle(s.rng, "relic", rp)
				if not rp.is_empty(): s.pick = {"kind": "relic", "from": rp.slice(0, f[1]), "n": 1, "optional": false, "why": ""}
			"draft":
				var cards := make_offer(f[1])
				s.pick = {"kind": "draft", "from": range(cards.size()), "cards": cards, "n": 1, "optional": true, "why": ""}
			"fight":
				var foe: String = s.story.foe
				s.story = null
				s.q = []
				var stg: Array = DB.REGIONS[region()].stages
				_begin_fight({"foes": [foe], "kind": "normal", "stage": stg[Rng.below(s.rng, "route", stg.size())], "reward": f[2]})
				return
	if s.q.is_empty() and s.pick == null and s.has("q_text") and s.q_text != "":
		if s.phase == "story" and s.story != null: s.story.result = s.q_text
		else: s.last_text = s.q_text
		s.q_text = ""

func _ask(kind: String, from: Array) -> void:
	if not from.is_empty(): s.pick = {"kind": kind, "from": from, "n": 1, "optional": false, "why": ""}

func _picked(ids: Array) -> String:
	if s.pick == null: return "Nothing to choose."
	if ids.size() != int(s.pick.n): return "Choose %d." % s.pick.n
	for i in ids:
		if not s.pick.from.has(i): return "That cannot be chosen."
	var p: Dictionary = s.pick
	s.pick = null
	match p.kind:
		"remove": s.deck.erase(card(ids[0]))
		"upgrade": card(ids[0]).up = 1
		"dup": _add_card(card(ids[0]).id, card(ids[0]).up)
		"relic": _gain_relic(ids[0])
		"draft": _add_card(p.cards[ids[0]].id, p.cards[ids[0]].up)
		"swap":
			var old := card(ids[0])
			var rar: String = DB.cards[old.id].rarity
			var from := []
			for pool in [s.hero, "shared"]: from.append_array(eligible(pool, rar, [old.id]))
			Rng.shuffle(s.rng, "draft", from)
			s.deck.erase(old)
			var cards := []
			for id in from.slice(0, 3): cards.append({"id": id, "up": old.up})
			if cards.is_empty(): s.deck.append(old)
			else: s.pick = {"kind": "draft", "from": range(cards.size()), "cards": cards, "n": 1, "optional": false, "why": "swap"}
	_drain()
	return ""

# ---------------------------------------------------------------- summaries
func boss_ahead() -> Dictionary:
	for n in s.map:
		if n.kind == "boss": return DB.enemies[n.foes[0]]
	return {}

## Stories that were begun and never met again. The last page says how they came out without you.
const LOOSE := {
	"net": "The girl with the net is still using the name you gave her a use for. She has not told her father.",
	"kitchen": "Somebody washed the second plate and put it back a little to the left.",
	"funeral": "The man in the boat was buried on a rising tide, by people who had started to like him. He got the adjective he wanted.",
	"orchard": "In the orchard, one branch has gone quiet. It has your wallpaper, and nobody to describe it to.",
	"sunletter": "The clerk received a reply for you. It has eleven words in it. She has filed it under Weather.",
	"captains": "The ship sailed with one captain and two hats.",
	"school": "The class has reached the fifth movement. The tortoise is saving you a place.",
	"dog": "A dog was seen on the pier, facing the way you went.",
	"luggage": "The suitcase is on the pier. Nobody has asked whose it is. Everybody walks around it.",
}
func loose_ends() -> Array:
	var out := []
	for e in DB.event_list: if e.needs != "" and s.flags.has(e.needs) and not s.seen_events.has(e.id) and LOOSE.has(e.needs): out.append(LOOSE[e.needs])
	return out

## One concrete lesson from the last fight, taken from what happened.
## An option as the player reads it, with whoever is really waiting named.
func option_text(o: Dictionary) -> String: return String(o.cost).replace("{foe}", DB.enemies[s.story.foe].name)

func lesson() -> String:
	if not s.has("last_fight"): return "The road is longer than it looks from the pier."
	var st: Dictionary = s.last_fight.st
	var who: String = DB.enemies[s.last_fight.foes[0]].name
	if st.last_by == "The sun's bite": return "The third Feed cost you your last %d HP. At two lit teeth, check your HP before you steal." % st.last_n
	if st.get("last_own", false): return "%s took your last %d HP, as it says it will. Leave a little room underneath." % [st.last_by, st.last_n]
	if st.fed == 0: return "You never fed the sun once. Give it a card of the matching suit and that move does not happen. Next turn it is yours."
	if st.mem_wasted >= 2: return "%d stolen Memories expired unused. They only last one turn." % st.mem_wasted
	if st.shell_left >= 14 and st.shell_n >= 2: return "%s gained %d Guard from the %d Shell moves you left intact." % [who if s.last_fight.foes.size() == 1 else "They", st.shell_left, st.shell_n]
	if int(st.get("missed", 0)) >= 6: return "On the last turn you held %s. Fed to the sun, it would have stolen a move from %s and left you %d HP better off." % [st.could_c, st.could_by, st.missed]
	if int(st.get("miss_n", 0)) >= 7: return "On turn %d you held %s. Fed to the sun, it would have stolen a move from %s and left you %d HP better off." % [st.miss_t, st.miss_c, st.miss_by, st.miss_n]
	var late: int = s.last_fight.get("late", 13)
	if s.last_fight.turn >= late - 1: return "The fight ran %d turns. From turn %d the sun strengthens everything. End it sooner." % [s.last_fight.turn, late]
	if st.get("hard_c", "") != "": return "Turn %d was the expensive one: %d HP. %s was still in your hand, and you had the Spark for it." % [int(st.hard_t), int(st.hard_n), st.hard_c]
	if st.worst >= 12: return "The worst blow got %d through, from %s. A long fight gives it more chances to land." % [st.worst, st.worst_by]
	var hard := "Turn %d was the expensive one: %d HP." % [int(st.get("hard_t", 1)), int(st.get("hard_n", st.taken))]
	return hard + " Look at what is coming before you spend your Spark. Sometimes a Shell is worth more than another Fang."
