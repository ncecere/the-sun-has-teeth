extends SceneTree
## Prints one bot voyage move by move. -- policy hero seed fight_index
func _initialize() -> void:
	DB.load_all()
	var a := OS.get_cmdline_user_args()
	var r := Run.create({"hero": a[1], "seed": a[2], "classic": true})
	var i := 0
	while r.s.phase != "over" and i < 3000:
		var c := Bot.choose(r, a[0], i)
		var show: bool = r.s.phase == "combat" and r.s.stats.fights == int(a[3])
		if show:
			var f := r.fight
			var x: Dictionary = c.cmd
			var nm: String = f.def(x.iid).name if x.has("iid") else ""
			print("t%d hp%d g%d sp%d hu%d | %s | %s %s -> %s" % [f.s.turn, f.s.hp, f.s.guard, f.s.spark, f.s.hunger, f.s.foes.map(func(q): return "%s %d/%d g%d b%d p%d %s" % [q.id, q.hp, q.max, q.guard, q.briar, q.power, " ".join(q.tiles.map(func(t): return t.k + str(t.n) + t.get("x", "").left(1)))]), x.t, nm, x.get("target", x.get("eid", ""))])
		r.do(c)
		i += 1
	quit()
