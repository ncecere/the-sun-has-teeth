extends SceneTree
## Text-mode player over the real rules, for reviewers and rule checks. Knows only what a player sees.
## tools/play.sh new <file> <hero> <seed> [classic]  |  tools/play.sh <file> <move> [<move> ...]
## Moves are numbers from the printed list; several can be chained and stop at the first refusal.
var r: Run
var moves: Array = []
func _initialize() -> void:
	DB.load_all()
	var a := OS.get_cmdline_user_args()
	var path := ""
	if a[0] == "new":
		path = a[1]
		r = Run.create({"hero": a[2], "seed": a[3], "classic": a.has("classic"), "secret": true})
	else:
		path = a[0]
		if not FileAccess.file_exists(path):
			print("No voyage at %s. Start one with: tools/play.sh new <file> <hero> <seed>" % path)
			quit(1)
			return
		r = Run.load_state(JSON.to_native(JSON.parse_string(FileAccess.get_file_as_string(path))))
		for m in a.slice(1):
			list()
			var i := int(m)
			if i < 0 or i >= moves.size():
				print("No move ", m)
				break
			var before: Combat = r.fight
			var e: String = r.do(moves[i][0])
			if e != "":
				print("Refused: ", e)
				break
			print("> ", moves[i][1])
			if moves[i][0].t == "combat" and before != null: _say(before.ev)
	show()
	list()
	for i in moves.size(): print("  [%d] %s" % [i, moves[i][1]])
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_string(JSON.stringify(JSON.from_native(r.s)))
	f.close()
	quit()
func _say(evs: Array) -> void:
	var out := []
	for e in evs:
		if e.k in ["hurt", "lose"]: out.append("you lose %d" % e.n)
		elif e.k == "dmg": out.append("hit for %s" % e.get("n", "?"))
		elif e.k in ["bite", "phase", "die", "blunt"]: out.append(e.k)
	if not out.is_empty(): print("   ", ", ".join(out))
func plain(t: String) -> String: return t.replace("[b]", "").replace("[/b]", "").replace("*", "")
func cd(id: String, up: int, c: Combat = null, iid: String = "") -> String:
	var d: Dictionary = DB.cards[id]
	return "%s%s (%d, %s, %s): %s" % [d.name, "+" if up else "", c.cost(iid) if c != null else (d.cost[up] if d.cost is Array else d.cost), DB.SUIT_NAME[d.suit], d.get("rarity", ""), plain(Describe.card(d, up, c, iid))]
func tile(t: Dictionary) -> String: return "%s %d%s%s" % [DB.SUIT_NAME.get(t.k, t.k), t.n, " locked" if t.get("lock", false) else "", " (broken)" if t.get("x", "") != "" else ""]
func show() -> void:
	var s := r.s
	var live: Dictionary = r.fight.s if s.phase == "combat" else s
	print("\n== %s  HP %d/%d  gold %d  Hunger %d/3  region %d (%s) stop %d  relics: %s" % [s.hero, live.hp, live.max_hp, s.gold, live.hunger, s.region_i + 1, r.region(), s.path.size(), ", ".join(s.relics.map(func(x): var i: String = x.id if x is Dictionary else x; return DB.relics[i].name + " [" + DB.relics[i].text + "]"))])
	if s.phase == "over":
		print("VOYAGE OVER: ", s.result)
		return
	if s.phase == "combat":
		var c := r.fight.s
		print("Turn %d  HP %d  Guard %d  Spark %d  Hunger %d/3  Surge %d Facet %d Ivory %d  draw %d discard %d fed %d" % [c.turn, c.hp, c.guard, c.spark, c.hunger, c.surge, c.facet, c.ivory, c.draw.size(), c.disc.size(), c.fed.size()])
		if c.hero == "astronomer": print("Orbit: next play is %s.  Dark plays so far: %d" % [["Dawn", "Noon", "Dark"][c.orbit], c.darks])
		if c.regen.size() > 0 or not c.next.is_empty(): print("Owed next turn: %s" % ", ".join(c.next.keys().map(func(k): return "%s %d" % [OWED.get(k, k), c.next[k]]) + c.regen.map(func(x): return "%s %d for %d turns" % [OWED.get(x.what, x.what), x.n, x.turns])))
		print("Ending the turn now costs %d HP.  Memory ready: %s  Memory pending: %s" % [r.fight.forecast_loss(), held(r.fight, c.ready), held(r.fight, c.pending)])
		if c.lot != "": print("Named by the Auctioneer, 1 less: ", DB.cards[c.cards[c.lot].id].name)
		if c.tax != "" or c.tax_next != "": print("Taxed suit now: %s%s  next turn: %s" % [DB.SUIT_NAME.get(c.tax, "none"), " (paid)" if c.tax_used else "", DB.SUIT_NAME.get(c.tax_next, "none")])
		if c.lit != "": print("Engraved tooth lit now: ", DB.cards[c.lit].name)
		for f in c.foes: if f.hp > 0 and r.fight.hp_floor(f) > 0: print("  Enemy %d cannot fall below %d HP until it changes form." % [f.eid, r.fight.hp_floor(f)])
		for f in c.foes: if f.hp > 0: print("  Enemy %d %s HP %d/%d Guard %d Briar %d  intends: %s   %s" % [f.eid, DB.enemies[f.id].name, f.hp, f.max, f.guard, f.briar, " | ".join(f.tiles.map(func(t): return tile(t))), DB.enemies[f.id].get("rule", "")])
		var known := ["eid", "id", "hp", "max", "guard", "briar", "tiles", "row", "hero", "half", "trio", "phase"]
		for f in c.foes:
			var more := []
			for k in f.get("flag", {}): if f.flag[k] or k == "broad": more.append(say_flag(k, f.flag[k]))
			for k in f: if not k in known and (f[k] is int or f[k] is float or f[k] is bool or f[k] is String) and f[k]: more.append(say_flag(k, f[k]))
			if f.get("phase", 0) == 1: more.push_front("second form")
			if f.hp > 0 and not more.is_empty(): print("    Enemy %d counters: %s" % [f.eid, ", ".join(more)])
		var once := used(c.lim)
		var turn := used(c.limt)
		if not once.is_empty(): print("Already used this fight: ", ", ".join(once))
		if not turn.is_empty(): print("Already used this turn: ", ", ".join(turn))
		if not c.teeth.is_empty(): print("Engraved teeth: ", ", ".join(c.teeth.map(func(x): return DB.cards[x].name if x is String and DB.cards.has(x) else str(x))))
		if r.fight.bond() != "" and r.fight.living().size() > 1: print("  Together: ", DB.BONDS[r.fight.bond()])
		if not c.get("still", []).is_empty(): print("  If you feed nothing this turn: ", " ".join(c.still.map(func(q): return Describe.effect(q.fx, q.up, {"id": "", "pool": ""}, [q.fx], 0))))
	elif s.phase == "story": print(DB.events[s.story.id].name, ": ", DB.events[s.story.id].text if s.story.result == "" else s.story.result)
	if s.phase == "story" and s.story.get("reveal", false): print(r.boss_ahead().name, " waits at the end of this road. Its first turns: ", "; ".join(r.boss_ahead().patterns[0].map(func(x): return ", ".join(x.map(func(t): return tile(t))))))
const OWED := {"draw": "draw", "spark": "Spark", "guard": "Guard", "surge": "Surge", "facet": "Facet", "ivory": "Ivory", "keepguard": "keep Guard up to", "power": "Power"}
## Relics, powers and passives that have done their once, by name. Bookkeeping that a player cannot act on stays out.
func used(l: Dictionary) -> Array:
	var out := []
	for k in l:
		if not l[k]: continue
		var id: String = String(k).get_slice(":", 0)
		if DB.relics.has(id):
			if not out.has(DB.relics[id].name): out.append(DB.relics[id].name)
		elif DB.powers.has(id): out.append(DB.powers[id].get("name", id.replace("_", " ").capitalize()))
		elif k == "breakwater": out.append("Orrin's Surge for 5 Guard")
	return out
## A flag in words where the bare name says nothing to a player.
func say_flag(k: String, v) -> String:
	if k == "broad": return "8 Guard at the end of your turn cancels its first open Fang"
	if k in ["wF", "wS", "wT"]: return "a %s already stolen from it" % DB.SUIT_NAME[k[1]]
	const SAY := {"cling": "has already handed one card back", "hurt": "has been hit this turn", "lit": "all three windows lit", "broken": "its Shell has been broken", "wary": "will not fall for a %s card twice this turn", "power": "%s Power, added to each of its Fangs", "coins": "%s coins held", "fruit": "%s fruit hanging", "ripe": "ripened %s times", "folds": "folded %s times", "heals": "healed %s times", "mane": "mane at %s", "bill": "will bill you %s", "egg": "its egg is out"}
	if k == "coins" and int(v) == 1: return "1 coin held"
	if SAY.has(k): return SAY[k] % (DB.SUIT_NAME.get(v, str(v)) if v is String else str(v)) if String(SAY[k]).contains("%s") else SAY[k]
	var n := k.replace("_", " ")
	return n if v is bool or (k == "hurt") else "%s %s" % [n, v]
func held(c: Combat, m) -> String:
	if m == null: return "none"
	return "%s %d%s" % [DB.SUIT_NAME[m.k], c.mem_total(m), " + " + plain(Describe.keepsake(m.get("from", ""))) if not m.has("small") and Describe.keepsake(m.get("from", "")) != "" else ""]
func feed_note(c: Combat, m: Dictionary) -> String:
	var t: Dictionary = c.foe(m.eid).tiles[m.ord]
	var got := c.to_memory(t.k, t.n, m.iid, c.foe(m.eid).id)
	var pre := c.preview({"t": "feed", "iid": m.iid, "eid": m.eid, "ord": m.ord})
	return " -> Memory %s %d%s, Hunger %d%s%s, turn would then cost %d HP" % [DB.SUIT_NAME[got.k], c.mem_total(got), " + " + plain(Describe.keepsake(got.get("from", ""))) if Describe.keepsake(got.get("from", "")) != "" and not got.has("small") else "", pre.get("hunger", 0), _costs(c, pre), " (it will be taken back)" if pre.get("taken_back", false) else "", pre.get("loss", 0)]
## The bite by itself, and whatever else the same feed costs, each by its own size.
func _costs(c: Combat, pre: Dictionary) -> String:
	var all := -int(pre.get("hp", 0))
	var bite: int = mini(all, c.bite_cost()) if pre.get("bite", false) else 0
	return (" (the sun bites for %d)" % bite if pre.get("bite", false) else "") + (" (%d HP more from your relics)" % (all - bite) if all > bite else "")
func act(cmd: Dictionary, t: String) -> void: moves.append([cmd, t])
func list() -> void:
	moves = []
	var s := r.s
	if s.pick != null:
		if s.pick.kind == "draft":
			for i in s.pick.cards.size(): act({"t": "pick", "ids": [i]}, "Take " + cd(s.pick.cards[i].id, s.pick.cards[i].up))
		else: for i in s.pick.from: act({"t": "pick", "ids": [i]}, "%s %s" % [s.pick.kind, cd(r.card(i).id, r.card(i).up) if i is int or i is float else (DB.relics[i].name + ": " + DB.relics[i].text if DB.relics.has(i) else str(i))])
		if s.pick.get("optional", false): act({"t": "pass"}, "Pass")
		return
	match s.phase:
		"map": for n in r.next_nodes(): act({"t": "travel", "node": n.id}, "Go to %s %s" % [n.kind, "(you will not see who)" if n.kind == "ambush" else n.get("foes", []).map(func(x): return DB.enemies[x].name) if n.get("foes", null) != null else ""])
		"combat":
			var c := r.fight
			for m in c.legal():
				var t := ""
				match m.t:
					"play": t = "Play " + cd(c.s.cards[m.iid].id, c.s.cards[m.iid].up, c, m.iid) + (" -> enemy %d" % m.target if m.target >= 0 else "")
					"feed": t = "FEED %s%s to steal enemy %d move %d (%s)" % [c.def(m.iid).name, "+" if c.up(m.iid) else "", m.eid, m.ord + 1, tile(c.foe(m.eid).tiles[m.ord])] + feed_note(c, m)
					"mem": t = "Play Memory %s" % held(c, c.s.ready) + (" -> enemy %d" % m.target if m.target >= 0 else "")
					"pick": t = "Choose " + cd(c.s.cards[m.ids[0]].id, c.s.cards[m.ids[0]].up)
					"end": t = "End turn"
					_: t = str(m)
				act({"t": "combat", "cmd": m}, t)
		"reward":
			for i in s.reward.relics.size(): act({"t": "take_relic", "i": i}, "Relic %s: %s" % [DB.relics[s.reward.relics[i]].name, DB.relics[s.reward.relics[i]].text])
			if not s.reward.done:
				for i in s.reward.cards.size(): if not s.reward.cards[i].get("gone", false): act({"t": "take", "i": i}, "Take " + cd(s.reward.cards[i].id, s.reward.cards[i].up))
				act({"t": "skip"}, "Skip the draft")
			elif s.reward.relics.is_empty(): act({"t": "leave"}, "Leave")
		"shop":
			for m in shop_moves(): act(m[0], m[1])
			act({"t": "leave"}, "Leave")
		"refuge":
			if not s.flags.has("rested"):
				act({"t": "rest", "what": "heal"}, "Sleep, heal %d" % r.rest_amount())
				act({"t": "rest", "what": "cool"}, "Cover the fire, put out every tooth, draw 1 more next fight")
				for c in s.deck: if Run.mendable(c): act({"t": "rest", "what": "upgrade", "iid": c.iid}, "Mend %s -> %s" % [cd(c.id, 0), Describe.card(DB.cards[c.id], 1)])
			act({"t": "leave"}, "Leave")
		"story":
			var o: Array = DB.events[s.story.id].options
			for i in o.size(): if r.fork().do({"t": "option", "i": i}) == "": act({"t": "option", "i": i}, "%s. %s" % [o[i].label, r.option_text(o[i])])
			if r.fork().do({"t": "option", "i": -2}) == "": act({"t": "option", "i": -2}, "Sit a while, heal %d" % ceili(s.max_hp * 0.1))
			if r.fork().do({"t": "leave"}) == "": act({"t": "leave"}, "Leave")
		"bargain":
			for i in s.bargain.relics.size(): act({"t": "bargain", "i": i}, "%s: %s" % [DB.relics[s.bargain.relics[i]].name, DB.relics[s.bargain.relics[i]].text])
			act({"t": "bargain", "i": -1}, "Refuse")
		"gate":
			act({"t": "gate", "go": true}, "Go into the sun")
			act({"t": "gate", "go": false}, "Go home")
func shop_moves() -> Array:
	var o := []
	for i in r.s.shop.cards.size(): o.append([{"t": "buy", "what": "card", "i": i}, "Buy for %d: %s" % [r.price("card", i), cd(r.s.shop.cards[i].id, r.s.shop.cards[i].up)]])
	for i in r.s.shop.relics.size(): o.append([{"t": "buy", "what": "relic", "i": i}, "Buy for 100: %s: %s" % [DB.relics[r.s.shop.relics[i].id].name, DB.relics[r.s.shop.relics[i].id].text]])
	for c in r.s.deck:
		o.append([{"t": "buy", "what": "remove", "iid": c.iid}, "Remove for %d: %s" % [r.price("remove"), DB.cards[c.id].name]])
		if Run.mendable(c): o.append([{"t": "buy", "what": "upgrade", "iid": c.iid}, "Upgrade for 55: %s" % DB.cards[c.id].name])
	return o.filter(func(m): return r.buy_error(m[0]) == "")
