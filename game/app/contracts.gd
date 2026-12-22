class_name Contracts
## Puzzle fixtures: a fixed hand, a fixed draw order, a fixed enemy and a turn limit.
static var list: Array = []
static func all() -> Array:
	if list.is_empty() and FileAccess.file_exists("res://game/content/contracts.json"): list = DB.read_json("res://game/content/contracts.json")
	return list
## The order of the list on paper: by crossing, then as written.
static func order() -> Array:
	var l := all()
	var seat := range(l.size())
	seat.sort_custom(func(a, b): return DB.REGIONS[l[a].region].slot * 100 + a < DB.REGIONS[l[b].region].slot * 100 + b)
	return seat
static func build(p: Dictionary) -> Combat:
	var deck := []
	var ids: Array = p.hand + p.draw
	for i in ids.size():
		var u: bool = str(ids[i]).ends_with("+")
		deck.append({"iid": i + 1, "id": str(ids[i]).trim_suffix("+"), "up": 1 if u else 0})
	var order := []
	for i in ids.size(): order.append(str(i + 1))
	var rng := {"deck": 7, "encounter": 7, "relic": 7}
	var foes := []
	for f in p.foes: foes.append({"id": f.id, "hp": f.hp, "max": f.get("max", f.hp), "row": f.get("row", 0), "guard": f.get("guard", 0), "power": f.get("power", 0), "briar": f.get("briar", 0), "phase": f.get("phase", 0), "half": f.get("half", false)}.merged({"moves": f.moves} if f.has("moves") else {}))
	return Combat.start({"streams": rng, "hero": p.hero, "hp": p.hp, "max_hp": maxi(p.hp, DB.HEROES[p.hero].hp), "hunger": p.hunger, "deck": deck, "relics": p.get("relics", []), "foes": foes, "kind": DB.enemies[p.foes[0].id].kind,
		"order": order, "hand": range(1, p.hand.size() + 1), "turn": p.first, "spark": p.get("spark", 3), "start_guard": p.get("guard", 0), "surge": p.get("surge", 0), "facet": p.get("facet", 0), "ivory": p.get("ivory", 0), "orbit": p.get("orbit", 0), "ready": p.get("ready", null)})
