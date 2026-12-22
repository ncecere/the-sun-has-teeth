extends SceneTree
## Card strength, measured. Adds two copies of a card to the starting deck and plays the first region with drafts refused.
## -- <hero> <seeds> <card> [<card> ...]    ("-" plays the bare deck). Prints card, regions cleared, HP left as a share.
func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	for id in a.slice(2):
		var won := 0
		var hp := 0.0
		for i in int(a[1]):
			var r := Run.create({"hero": a[0], "seed": "lab%d" % i, "regions": ["salt", "orchard", "noon"]})
			if id != "-": for k in 2: r._add_card(id)
			for step in 3000:
				if r.s.phase == "over" or r.s.region_i > 0: break
				var c := Bot.choose(r, "smart", step)
				if c.t == "take": c = {"t": "skip"}
				if r.do(c) != "": break
			if r.s.region_i > 0 and r.s.hp > 0:
				won += 1
				hp += float(r.s.hp) / r.s.max_hp
		print("@%s %s %d %.3f" % [a[0], id, won, hp / int(a[1])])
	quit()
