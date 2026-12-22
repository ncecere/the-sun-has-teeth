extends SceneTree
## Records whole voyages as seed plus commands, so any later build can prove it still plays them the same way.
## -- write          finds a win and an honest loss for each hero, a rank 10 loss or win, a secret win; writes tests/fixtures/voyages/
## The loss is the same careful player losing, never a thrown game.
const DIR := "res://tests/fixtures/voyages/"
static func hash_of(r: Run) -> String: return JSON.stringify([r.s.result, r.s.hp, r.s.gold, r.s.path, r.s.deck, r.s.relics, r.s.stats, r.s.rng], "", true).sha256_text()
static func play(o: Dictionary, policy: String) -> Dictionary:
	var r := Run.create(o)
	var cmds := []
	for i in 6000:
		if r.s.phase == "over": break
		var c := Bot.choose(r, policy, i)
		if r.do(c) != "": return {}
		cmds.append(c)
	return {"open": o, "policy": policy, "content": DB.CONTENT_VERSION, "result": r.s.result, "region": r.region(), "bites": r.s.stats.bites, "turns": r.s.stats.turns, "hash": hash_of(r), "cmds": cmds}
static func replay(d: Dictionary) -> String:
	var r := Run.create(d.open)
	for c in d.cmds:
		var e := r.do(c)
		if e != "": return "refused: " + e
	return hash_of(r)
func _initialize() -> void:
	DB.load_all()
	var a := OS.get_cmdline_user_args()
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DIR))
	var hero := a[1]
	var want := {"win": true, "loss": true}
	if hero == "breakwater": want["rank10"] = true
	for i in 200:
		if want.is_empty(): break
		var d := play({"hero": hero, "seed": "record-%d" % i, "secret": true}, "smart")
		if d.is_empty(): continue
		var k: String = "win" if d.result in ["win", "secret", "secret_loss"] else "loss"
		if d.result != "secret" and k == "win": continue
		if want.has(k):
			_save(hero + "_" + k, d)
			want.erase(k)
		if want.has("rank10"):
			d = play({"hero": hero, "seed": "record-%d" % i, "rank": 10, "secret": true}, "smart")
			if not d.is_empty() and d.region != "salt" and d.region != "market":
				_save(hero + "_rank10", d)
				want.erase("rank10")
	quit()
func _save(n: String, d: Dictionary) -> void:
	var f := FileAccess.open(DIR + n + ".json", FileAccess.WRITE)
	f.store_string(JSON.stringify(d))
	f.close()
	print("%s  seed %s  %s in %s, %d turns, %d bites, %d commands" % [n, d.open.seed, d.result, d.region, d.turns, d.bites, d.cmds.size()])
