class_name Bot
## Scripted players for tests and tuning. They submit the same commands a person would.
## Policies: random, greedy, guard, never_feed, always_feed, smart (one-turn lookahead).

static func voyage(o: Dictionary, policy: String, cap: int = 6000) -> Run:
	var r := Run.create(o)
	var i := 0
	while r.s.phase != "over" and i < cap:
		var c := choose(r, policy, i)
		var e := r.do(c)
		if e != "":
			push_error("bot %s rejected: %s %s" % [policy, c, e])
			break
		i += 1
	return r

static func choose(r: Run, policy: String, i: int) -> Dictionary:
	var s := r.s
	if s.pick != null: return _pick(r)
	match s.phase:
		"map":
			var n := r.next_nodes()
			if policy == "random" or policy == "greedy": return {"t": "travel", "node": n[Rng.seed_from(s.seed + str(s.rev)) % n.size()].id}
			var best: Dictionary = n[0]
			var bv := -999
			for x in n:
				var v: int = {"normal": 3, "elite": 5 if s.hp * 100 > s.max_hp * 70 else -5, "refuge": 9 if s.hp * 100 < s.max_hp * 75 else 4, "shop": 6 if s.gold > 80 else 1, "story": 3, "boss": 0, "hoard": 6 if s.hunger < 2 else 2, "ambush": 4 if s.hp * 100 > s.max_hp * 60 else -3}[x.kind]
				if v > bv:
					bv = v
					best = x
			return {"t": "travel", "node": best.id}
		"combat": return {"t": "combat", "cmd": _fight(r.fight, policy, i)}
		"reward":
			if not s.reward.relics.is_empty(): return {"t": "take_relic", "i": 0}
			if s.reward.done: return {"t": "leave"}
			var b := -1
			var bs := 22 + maxi(0, s.deck.size() - 14) * 4
			for k in s.reward.cards.size():
				if s.reward.cards[k].get("gone", false): continue
				var v := card_value(r, s.reward.cards[k].id)
				if v > bs:
					bs = v
					b = k
			return {"t": "take", "i": b} if b >= 0 else {"t": "skip"}
		"shop":
			for k in s.shop.relics.size():
				if r.buy_error({"what": "relic", "i": k}) == "": return {"t": "buy", "what": "relic", "i": k}
			if r.buy_error({"what": "remove"}) == "":
				for c in s.deck:
					if c.starter and c.id == "sounding": return {"t": "buy", "what": "remove", "iid": c.iid}
			for k in s.shop.cards.size():
				if r.buy_error({"what": "card", "i": k}) == "" and card_value(r, s.shop.cards[k].id) > 40: return {"t": "buy", "what": "card", "i": k}
			return {"t": "leave"}
		"refuge":
			if s.flags.has("rested"): return {"t": "leave"}
			if s.hp * 100 < s.max_hp * 68: return {"t": "rest", "what": "heal"}
			var u := best_upgrade(r)
			return {"t": "rest", "what": "upgrade", "iid": u} if u >= 0 else {"t": "rest", "what": "heal"}
		"story":
			if s.story.result != "": return {"t": "leave"}
			var e: Dictionary = DB.events[s.story.id]
			for k in e.options.size():
				var o: int = (k + int(s.rev)) % e.options.size()
				if r.req_ok(e.options[o]) == "" and not (e.options[o].fx[0][0] == "fight" and s.hp * 2 < s.max_hp): return {"t": "option", "i": o}
			return {"t": "option", "i": -1}
		"bargain": return {"t": "bargain", "i": (s.rev % 3) if s.max_hp > 20 else -1}
		"gate": return {"t": "gate", "go": true}
	return {"t": "abandon"}

static func card_value(r: Run, id: String) -> int:
	var d: Dictionary = DB.cards[id]
	var v: int = {"common": 30, "uncommon": 40, "rare": 52, "starter": 5}.get(d.rarity, 0)
	if d.pool == r.s.hero: v += 6
	var suits := {"F": 0, "S": 0, "T": 0}
	for c in r.s.deck: suits[DB.cards[c.id].suit] += 1
	if suits[d.suit] <= 3: v += 6
	v += Rng.seed_from(id + r.s.seed) % 9
	return v - r.count(id) * 12

static func best_upgrade(r: Run) -> int:
	var b := -1
	var bv := -1
	for c in r.s.deck:
		if not Run.mendable(c): continue
		var v := card_value(r, c.id) + (8 if not c.starter else 0)
		if v > bv:
			bv = v
			b = c.iid
	return b

static func _pick(r: Run) -> Dictionary:
	var p: Dictionary = r.s.pick
	match p.kind:
		"remove":
			for i in p.from:
				if r.card(i).id == "sounding": return {"t": "pick", "ids": [i]}
		"upgrade":
			var b: int = p.from[0]
			for i in p.from:
				if card_value(r, r.card(i).id) > card_value(r, r.card(b).id): b = i
			return {"t": "pick", "ids": [b]}
	return {"t": "pick", "ids": [p.from[0]]}

static func _fight(c: Combat, policy: String, i: int) -> Dictionary:
	var l := c.legal()
	if policy == "random": return l[Rng.seed_from("%d/%d/%d" % [i, c.s.rev, c.s.hp]) % l.size()]
	if c.s.pick != null:
		var pf: Array = c.s.pick.from
		var best: String = pf[0]
		for x in pf:
			var a := _worth(c, x)
			if (c.s.pick.kind == "recover") == (a > _worth(c, best)): best = x
		return {"t": "pick", "ids": [best]}
	if policy == "smart": return _smart(c, l)
	var loss := c.forecast_loss()
	if policy != "never_feed" and not c.s.fed_turn:
		var best_f = null
		var bn := 0 if policy == "always_feed" else 5
		for x in l:
			if x.t != "feed" or (c.s.hunger == 2 and c.s.hp <= c.bite_cost() + (0 if policy == "always_feed" else loss + 6)): continue
			var t: Dictionary = c.s.foes[x.eid].tiles[x.ord]
			var v := int(t.n) * (3 if t.k == "F" else 1) - _worth(c, x.iid) / 4 + (4 if t.k == "T" else 0)
			if v > bn:
				bn = v
				best_f = x
		if best_f != null: return best_f
	var bestc: Dictionary = {"t": "end"}
	var bv := 0
	for x in l:
		var v := 0
		if x.t == "mem": v = 50
		elif x.t == "play":
			var d := c.def(x.iid)
			if d.get("junk", false): v = 1
			else:
				v = 10 + 4 * int(d.cost[c.up(x.iid)])
				if d.suit == "S": v += (14 if loss > 0 else -8) * (2 if policy == "guard" else 1)
				if d.suit == "F": v += 6
				if d.suit == "T": v += 9
		elif x.t == "struggle": v = 5
		if x.get("target", -1) >= 0: v += clampi(20 - c.s.foes[x.target].hp / 4, 0, 20)
		if v > bv:
			bv = v
			bestc = x
	return bestc

static func _worth(c: Combat, iid: String) -> int:
	var d := c.def(iid)
	if d.get("junk", false): return -10
	return {"starter": 10, "common": 18, "uncommon": 26, "rare": 36, "token": 8}[d.rarity] + 4 * int(d.cost[0]) + 6 * c.up(iid)

## Beam search over this turn's plays. Scores the position after the enemy phase without peeking at draws.
static func _smart(c: Combat, l: Array) -> Dictionary:
	var beam := [[c, null, 0]]
	var best := _score(c)
	var best_cmd: Dictionary = {"t": "end"}
	for depth in 5:
		var next := []
		var seen := {}
		for b in beam:
			var node: Combat = b[0]
			if node.s.over != "" or node.s.pick != null: continue
			var used := {}
			for x in node.legal():
				if x.t == "end": continue
				var key := "%s|%s|%s|%s" % [x.t, node.s.cards[x.iid].id + str(node.s.cards[x.iid].up) if x.has("iid") else "", x.get("target", x.get("eid", -1)), x.get("ord", -1)]
				if used.has(key): continue
				used[key] = 1
				var f := node.fork()
				# hide the real draw order so lookahead cannot cheat
				Rng.shuffle({"h": 12345}, "h", f.s.draw)
				if f.do(x) != "": continue
				var sig := "%s/%s/%s/%s/%s" % [f.s.guard, f.s.spark, f.s.hand.size(), f.s.foes.map(func(q): return [q.hp, q.guard, q.briar]), f.s.fed.size()]
				if seen.has(sig): continue
				seen[sig] = 1
				next.append([f, b[1] if b[1] != null else x, _score(f)])
		if next.is_empty(): break
		next.sort_custom(func(a, b): return a[2] > b[2])
		beam = next.slice(0, 5)
		if beam[0][2] > best:
			best = beam[0][2]
			best_cmd = beam[0][1]
	return best_cmd

static func _score(c: Combat) -> int:
	if c.s.over == "loss": return -100000
	if c.s.over == "win": return 100000 + c.s.hp * 20 - c.s.hunger * 15
	var v := 0
	var loss := c.forecast_loss()
	if loss >= c.s.hp: return -50000 + c.s.hp
	v += (c.s.hp - loss) * 20
	for f in c.s.foes:
		if f.hp > 0: v -= 60 + f.hp * 9 + f.power * 30 - mini(f.briar, 12) * 14 - (0)
	v -= [0, 30, 75][c.s.hunger]
	if c.s.pending != null: v += 45 + (int(c.s.pending.n) * 6 if c.s.pending.k != "T" else 60)
	v += c.s.surge * 16 + c.s.facet * 14 + c.s.ivory * 12 + c.s.powers.size() * 90 + int(c.s.next.get("spark", 0)) * 30 + int(c.s.next.get("draw", 0)) * 25
	for i in c.s.fed: v -= _worth(c, i)
	# Somebody has to end the fight: a deck that has fed away its attacks can only stand there.
	var blows := attacks_left(c)
	if blows < 5: v -= [420, 230, 120, 55, 20][blows]
	return v
static func attacks_left(c: Combat) -> int:
	var n := 0
	for pile in [c.s.hand, c.s.draw, c.s.disc]: for i in pile: if is_attack(c, i): n += 1
	return n
## A Fang of your own deck that will come round again. Shards, bills and other clutter do not count.
static func is_attack(c: Combat, i: String) -> bool: return c.def(i).suit == "F" and not c.def(i).get("junk", false) and not c.s.cards[i].has("temp")
