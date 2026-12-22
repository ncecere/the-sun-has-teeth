extends SceneTree
## Balance simulator. godot --headless --path . -s tools/sim.gd -- policy hero first_seed count [rank]
## Prints one JSON line per voyage. Bot results are tuning signals, never human win rates.
func _initialize() -> void:
	DB.load_all()
	var a := OS.get_cmdline_user_args()
	for i in range(int(a[2]), int(a[2]) + int(a[3])):
		var r := Bot.voyage({"hero": a[1], "seed": "sim%d" % i, "rank": int(a[4]) if a.size() > 4 else 0, "secret": true, "classic": i % 2 == 0}, a[0])
		var fights: Array = r.s.history.filter(func(h): return h.k == "fight")
		var drafts: Array = r.s.history.filter(func(h): return h.k in ["take", "skip"])
		print("@" + JSON.stringify({"policy": a[0], "hero": a[1], "seed": i, "result": r.s.result, "region": r.s.region_i, "stop": r.s.path.size(), "deck": r.s.deck.size(), "fights": fights.map(func(f): return [f.kind, f.turns, f.lost, f.win, f.foes, f.changed]), "drafts": drafts, "stats": r.s.stats, "relics": r.s.relics.size()}))
	quit()
