class_name Describe
## Card text built from typed effect data. Every phrase goes through tr() style keys via T().

static func T(s: String) -> String:
	return TranslationServer.translate(s)

## up: 0 or 1. c: optional Combat for live numbers. bb: wrap live numbers in colour.
static func card(d: Dictionary, up: int, c: Combat = null, iid: String = "") -> String:
	var out := PackedStringArray()
	var fx: Array = d.fx
	var i := 0
	while i < fx.size():
		var line := effect(fx[i], up, d, fx, i, c, iid)
		if line != "": out.append(line)
		i += 1
	if d.get("motley", false): out.append(T("Can steal any suit."))
	if d.get("keep", false): out.append(T("Stays in hand."))
	if d.get("junk", false): out.append(T("Lose 2 HP if this is in your hand when you end your turn. The sun will take it.") if d.has("hold") else T("Does nothing. Pay to be rid of it."))
	if d.get("burn", false): out.append(T("Burn."))
	return " ".join(out)

static func _n(e: Dictionary, up: int) -> int:
	return int(e.n[up]) if e.has("n") else 0

const COND := {"fed": "If you fed this turn", "unfed": "If you have not fed this turn", "mem_ready": "If a Memory is ready", "mem_played": "If you played a Memory this turn", "guard": "If you have Guard",
	"tguard": "If the target has Guard", "tbriar": "If the target has Briar", "field": "If any enemy has Briar", "low": "At half HP or less", "small": "With 6 or fewer cards left in the fight",
	"kill": "If this defeats an enemy", "combo": "If your previous play this turn was another suit", "prevF": "If your previous play this turn was Fang", "prevS": "If your previous play this turn was Shell",
	"prevT": "If your previous play this turn was Star", "play3": "If this is your third play this turn", "landed2": "If both hits landed", "surge2": "With 2 or more Surge", "surge3": "With 3 or more Surge",
	"facet3": "With 3 or more Facets", "hungry": "If any tooth is lit", "hunger2": "If two teeth are lit", "dawn": "If in Dawn", "noon": "If in Noon", "dark": "If in Dark", "spent": "If you did"}
const BONUS := {"hungry": "if any tooth is lit", "unfed": "if you have not fed this turn", "noon": "if in Noon", "dark": "if in Dark", "dawn": "if in Dawn", "prevF": "if your previous play this turn was Fang", "tguard": "if the target has Guard",
	"tbriar": "if the target has Briar", "combo": "if your previous play this turn was another suit"}
const PER := {"surge": "per Surge", "facet": "per Facet", "ivory": "per Ivory", "hunger": "per lit tooth", "field": "per enemy Briar stack across the field", "tbriar": "per Briar on it", "plays": "per earlier play this turn",
	"fedcount": "per card fed this fight", "darks": "per Dark play this fight", "enemies": "per enemy"}
const WHAT := {"spark": "Spark", "surge": "Surge", "facet": "Facet", "ivory": "Ivory", "guard": "Guard"}

static func _live(e: Dictionary, up: int, d: Dictionary, c: Combat, iid: String) -> String:
	var n := _n(e, up)
	if c == null or iid == "" or e.op != "deal" or not c.s.hand.has(iid): return str(n)
	var edge := _edge(e, d, c, iid)
	return str(n) if edge == 0 or _spread(e) else "%d+%d" % [n, edge]

## What the light adds to this card's first hit, and only to that one.
static func _edge(e: Dictionary, d: Dictionary, c: Combat, iid: String) -> int:
	if c == null or iid == "" or e.op != "deal" or not c.s.hand.has(iid) or not c.s.hero == "astronomer" or c.s.orbit != 1: return 0
	for x in d.fx: if x.op == "deal": return 2 + c.stat("noon_edge") if is_same(x, e) else 0
	return 0
static func _spread(e: Dictionary) -> bool: return int(e.get("hits", 1)) > 1 or e.has("hits_src") or e.has("hif") or e.get("all", false) or e.get("others", false)

static func effect(e: Dictionary, up: int, d: Dictionary, fx: Array, i: int, c: Combat = null, iid: String = "") -> String:
	var n := _n(e, up)
	var s := ""
	var prev: Dictionary = fx[i - 1] if i > 0 else {}
	if e.get("src", "") == "spent": for k in i: if fx[k].op == "spend": prev = fx[k]  # what was given up, however many lines ago
	match e.op:
		"deal":
			var num := _live(e, up, d, c, iid)
			var to := T(" to all enemies") if e.get("all", false) else (T(" to each other enemy") if e.get("others", false) else "")
			if i > 0 and e.has("if") and prev.op == "deal" and prev.n == e.n and prev.get("hits", 1) == e.get("hits", 1) and not e.has("src") and prev.get("all", false) == e.get("all", false) and not e.get("others", false): s = T("Do that again.") if _edge(prev, d, c, iid) == 0 else T("Deal %d again.") % n
			elif e.has("hits_src"): s = T("Deal {n} once plus once per Facet spent.")
			elif e.has("hif"): s = T("Deal {n}.") + " " + T("If you played a Memory this turn, hit twice instead.")
			elif e.has("src") and n == 0: s = T("Also deal your Guard{cap}.") if e.src == "guard" else T("Deal {p} {per}.")
			else:
				s = T("Deal {n}") + to
				if int(e.get("hits", 1)) == 2: s += T(" twice")
				if e.has("src"): s += _per(e, up, prev)
				if e.has("bif"): s += T(" plus {b} ") + T(BONUS[e.bif])
				s += "."
			s = s.replace("{n}", num)
			if d.id == "red_shift" and i == 0: s = s.replace(".", "") + T(" to one enemy") + "."
			var edge := _edge(e, d, c, iid)
			if edge > 0 and _spread(e): s += " " + T("First hit +%d.") % edge
		"guard":
			if e.get("again", false): s = T("Gain that much again.")
			elif n == 0 and e.has("src"): s = T("Gain {p} Guard {per}.")
			else:
				s = T("Gain {n} Guard")
				if e.has("src"): s += _per(e, up, prev)
				if e.has("bif"): s += T(" plus {b} ") + T(BONUS[e.bif])
				s += "."
		"draw":
			if n == 0 and not e.has("src"): return ""
			s = T("Draw {n}") if not e.has("src") else T("Draw {p} {per} plus {n}")
			s += "."
		"spark": s = T("Gain {n} Spark.")
		"surge", "facet", "ivory":
			if i > 0 and prev.op == "surgecap": return ""
			if e.has("src"): s = T("Gain 1 Surge per enemy hit.")
			elif n == 0: return ""
			else: s = T("Gain {n} %s." % _plural(WHAT[e.op], n))
		"surgecap": return T("For this combat raise the Surge cap by {n} and gain that much Surge.").replace("{n}", str(n))
		"next":
			match e.what:
				"draw": s = T("Next turn draw {n} more.")
				"briarall": s = T("Next turn apply {n} Briar to all enemies.")
				"keepguard": s = T("Up to {n} Guard stays with you next turn.")
				"spark": s = T("Gain {n} Spark next turn.")
				_: s = T("Next turn gain {n} %s." % _plural(WHAT[e.what], n))
		"regen": s = T("For the next {t} turns gain {n} Facet at turn start.").replace("{t}", str(e.turns[up]))
		"briar":
			s = T("Apply {n} Briar")
			if e.has("src"): s += _per(e, up, prev)
			if e.get("all", false): s += T(" to each enemy") if d.id == "cuttings" else (T(" to each") if i > 0 and prev.get("all", false) else T(" to all enemies"))
			elif not _aims_before(fx, i): s += T(" to one enemy")
			s += "."
		"briardouble": s = T("Double remaining Briar on each survivor.")
		"spend":
			if e.what == "briar": s = T("Remove all Briar from one enemy.") if e.get("max", false) else T("Remove up to {n} Briar from one enemy.")
			elif e.get("max", false): s = T("Spend all %s." % _plural(WHAT[e.what], 9))
			elif d.id == "split_decision": return T("Spend 1 Facet if able to gain 1 Spark.")
			else: s = T("Spend up to {n} %s." % _plural(WHAT[e.what], n))
		"orbit": s = T("Advance {n} extra Orbit step.")
		"hold": s = T("Hold Orbit for this play.")
		"back": s = T("Turn the Orbit back 1 instead of advancing.")
		"enter": s = T("Enter %s instead of advancing." % ["Dawn", "Noon", "Dark"][e.phase])
		"discard": s = T("Discard {n} if able.")
		"burnhand": s = T("Burn {n} card from your hand.")
		"recover": s = T("Return {n} card from discard to hand.")
		"make": s = T("Add a %s to your hand." % DB.cards[e.id].name)
		"heal": s = T("Heal {p} per Facet spent.") if e.has("src") and e.src == "spent" and d.pool == "mirror" else (T("Heal {p} per Briar removed.") if e.has("src") else T("Heal {n} HP."))
		"hurt": s = T("Deal {n} to every enemy.") if e.get("all", false) else T("Deal {n} to the first enemy.")
		"losehp": s = T("Lose {n} HP.")
		"hunger": s = T("Raise Hunger by {n}.") if n > 0 else T("Reduce Hunger by 1.")
		"wild": s = T("Your next Feed this turn can steal any suit.")
		"recall": s = T("If no Memory is ready, your pending one is ready now.")
		"memup": s = T("Your ready Fang or Shell Memory grows by {n}.")
		"blunt": s = T("Weaken the first Fang of every enemy by {n}.") if e.get("all", false) else T("Weaken the target's first Fang by {n}.")
		"still":
			var inner := effect(e.fx, up, d, [e.fx], 0)
			s = T("End this turn without feeding: ") + inner[0].to_lower() + inner.substr(1)
		"power": s = T(DB.powers[e.id].text)
		"hothouse": s = T("For {n} enemy phases Briar triggers twice and decays only once.")
		"nodecay": s = T("Briar does not fade next enemy phase.")
		"bank": s = T("Keep your Facets this turn.")
		_: s = "?" + e.op
	if e.has("per"): s = s.replace("{p}", str(e.per[up]))
	if e.has("src"): s = s.replace("{per}", T(_per_word(e, prev)))
	if e.has("bonus"): s = s.replace("{b}", str(e.bonus[up]))
	s = s.replace("{cap}", (T(" up to %d") % e.cap) if e.has("cap") else "").replace("{n}", str(n))
	if e.has("if") and d.id != "split_decision":
		if d.id == "dawn_raid": return s
		if e.get("others", false): s = "Also " + s[0].to_lower() + s.substr(1)
		s = T(COND[e["if"]]) + ", " + s[0].to_lower() + s.substr(1)
	elif d.id == "split_decision" and e.op == "spark": return ""
	return s

static func _aims_before(fx: Array, i: int) -> bool:
	for k in i:
		if fx[k].op == "deal" or fx[k].op == "blunt" or (fx[k].op == "briar" and not fx[k].get("all", false)) or (fx[k].op == "spend" and fx[k].what == "briar"): return true
	return false
static func _plural(w: String, n: int) -> String:
	return "Facets" if w == "Facet" and n != 1 else w
static func _per_word(e: Dictionary, prev: Dictionary) -> String:
	if e.src == "spent":
		var w: String = prev.get("what", "")
		if w == "": w = "surge"
		return {"surge": "if spent" if int(prev.get("n", [9])[0]) == 1 else "per Surge", "facet": "per Facet spent", "ivory": "per Ivory spent", "briar": "per Briar removed"}[w]
	return PER.get(e.src, "")
static func _per(e: Dictionary, up: int, prev: Dictionary) -> String:
	var word := T(_per_word(e, prev))
	var s := " plus %d %s" % [e.per[up], word] if word != "if spent" else " plus %d if spent" % e.per[up]
	if e.has("cap"): s += T(", up to %d bonus") % e.cap
	return s

const KEYWORDS := {
	"Guard": "Blocks damage until your next turn begins.",
	"Spark": "Pays for cards. You get 3 each turn and never hold more than 9.",
	"Surge": "Orrin's tide. It stays between turns. Holds 4 unless a card raises the cap.",
	"Facet": "Sela's shards. Up to 2 become 3 Guard each when you end your turn. Holds 6.",
	"Briar": "Hits its host for its full count before it acts. Guard can stop it. Then half fades. Up to 12.",
	"Orbit": "Dawn gives 2 Guard. Noon adds 2 to the first hit. Every third Dark play draws 1. Each play moves it on.",
	"Ivory": "Maren's pulled teeth. She starts each fight with 3. Feeding adds one per lit tooth. Holds 8.",
	"Burn": "Gone until this fight ends once played.",
	"Memory": "A stolen move. Free to play once, on the turn after you steal it, and it counts as a play. It fades if you wait. Feed a card printed at 0 and you only get half of what a Memory could have held, rounded up, and no keepsake.",
	"Hunger": "Each Feed lights a tooth. The third one bites: 5 HP, straight through Guard, and the teeth go dark.",
	"Power": "Added to each of this enemy's Fangs from its next reveal.",
	"Weaken": "Lowers a move that is already showing. A weakened move makes a weaker Memory.",
	"Brine": "Clutter. Costs 1 to clear and does nothing.",
	"Shard": "A free 4 damage. Burns when played.",
	"Feed": "Once per turn, give the sun a card to cancel a matching enemy move. The card is gone for this fight. The move is yours next turn.",
	"Replay": "Playing the same card again in one turn costs 1 more Spark each time.",
}
static func keywords_in(text: String) -> Array:
	var out := []
	for k in KEYWORDS:
		if text.contains(k): out.append(k)
	if text.contains("tooth is lit") or text.contains("teeth are lit") or text.contains("lit tooth"): out.append("Hunger")
	return out

## What a move stolen from this enemy does besides its number, or "".
static func keepsake(enemy: String) -> String:
	var g: Array = DB.enemies[enemy].get("gift", []) if DB.enemies.has(enemy) else []
	var out := []
	for i in g.size():
		var t := effect(g[i], 0, {"id": "", "pool": ""}, g, i)
		if g[i].op == "next":  # whole sentences, so another language can put the time where it belongs
			var n := int(g[i].n[0])
			match g[i].what:
				"draw": t = T("Draw {n} more on the turn after.")
				"spark": t = T("Gain {n} Spark on the turn after.")
				"briarall": t = T("Apply {n} Briar to all enemies on the turn after.")
				"keepguard": t = T("Up to {n} Guard stays with you into the turn after.")
				_: t = T("Gain {n} %s on the turn after." % _plural(WHAT[g[i].what], n))
			t = t.replace("{n}", str(n))
		out.append(t[0].to_lower() + t.substr(1) if i == 0 else t)
	return "" if out.is_empty() else T("When played:") + " " + " ".join(out)
