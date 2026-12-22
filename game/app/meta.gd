class_name Meta
## Progression between voyages. Pure functions over the profile dictionary, so tests can drive them.
const STEPS := [3, 8, 15, 24, 36]
const RANKS := ["No changes. The voyage as written.", "Normal enemies have 8% more HP.", "Gold rewards are 10% smaller.", "Elites add 1 to their first Fang each turn.", "Resting heals 20% instead of 25%.", "Bosses have 10% more HP.",
	"Every voyage begins with one tooth lit.", "The first card removal costs 60.", "The third Feed costs 1 more HP.", "Elites and bosses grow restless from turn 10.", "Bosses change at 60% HP."]
const ISLAND := {"breakwater": ["A mooring post", "Nets on the pier", "A second boat", "The harbor light", "Two sets of footprints"], "mirror": ["A swept workbench", "One clear pane", "A shelf of faces", "The great window", "A mirror that waits its turn"],
	"gardener": ["One marked row", "A water barrel", "Marigolds", "The gate, mended", "A flower nobody planted"], "astronomer": ["A pencil stub", "A star chart", "The dome opens", "A second chair", "One dark place in the sky"], "puller": ["A clean apron", "A jar of ivory", "The painted sign", "A waiting room", "One very large tooth"]}
## id: [name, how, icon relic id]
const ACH := {
	"first_feed": ["Something to Chew On", "Feed a card to the sun."], "first_bite": ["Third Course", "Survive a bite."], "first_win": ["Still Standing", "Win a fight."], "no_feed_win": ["No Appetite", "Win an elite or boss fight without feeding."],
	"first_boss": ["Past the Breakers", "Defeat a regional boss."], "win_breakwater": ["Terrible Knots", "Finish a voyage as Orrin."], "win_mirror": ["An Honest Likeness", "Finish a voyage as Sela."], "win_gardener": ["The Unmarked Grave", "Finish a voyage as Yew."],
	"win_astronomer": ["One Star Fewer", "Finish a voyage as Vesper."], "win_puller": ["House Call", "Finish a voyage as Maren."], "three_home": ["Lights on the Water", "Finish voyages with three different pilgrims."], "secret": ["The Last Question", "Win inside the sun."],
	"both_ends": ["Asked and Answered", "Choose both final endings."], "rank3": ["Weathered", "Win a voyage at rank 3 or higher."], "rank6": ["Long Practiced", "Win a voyage at rank 6 or higher."], "rank10": ["Noon Without End", "Win a voyage at rank 10."],
	"contract1": ["Signed", "Solve a contract."], "contract12": ["Paid in Full", "Solve twelve contracts."], "daily": ["Regular Hours", "Finish a daily voyage."], "small_deck": ["Travel Light", "Finish a voyage with 12 or fewer cards."], "big_deck": ["Pack Everything", "Finish a voyage with 24 or more cards."],
	"three_suits": ["Full Set", "Steal a Fang, a Shell and a Star in one fight."], "abstain": ["Fasting", "Finish a voyage after feeding the sun ten cards or fewer."], "big_hit": ["Tidal", "Take 40 HP from one enemy in a single hit."], "close": ["Room Temperature", "Win a fight with 3 HP or less."], "wall": ["Seaworthy", "Hold 40 Guard."],
	"thicket": ["Overgrown", "Put 12 Briar on one enemy."], "quick_elite": ["Brisk", "Defeat an elite by turn 3."], "facets": ["Every Side of It", "Hold 6 Facets."], "ivory": ["A Full Jar", "Hold 8 Ivory."], "letter": ["Postage Due", "Deliver a letter you were asked not to open."], "scholar": ["Field Notes", "Meet 40 different enemies."],
}

static func hero(p: Dictionary, id: String) -> Dictionary:
	if not p.heroes.has(id): p.heroes[id] = {"credits": 0, "wins": 0, "rank": 0, "best_turns": 0, "deaths": 0, "assisted": 0}
	return p.heroes[id]

static func mastery_table() -> Dictionary: return DB.read_json("res://game/content/mastery.json")
static func step(p: Dictionary, id: String) -> int:
	var n := 0
	for s in STEPS: if hero(p, id).credits >= s: n += 1
	return n
## Cards held back from drafts until mastery opens them. Practice mode opens heroes, never the record.
static func locked(p: Dictionary) -> Array:
	var out := []
	var m := mastery_table()
	for id in DB.HERO_ORDER: out.append_array(m[id].slice(step(p, id) * 2))
	return out
static func is_open(p: Dictionary, id: String, demo: bool = false) -> bool:
	if demo and not id in ["breakwater", "mirror"]: return false
	return p.practice or p.unlocked.has(id)
static func how_to_open(id: String) -> String:
	return {"mirror": "Finish 3 fights, win or lose.", "gardener": "Reach a regional boss, or complete 2 attempts.", "astronomer": "Reach a second region, or complete 4 attempts.", "puller": "Finish a voyage with anyone."}.get(id, "")
static func secret_open(p: Dictionary) -> bool:
	return p.wins.size() >= 3

static func _open(p: Dictionary, id: String) -> void:
	if p.unlocked.has(id): return
	p.unlocked.append(id)
	App.new_marks.append(["hero", id])
	App.toast.emit("%s, %s, will sail with you." % [DB.HEROES[id].name, DB.HEROES[id].title], null)

static func give(p: Dictionary, id: String) -> void:
	if p.ach.has(id): return
	p.ach[id] = int(Time.get_unix_time_from_system())
	App.toast.emit("%s. %s" % [ACH[id][0], ACH[id][1]], Art.tex("marks/%s.webp" % id))
	Platform.achieve(id)

## Called after every accepted command.
static func watch(p: Dictionary, r: Run, before: String) -> void:
	for c in r.s.deck: p.seen.cards[c.id] = 1
	for x in r.s.relics: p.seen.relics[x.id] = 1
	if r.s.get("friend", null) != null: p.seen.relics[r.s.friend.id] = 1
	if r.s.story != null: p.seen.events[r.s.story.id] = 1
	if r.s.region_i >= 1 and not p.reached_orchard:
		p.reached_orchard = true
		_open(p, "astronomer")
	if r.s.flags.has("letter_done") and not p.letters.has("delivered"):
		p.letters.append("delivered")
		give(p, "letter")
	if r.fight != null:
		var f := r.fight.s
		if before != "combat" and f.kind == "boss" and not p.reached_boss:
			p.reached_boss = true
			_open(p, "gardener")
		for x in f.foes: p.seen.enemies[x.id] = maxi(1, int(p.seen.enemies.get(x.id, 0)))
		if p.seen.enemies.size() >= 40: give(p, "scholar")
		if f.fed.size() > 0: give(p, "first_feed")
		if f.st.bites > 0 and f.hp > 0: give(p, "first_bite")
		if f.stolen.F > 0 and f.stolen.S > 0 and f.stolen["T"] > 0: give(p, "three_suits")
		if f.guard >= 40: give(p, "wall")
		if f.facet >= 6: give(p, "facets")
		if f.ivory >= 8: give(p, "ivory")
		for x in f.foes: if x.briar >= 12: give(p, "thicket")
		for e in r.fight.ev: if e.k == "dmg" and e.n >= 40: give(p, "big_hit")

static func credit_win(p: Dictionary, r: Run) -> void:
	var key := "%s#%d" % [r.s.get("id", r.s.seed), r.s.stats.wins]
	if p.credited.has(key): return
	p.credited.append(key)
	if p.credited.size() > 80: p.credited = p.credited.slice(-80)
	p.fights += 1
	var was := step(p, r.s.hero)
	hero(p, r.s.hero).credits += 1
	if step(p, r.s.hero) > was:
		var names: Array = mastery_table()[r.s.hero].slice(was * 2, was * 2 + 2).map(func(i): return DB.cards[i].name)
		App.toast.emit("%s mastery %d. %s can now appear in drafts." % [DB.HEROES[r.s.hero].name, was + 1, " and ".join(names)], null)
		App.new_marks.append(["island", r.s.hero, was])
	for id in r.s.last_fight.foes: p.seen.enemies[id] = 2
	give(p, "first_win")
	if r.s.last_fight.kind == "boss": give(p, "first_boss")
	if r.s.last_fight.kind != "normal" and r.s.last_fight.st.fed == 0: give(p, "no_feed_win")
	if r.s.last_fight.kind == "elite" and r.s.last_fight.turn <= 3: give(p, "quick_elite")
	if r.s.history.size() > 0 and r.s.history[-1].get("hp", 99) <= 3 and r.s.history[-1].get("win", false): give(p, "close")
	if p.fights >= 3: _open(p, "mirror")

static func finish(p: Dictionary, r: Run) -> void:
	var key := "end#%s" % r.s.get("id", r.s.seed)
	if p.credited.has(key): return
	p.credited.append(key)
	var res: String = r.s.result
	var h := hero(p, r.s.hero)
	if res in ["loss", "secret_loss"]:
		p.fights += 1
		h.deaths += 1
		if p.fights >= 3: _open(p, "mirror")
	var counts: bool = res != "abandon" and r.s.stats.fights >= 2
	if counts:
		p.attempts += 1
		if p.attempts >= 2: _open(p, "gardener")
		if p.attempts >= 4: _open(p, "astronomer")
	var won: bool = res in ["win", "secret", "secret_loss"]
	var assisted: bool = r.s.assist.values().has(true)
	if won:
		h.wins += 1
		if assisted: h.assisted += 1
		p.wins[r.s.hero] = int(p.wins.get(r.s.hero, 0)) + 1
		if h.best_turns == 0 or r.s.stats.turns < h.best_turns: h.best_turns = r.s.stats.turns
		if r.s.mode == "voyage" and r.s.rank >= h.rank and h.rank < 10: h.rank = mini(10, r.s.rank + 1)
		_open(p, "puller")
		give(p, "win_" + r.s.hero)
		if p.wins.size() >= 3: give(p, "three_home")
		for n in [3, 6, 10]: if r.s.rank >= n: give(p, "rank%d" % n)
		if r.s.deck.size() <= 12: give(p, "small_deck")
		if r.s.deck.size() >= 24: give(p, "big_deck")
		if r.s.stats.fed <= 10: give(p, "abstain")
		if not p.endings.has(r.s.hero): p.endings.append(r.s.hero)
		App.new_marks.append(["home", r.s.hero])
	if res == "secret": give(p, "secret")
	if r.s.flags.has("letter") and not p.letters.has("kept"): p.letters.append("kept")
	if r.s.mode == "daily" and res != "abandon":
		give(p, "daily")
		var d: String = r.s.seed
		p.daily[d] = maxi(int(p.daily.get(d, 0)), score(r.s))
	p.history.push_front({"hero": r.s.hero, "result": res, "seed": r.s.seed, "rank": r.s.rank, "mode": r.s.mode, "when": int(Time.get_unix_time_from_system()), "region": r.s.regions[mini(r.s.region_i, r.s.regions.size() - 1)], "stop": r.s.path.size(), "by": r.s.get("last_fight", {}).get("st", {}).get("last_by", ""),
		"deck": r.s.deck.map(func(c): return [c.id, c.up]), "relics": r.s.relics.map(func(x): return x.id), "stats": r.s.stats.duplicate(), "assist": assisted, "regions": r.s.regions.duplicate(), "mods": r.s.mods.duplicate(), "seconds": int(r.s.get("played_s", 0)), "locked": r.s.locked.duplicate()})
	p.history = p.history.slice(0, 40)
	for k in ["fed", "bites", "dealt", "mem", "gold", "bosses"]: p.totals[k] = int(p.totals.get(k, 0)) + int(r.s.stats[k])

static func score(s: Dictionary) -> int:
	return s.stats.wins * 100 + s.stats.elites * 100 + s.stats.bosses * 400 + s.gold + s.hp * 5 + (1500 if s.won else 0) - s.stats.bites * 20

static func final_choice(p: Dictionary, id: String) -> void:
	if not p.finals.has(id): p.finals.append(id)
	if p.finals.size() >= 2: give(p, "both_ends")

static func daily(day: String = "") -> Dictionary:
	if day == "": day = Time.get_date_string_from_system(true)
	var seed_text := "%s-r%d" % [day, DB.CONTENT_VERSION]
	var h := Rng.seed_from("daily/" + seed_text)
	var st := {"daily": h}
	var mods: Array = Run.MODS.keys()
	return {"seed": seed_text, "hero": DB.HERO_ORDER[Rng.below(st, "daily", 5)], "rank": Rng.below(st, "daily", 4), "mods": [mods[Rng.below(st, "daily", mods.size())]], "mode": "daily", "locked": [], "secret": false}

## Bring a demo logbook into the full game: once, only when the player says so, and only ever adding.
static func demo_summary(d: Dictionary) -> String:
	var bits := []
	for id in ["breakwater", "mirror"]:
		if d.heroes.has(id) and int(d.heroes[id].credits) > 0: bits.append("%s, mastery %d" % [DB.HEROES[id].name, step(d, id)])
	bits.append("%d achievements" % d.ach.size())
	bits.append("%d codex pages" % (d.seen.cards.size() + d.seen.enemies.size() + d.seen.relics.size() + d.seen.events.size()))
	return ". ".join(bits) + "."
static func import_demo(p: Dictionary, d: Dictionary) -> void:
	if p.get("demo_import", 0) == 1: return
	p["demo_import"] = 1
	for id in ["breakwater", "mirror"]:
		if d.heroes.has(id):
			var a := hero(p, id)
			a.credits = maxi(int(a.credits), int(d.heroes[id].credits))
		if d.unlocked.has(id) and not p.unlocked.has(id): p.unlocked.append(id)
	for id in d.ach: if ACH.has(id) and not p.ach.has(id): p.ach[id] = d.ach[id]
	for k in ["cards", "enemies", "relics", "events"]:
		for id in d.seen[k]: p.seen[k][id] = maxi(int(p.seen[k].get(id, 0)), int(d.seen[k][id]))
	p.fights = maxi(int(p.fights), int(d.fights))
	p.attempts = maxi(int(p.attempts), int(d.attempts))
	if p.attempts > 0: p.tutorial = maxi(int(p.tutorial), int(d.tutorial))
	if p.attempts >= 2: _open(p, "gardener")
	if p.attempts >= 4: _open(p, "astronomer")
