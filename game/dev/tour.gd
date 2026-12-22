extends Node
## Development only. Scripted captures: godot --path . -- --shots --save-root=user://shots <scenario...>
var out := "res://tests/out/"
func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out))
	await get_tree().process_frame
	var list := []
	for a in OS.get_cmdline_user_args(): if not a.begins_with("--"): list.append(a)
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--size="):
			var p := a.trim_prefix("--size=").split("x")
			get_window().size = Vector2i(int(p[0]), int(p[1]))
	App.settings.intro_seen = true
	for i in 3: await get_tree().process_frame
	for s in list:
		if has_method("s_" + s): await call("s_" + s)
		else: print("no scenario ", s)
	get_tree().quit()
func w(t: float) -> void: await get_tree().create_timer(t).timeout
var pre := ""
func shot(n: String) -> void:
	n = pre + n
	await RenderingServer.frame_post_draw
	var im := get_viewport().get_texture().get_image()
	var sz := get_window().size
	im.save_png(ProjectSettings.globalize_path(out + "%s_%dx%d.png" % [n, sz.x, sz.y]))
	print("shot ", n)
func fight(hero: String, foes: Array, stg: String, kind: String = "normal", reg: Array = ["salt", "orchard", "noon"], ri: int = 0, deck: Array = [], relics: Array = []) -> Node:
	App.new_run({"hero": hero, "seed": "shots", "regions": reg})
	App.run.s.region_i = ri
	for d in deck: App.run._add_card(d, 0)
	for r in relics: App.run._gain_relic(r)
	App.run.s.stats.fights = 5
	App.run._begin_fight({"foes": foes, "kind": kind, "stage": stg})
	App.main.show_screen("combat", {"fresh": true})
	return App.main.screen
func hand(s: Node, suit: String) -> String:
	for i in s.c.s.hand: if s.c.def(i).suit == suit: return i
	return ""
func s_fight() -> void:
	var s := fight("breakwater", ["tithe_crab"], "stage_salt_1")
	await w(1.4)
	await shot("fight_a")
	s.select(hand(s, "F"))
	await w(0.4)
	await shot("fight_b")
	s.propose_first()
	await w(0.4)
	await shot("fight_c")
	s.commit_feed()
	await w(0.3)
	await shot("fight_d")
	await w(0.9)
	s.submit({"t": "end"})
	await w(0.45)
	await shot("fight_e")
	await w(2.0)
	await shot("fight_f")
	s.memory_pressed()
	await w(0.28)
	await shot("fight_g")
	await w(0.8)
func s_heroes() -> void:
	for x in [["mirror", ["glass_locust", "bark_witch"], "stage_orchard_2", "normal", 1], ["gardener", ["the_city_that_swims"], "stage_salt_4", "boss", 0], ["astronomer", ["ninefold_lion"], "stage_noon_2", "elite", 2], ["puller", ["postmistress"], "stage_marsh_3", "normal", 1]]:
		var s := fight(x[0], x[1], x[2], x[3], ["salt", "marsh" if x[0] == "puller" else "orchard", "noon"], x[4], [], ["relic_00", "relic_05", "relic_09"])
		await w(2.6)
		await shot("hero_" + x[0])
## A profile with some history, for screens that would otherwise be empty.
func lived() -> void:
	App.profile = App.fresh_profile()
	var p: Dictionary = App.profile
	p.attempts = 9
	p.fights = 41
	p.unlocked = DB.HERO_ORDER.duplicate()
	p.wins = {"breakwater": 2, "mirror": 1, "astronomer": 1}
	for x in [["breakwater", 26], ["mirror", 16], ["gardener", 9], ["astronomer", 12], ["puller", 4]]: Meta.hero(p, x[0]).credits = x[1]
	Meta.hero(p, "breakwater").rank = 3
	for i in DB.card_list.size(): if i % 3 != 1: p.seen.cards[DB.card_list[i].id] = 1
	for i in DB.enemy_list.size(): if i % 4 != 2: p.seen.enemies[DB.enemy_list[i].id] = 2
	for i in DB.relic_list.size(): if i % 3 != 0: p.seen.relics[DB.relic_list[i].id] = 1
	for i in DB.event_list.size(): if i % 2 == 0: p.seen.events[DB.event_list[i].id] = 1
	for k in Meta.ACH.keys().slice(0, 13): p.ach[k] = 1766000000
func voyage(hero: String = "breakwater", steps: int = 0, reg: Array = ["salt", "orchard", "noon"], seed_text: String = "tour") -> void:
	App.new_run({"hero": hero, "seed": seed_text, "regions": reg})
	for i in steps: if App.run.s.phase != "over": App.run.do(Bot.choose(App.run, "greedy", i))
## Walk a bot voyage until the wanted phase shows up.
func until(phase: String, hero: String = "breakwater", reg: Array = ["salt", "orchard", "noon"], skip: int = 0) -> void:
	for n in 40:
		voyage(hero, 0, reg, "tour%d" % n)
		App.run.s.gold = 260
		var k := 0
		for i in 900:
			if App.run.s.phase == "over": break
			if App.run.s.phase == phase and App.run.s.pick == null:
				if phase != "story" or App.run.s.story.result == "":
					k += 1
					if k > skip: return
			App.run.s.hp = App.run.s.max_hp
			if App.run.fight != null: App.run.fight.s.hp = maxi(App.run.fight.s.hp, 30)
			App.run.do(Bot.choose(App.run, "greedy", i))
func see(name: String, sc: String, args: Dictionary = {}, wait: float = 1.3) -> void:
	App.main.show_screen(sc, args)
	await w(wait)
	await shot(name)
func s_front() -> void:
	App.main.show_screen("intro")
	await w(0.6)
	await shot("setup")
	App.main.close_modal()
	await w(1.0)
	await shot("intro")
	App.save_profile()
	await see("title", "title")
	await see("slots", "slots")
	await see("hub_new", "hub")
	await see("heroes_new", "heroes")
	App.main.open_modal(Pause.Book.new())
	await w(0.4)
	await shot("settings")
func s_hub() -> void:
	lived()
	await see("hub", "hub")
	await w(1.5)
	await shot("hub_settled")
	var had: Dictionary = App.profile.wins.duplicate()
	for id in DB.HERO_ORDER: App.profile.wins[id] = 1
	App.profile["island_seen"] = {}
	await see("hub_whole_0", "hub", {}, 0.3)
	for i in 3:
		await w(0.8)
		await shot("hub_whole_%d" % (i + 1))
	App.profile.wins = had
	App.main.show_screen("hub")
	await w(0.5)
	App.main.screen._home("mirror")
	await w(0.4)
	await shot("hub_home")
	App.main.close_modal()
	await see("heroes", "heroes", {"hero": "astronomer"}, 1.0)
	await see("custom", "custom")
	await see("feats", "feats")
func s_codex() -> void:
	lived()
	for t in ["cards", "enemies", "relics", "events", "words"]: await see("codex_" + t, "codex", {"tab": t}, 0.7)
func s_road() -> void:
	lived()
	until("map", "breakwater")
	await see("chart_new", "chart", {"fresh": true}, 0.5)
	await w(1.4)
	await shot("chart_a")
	until("map", "mirror", ["market", "marsh", "under"], 5)
	await see("chart_b", "chart")
	until("reward", "mirror")
	await see("reward", "reward")
	until("shop", "gardener", ["market", "orchard", "noon"])
	await see("shop", "shop")
	until("refuge", "astronomer")
	await see("refuge", "refuge")
func s_road2() -> void:
	lived()
	until("story", "puller", ["market", "marsh", "under"])
	await see("story", "story")
	App.main.screen._opt(0)
	await w(1.0)
	await shot("story_b")
	until("bargain", "breakwater")
	await see("bargain", "bargain")
	voyage()
	App.run.s.phase = "gate"
	await see("gate", "gate")
	until("reward", "breakwater", ["salt", "orchard", "noon"], 3)
	Piles.deck(App.run)
	await w(0.5)
	await shot("deck")
	App.main.close_all()
	Piles.inspect("riptide")
	await w(0.5)
	await shot("inspect")
	App.main.close_all()
	Piles.enemy_card("the_city_that_swims")
	await w(0.8)
	await shot("enemy_card")
	App.main.close_all()
	Piles.choose("Upgrade which card?", App.run.s.deck.map(func(c): return {"key": c.iid, "id": c.id, "up": 0}), 1, func(_x): pass, true, true)
	await w(0.5)
	await shot("choose")
func s_ends() -> void:
	lived()
	voyage("breakwater", 60)
	App.run.s.phase = "over"
	App.run.s.result = "loss"
	await see("end_loss", "end")
	for h in ["breakwater", "gardener"]:
		voyage(h, 60)
		App.run.s.phase = "over"
		App.run.s.won = true
		App.run.s.result = "win"
		await see("end_win_" + h, "end", {}, 2.0)
	App.main.screen._next()
	App.main.screen._next()
	await w(0.8)
	await shot("end_summary")
	App.unsaved_end = true  # as after a disk that refused
	App.main.screen._summary()
	await w(0.5)
	await shot("end_unsaved")
	App.unsaved_end = false
	voyage("astronomer", 60)
	App.run.s.result = "secret"
	App.run.s.won = true
	App.run.s.phase = "over"
	await see("end_secret", "end", {}, 5.0)
	App.main.screen._choose("island")
	await w(4.0)
	await shot("end_island")
	App.run.s.result = "demo"
	await see("end_demo", "end")
	await see("credits", "credits", {}, 4.0)
func s_contracts() -> void:
	lived()
	await see("contracts", "contracts")
	if Contracts.all().is_empty(): return
	load("res://game/ui/screens/contracts.gd").begin(0)
	await w(2.4)
	await shot("contract_fight")
	for m in Contracts.all()[0].solution:
		while App.main.screen.playing or App.main.screen.end_b.disabled: await w(0.1)
		App.main.screen.submit(m)
	await w(4.0)
	if App.run != null and App.run.fight.s.over != "win": push_error("the first contract was not won")
	await shot("contract_won")
func feed_any(s: Node, suit: String = "") -> bool:
	for m in s.c.legal():
		if m.t == "feed" and (suit == "" or s.c.def(m.iid).suit == suit):
			s.submit(m)
			return true
	return false
func s_bite() -> void:
	var s := fight("puller", ["kite_eel", "toll_gull"], "stage_market_1", "normal", ["market", "marsh", "under"], 0)
	s.c.s.hunger = 2
	s._sync(s._snap(s.c))
	await w(1.4)
	await shot("bite_a")
	for m in s.c.legal():
		if m.t == "feed":
			s.sel = m.iid
			s.prop = {"eid": m.eid, "ord": m.ord}
			s._refresh()
			break
	await w(0.3)
	await shot("bite_b")
	feed_any(s)
	for i in 5:
		await w(0.16)
		await shot("bite_c%d" % i)
func s_boss() -> void:
	var s := fight("mirror", ["the_bride_of_thorns"], "stage_orchard_4", "boss", ["salt", "orchard", "noon"], 1, ["cut_to_pieces", "hand_mirror"], ["relic_01", "relic_07", "tin_compass"])
	await w(0.7)
	await shot("boss_a")
	await w(1.8)
	s.c.s.foes[0].hp = int(s.c.s.foes[0].max / 2) + 2
	s._sync(s._snap(s.c))
	var iid := hand(s, "F")
	if iid == "":
		iid = s.c.s.hand[0]
		s.c.s.cards[iid].id = "sounding"
		s._sync(s._snap(s.c))
	s.submit({"t": "play", "iid": iid, "target": 0})
	for i in 5:
		await w(0.28)
		await shot("boss_b%d" % i)
	s.submit({"t": "end"})
	await w(1.2)
	await shot("boss_c")
	await w(1.4)
	await shot("boss_d")
func s_deaths() -> void:
	var s := fight("gardener", ["blot_toad", "envelope_bat"], "stage_marsh_2", "normal", ["market", "marsh", "under"], 1)
	await w(1.4)
	await shot("death_a")
	s.c.s.foes[0].hp = 1
	var iid := hand(s, "F")
	s.submit({"t": "play", "iid": iid, "target": 0})
	for i in 4:
		await w(0.2)
		await shot("death_b%d" % i)
	await w(0.6)
	s.c.s.hp = 1
	s.c.s.guard = 0
	s.submit({"t": "end"})
	await w(1.4)
	await shot("death_c")
	await w(0.6)
	await shot("death_d")
func s_final() -> void:
	App.new_run({"hero": "astronomer", "seed": "shots", "regions": ["salt", "orchard", "noon"]})
	App.run.s.region_i = 2
	App.run._begin_fight({"foes": [DB.region_enemies("sun", "final")[0]], "kind": "final", "stage": "stage_sun"})
	App.main.show_screen("combat", {"fresh": true})
	await w(2.6)
	await shot("final_a")
func s_big() -> void:
	App.settings.text_scale = 1.5
	UI.rebuild()
	pre = "big_"
	await s_fight()
	var s := fight("astronomer", ["bark_witch", "soot_moth"], "stage_orchard_3", "normal", ["salt", "orchard", "noon"], 1)
	await w(1.6)
	s.c._draw(8 - s.c.s.hand.size())
	s._sync(s._snap(s.c))
	await w(0.8)
	await shot("full_hand")
	s.select(s.order[3])
	s.propose_first()
	await w(0.6)
	await shot("full_feed")
	s = fight("breakwater", ["ink_bailiff", "net_widow"], "stage_salt_3", "normal", ["salt", "orchard", "noon"], 0, ["long_slack", "full_stomach"])
	await w(1.6)
	for id in ["long_slack", "full_stomach"]:
		for i in s.c.s.hand: if s.c.s.cards[i].id == id: s.c.do({"t": "play", "iid": i, "target": 1 if id == "long_slack" else -1})
	s._sync(s._snap(s.c))
	await w(0.5)
	await shot("long_note")
	s.select(hand(s, "F"))
	s.propose_first()
	await w(0.6)
	await shot("long_feed")
	pre = ""
	await see("big_heroes", "heroes")
	lived()
	until("shop", "gardener")
	await see("big_shop", "shop")
	until("story", "puller")
	await see("big_story", "story")
	until("map", "breakwater", ["salt", "orchard", "noon"], 2)
	await see("big_chart", "chart")
## The Feed question against a tall boss and a crowd, at both print sizes, and a chart late in a voyage.
func s_asks() -> void:
	for big in [1.0, 1.5]:
		App.settings.text_scale = big
		UI.rebuild()
		pre = "ask_%d_" % int(big * 100)
		var s := fight("breakwater", ["the_city_that_swims"], "stage_salt_4", "boss", ["salt", "orchard", "noon"])
		await w(2.4)
		s.select(hand(s, "F"))
		s.propose_first()
		await w(0.6)
		await shot("city")
		s = fight("gardener", ["pruner", "glass_locust", "soot_moth"], "stage_orchard_3", "normal", ["salt", "orchard", "noon"], 1)
		await w(1.6)
		s.select(hand(s, "F"))
		s.propose_first()
		await w(0.6)
		await shot("trio")
		s.cancel(false)
		s.select(s.order[2])
		await w(0.5)
		await shot("raised")
		s.cancel(false)
		s.c.s.cards[s.order[2]].id = "undertakers_discount"
		App.main.show_screen("combat")  # the picture has to be of the card it asks about
		s = App.main.screen
		await w(1.6)
		s.select(s.order[2])
		s.propose_first()
		await w(0.6)
		await shot("long")
		s = fight("breakwater", ["tithe_crab"], "stage_salt_1", "normal", ["salt", "orchard", "noon"])
		await w(1.4)
		s.cards[s.order[-1]].hot = true
		s._fan()
		s._refresh()
		await w(0.5)
		await shot("hover")
		pre = ""
		until("map", "breakwater", ["salt", "orchard", "noon"], 2)
		App.run.s.relics = DB.relic_list.slice(0, 14).map(func(d): return {"id": d.id, "n": 0})
		await see("ask_%d_chart" % int(big * 100), "chart")
	App.settings.text_scale = 1.0
	UI.rebuild()
func s_tutorial() -> void:
	App.new_run({"hero": "breakwater", "seed": "t", "tutorial": true, "classic": true})
	App.act({"t": "travel", "node": 0})
	App.main.show_screen("combat", {"fresh": true})
	await w(1.8)
	await shot("tut_a")
	feed_any(App.main.screen, "F")
	await w(1.8)
	await shot("tut_b")
## Film strips: quarter-size frames about 50 ms apart, so motion can be judged on paper.
func strip(n: String, count: int = 20, gap: float = 0.045) -> void:
	var fr: Array[Image] = []
	for i in count:
		await RenderingServer.frame_post_draw
		var im := get_viewport().get_texture().get_image()
		im.resize(640, int(640.0 * im.get_height() / im.get_width()), Image.INTERPOLATE_BILINEAR)
		fr.append(im)
		for k in maxi(1, int(round(gap * 30.0))): await get_tree().process_frame
	var cols := 4
	var fh := fr[0].get_height()
	var out_im := Image.create(cols * 640, ceili(float(count) / cols) * fh, false, fr[0].get_format())
	for i in count: out_im.blit_rect(fr[i], Rect2i(0, 0, 640, fh), Vector2i((i % cols) * 640, (i / cols) * fh))
	out_im.save_jpg(ProjectSettings.globalize_path(out + "strip_%s%s.jpg" % [pre, n]), 0.86)
	print("shot strip_", pre, n)
func s_strips1() -> void:
	var s := fight("breakwater", ["kelp_hound"], "stage_salt_3")
	await strip("entrance", 16)
	await w(0.8)
	feed_any(s, "F")
	await strip("feed", 20)
	await w(0.6)
	s.submit({"t": "play", "iid": hand(s, "S"), "target": -1})
	await strip("guard", 24, 0.06)
	s.submit({"t": "end"})
	await strip("enemy_turn", 28)
	await w(1.0)
	if s.c.s.ready != null:
		s.submit({"t": "mem", "target": 0 if s.c.s.ready.k == "F" else -1})
		await strip("memory_strike", 24, 0.05)
func s_strips2() -> void:
	var s := fight("puller", ["knife_monger"], "stage_market_3", "normal", ["market", "marsh", "under"], 0)
	s.c.s.hunger = 2
	s._sync(s._snap(s.c))
	await w(1.5)
	feed_any(s)
	await strip("bite", 24)
	await w(0.8)
	s.c.s.foes[0].hp = 2
	s.submit({"t": "play", "iid": hand(s, "F"), "target": 0})
	await strip("kill_and_reward", 32, 0.07)
func s_strips3() -> void:
	var s := fight("gardener", ["mother_of_tides"], "stage_under_4", "boss", ["market", "marsh", "under"], 2)
	await strip("boss_entrance", 20, 0.07)
	await w(1.2)
	s.c.s.foes[0].hp = int(s.c.s.foes[0].max / 2) + 1
	var iid := hand(s, "F")
	s.submit({"t": "play", "iid": iid, "target": 0})
	await w(1.2)
	s.submit({"t": "end"})
	await strip("boss_changes", 40, 0.1)
	App.main.go("chart", {"fresh": true})
	await strip("jaws_transition", 16, 0.034)
func s_strips4() -> void:
	voyage("mirror", 0, ["market", "marsh", "under"])
	App.main.show_screen("chart", {"fresh": false})
	await w(1.2)
	App.main.screen.travel(App.main.screen._reach()[0].id)
	await strip("chart_travel", 28, 0.05)
	until("reward", "mirror")
	App.main.show_screen("reward")
	await strip("reward_deal", 12)
	await w(0.5)
	App.main.screen._take(0)
	await strip("reward_take", 12)

## The legal opening of the trailer: 4 HP, 19 coming, one card to the sun, and the whale's own blow back. See docs/store/TRAILER.md.
func staged(p: Dictionary, stg: String) -> Node:
	App.new_run({"hero": p.hero, "seed": "trailer", "classic": true})
	App.run.s.hp = p.hp
	App.run.fight = Contracts.build(p)
	App.run.s.combat = App.run.fight.s
	App.run.s.phase = "combat"
	App.run.s.fight_info = {"foes": p.foes.map(func(f): return f.id), "kind": "boss", "stage": stg, "reward": ""}
	App.main.show_screen("combat", {"fresh": false})
	return App.main.screen
func s_trailer() -> void:
	var p: Dictionary = DB.read_json("res://tests/fixtures/trailer.json")
	var s := staged(p, "stage_salt_4")
	await w(1.0)
	await shot("trailer_a")
	for i in p.solution.size():
		s.submit(p.solution[i])
		if i in [0, 5]: await strip("trailer_%d" % i, 20)
		await w(2.6 if p.solution[i].t == "end" else 0.9)
		await shot("trailer_%s" % "bcdefg"[i])

## A recorded winning voyage played up to one command, then shown as the player would see it.
func recorded(name: String, upto: int) -> void:
	var d: Dictionary = DB.read_json("res://tests/fixtures/voyages/%s.json" % name)
	App.new_run({"hero": d.open.hero, "seed": "x"})
	App.run = Run.create(d.open)
	for i in upto: App.run.do(d.cmds[i])
	App.main.show_screen(App.run.s.phase if App.run.s.phase != "map" else "chart", {})
## Store pictures. Real states only: tools/shots.sh --size=1920x1080 store
func s_store() -> void:
	lived()
	App.settings.hints = false
	var p: Dictionary = DB.read_json("res://tests/fixtures/trailer.json")
	p.hp = 12  # as it stands this turn kills; with the theft it does not
	var s := staged(p, "stage_salt_4")
	await w(1.0)
	s.select(hand(s, "F"))
	s.propose_first()
	await w(0.7)
	await shot("store_1_steal")
	s = fight("mirror", ["glass_locust", "bark_witch"], "stage_orchard_2", "normal", ["salt", "orchard", "noon"], 1, ["hall_of_mirrors", "refraction"], ["relic_00", "relic_05", "relic_09"])
	await w(2.6)
	await shot("store_2_orchard")
	for x in [["astronomer_win", 406, "store_3_regent"], ["gardener_win", 244, "store_4_three"], ["puller_win", 368, "store_5_tides"], ["mirror_win", 508, "store_6_hunger"], ["breakwater_win", 254, "store_7_ink"]]:
		recorded(x[0], x[1])
		await w(2.8)
		await shot(x[2])
	var d: Dictionary = DB.read_json("res://tests/fixtures/voyages/mirror_win.json")
	var r := Run.create(d.open)
	var n := 0
	for i in d.cmds.size():
		if r.s.phase == "map" and r.s.region_i == 1 and r.s.path.size() == 3:
			n = i
			break
		r.do(d.cmds[i])
	recorded("mirror_win", n)
	await w(1.6)
	await shot("store_8_route")

## Frame times in the heaviest scenes, screen load times, and memory over ten whole voyages.
func s_perf() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	var out_l := []
	for set_up in [["two enemies", "gardener", ["kelp_hound", "salt_giant"], "stage_market_3", "normal"], ["boss", "breakwater", ["the_city_that_swims"], "stage_salt_4", "boss"], ["final boss", "mirror", ["the_first_hunger"], "stage_sun", "final"]]:
		var s := fight(set_up[1], set_up[2], set_up[3], set_up[4])
		await w(0.5)
		var ft := PackedFloat32Array()
		var cost := PackedFloat32Array([0.0])
		var t0 := Time.get_ticks_usec()
		var last := t0
		var n := 0
		while Time.get_ticks_usec() - t0 < 9000000:
			await get_tree().process_frame
			var now := Time.get_ticks_usec()
			ft.append((now - last) / 1000.0)
			last = now
			if is_instance_valid(s) and s.is_inside_tree() and not s.playing and App.run.s.phase == "combat":
				App.run.fight.s.hp = maxi(App.run.fight.s.hp, 40)
				for f in App.run.fight.s.foes: f.hp = maxi(f.hp, 30)
				var cmd: Dictionary = Bot.choose(App.run, "greedy", n).cmd
				var a := Time.get_ticks_usec()
				s.submit(cmd)
				cost.append((Time.get_ticks_usec() - a) / 1000.0)
				n += 1
				last = Time.get_ticks_usec() - (last * 0 + int(cost[-1] * 1000))
			elif App.run.s.phase != "combat": break
		ft.sort()
		cost.sort()
		out_l.append("  one command: median %.1f ms, worst %.1f, commands %d" % [cost[cost.size() / 2], cost[-1], n])
		out_l.append("%s: frames %d, median %.2f ms, p95 %.2f, p99 %.2f, worst %.1f" % [set_up[0], ft.size(), ft[ft.size() / 2], ft[int(ft.size() * 0.95)], ft[int(ft.size() * 0.99)], ft[-1]])
	var mem := []
	App.settings.speed = 2
	for r in 11:
		App.new_run({"hero": DB.HERO_ORDER[r % 5], "seed": "perf%d" % r})
		var n := 0
		while App.run.s.phase != "over" and n < 5000:
			var ph: String = App.run.s.phase
			App.act(Bot.choose(App.run, "greedy", n))
			n += 1
			if App.run.s.phase != ph:
				App.main.show_screen({"map": "chart", "combat": "combat", "reward": "reward", "shop": "shop", "refuge": "refuge", "story": "story", "bargain": "bargain", "gate": "gate", "over": "end"}[App.run.s.phase], {"fresh": false})
				await get_tree().process_frame
				await get_tree().process_frame
		mem.append("%.0f" % (Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0) + "/%.0f" % (Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0) + "/%d" % int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)))
	out_l.append("after each voyage, MB main/video/nodes: " + " ".join(mem))
	for x in ["hub", "chart", "codex", "heroes"]:
		if x == "chart": App.new_run({"hero": "breakwater", "seed": "x"})
		Art.cache.clear()
		var t := Time.get_ticks_usec()
		App.main.show_screen(x)
		await RenderingServer.frame_post_draw
		out_l.append("open %s cold: %.0f ms" % [x, (Time.get_ticks_usec() - t) / 1000.0])
	for l in out_l: print("shot ", l)
	print("shot device ", OS.get_processor_name(), ", ", RenderingServer.get_video_adapter_name(), ", ", OS.get_name(), " ", OS.get_version(), ", window ", get_window().size, ", ", OS.get_static_memory_peak_usage() / 1048576, " MB peak")

## Where a frame goes: switch layers off one at a time in an idle fight.
func _ms(sec: float = 1.2) -> String:
	var vp := get_viewport().get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(vp, true)
	await w(0.2)
	var n := 0
	var t0 := Time.get_ticks_usec()
	var pr := 0.0
	var gpu := 0.0
	var cpu := 0.0
	while Time.get_ticks_usec() - t0 < sec * 1e6:
		await get_tree().process_frame
		pr += Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0
		gpu += RenderingServer.viewport_get_measured_render_time_gpu(vp)
		cpu += RenderingServer.viewport_get_measured_render_time_cpu(vp)
		n += 1
	return "%.2f ms/frame (process %.2f, render cpu %.2f, gpu %.2f) draws %d" % [(Time.get_ticks_usec() - t0) / 1000.0 / n, pr / n, cpu / n, gpu / n, Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)]
func s_layers() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	var s := fight("gardener", ["kelp_hound", "salt_giant"], "stage_market_3")
	await w(1.5)
	print("shot all ", await _ms())
	for c in s.get_children():
		if c is CanvasItem and c.visible:
			c.visible = false
			c.set_process(false)
			print("shot without %s %s: " % [c.get_class() if c.get_script() == null else c.get_script().resource_path.get_file(), c.name], await _ms(0.5))
			c.visible = true
			c.set_process(true)
	s.visible = false
	print("shot nothing visible ", await _ms(0.6))
	s.process_mode = Node.PROCESS_MODE_DISABLED
	print("shot nothing at all ", await _ms(0.6))

func s_cost() -> void:
	var s := fight("gardener", ["kelp_hound", "salt_giant"], "stage_market_3")
	await w(1.5)
	var t := func(n: String, f: Callable) -> void:
		var a := Time.get_ticks_usec()
		for i in 10: f.call()
		print("shot %s %.2f ms" % [n, (Time.get_ticks_usec() - a) / 10000.0])
	t.call("save_run", App.save_run)
	t.call("save_profile", App.save_profile)
	t.call("fork", func(): s.c.fork())
	t.call("snap", func(): s._snap(s.c))
	t.call("forecast", func(): s.c.forecast_loss())
	t.call("legal", func(): s.c.legal())
	t.call("sync", func(): s._sync(s._snap(s.c)))
	t.call("refresh", func(): s._refresh())
	t.call("watch", func(): Meta.watch(App.profile, App.run, "combat"))
## Layout check: a trio, a tall boss with counters, a keepsake Memory, a Memory strike.
func s_layout() -> void:
	var s := fight("astronomer", ["bark_witch", "shard_stag", "soot_moth"], "stage_orchard_3", "normal", ["salt", "orchard", "noon"], 1, ["patient_star"], ["relic_00", "relic_05", "relic_09"])
	await w(1.6)
	await shot("lay_trio")
	s = fight("puller", ["debt_collector"], "stage_market_4", "boss", ["market", "orchard", "noon"], 0, [], ["relic_00", "relic_05", "relic_09", "relic_02"])
	await w(2.8)
	await shot("lay_boss")
	s.select(hand(s, "F"))
	await w(0.3)
	s.propose_first()
	await w(0.4)
	await shot("lay_feed")
	s.commit_feed()
	await w(1.6)
	s.submit({"t": "end"})
	await w(3.2)
	await shot("lay_memory")
	s.memory_pressed()
	for i in 5:
		await w(0.11)
		await shot("lay_strike%d" % i)
	s = fight("gardener", ["brass_mantis"], "stage_noon_2", "normal", ["market", "orchard", "noon"], 2)
	await w(1.8)
	await shot("lay_solo")
	s = fight("mirror", ["glass_locust", "fruit_thief"], "stage_orchard_2", "normal", ["market", "orchard", "noon"], 1)
	await w(1.8)
	s.select(hand(s, "S"))
	await w(0.4)
	await shot("lay_pair")
## What fights beside what, what waits for a hungry turn, and the counters that say so.
func s_bonds() -> void:
	var s := fight("breakwater", ["ink_bailiff", "net_widow"], "stage_salt_3", "normal", ["salt", "orchard", "noon"], 0, ["long_slack", "full_stomach"])
	await w(1.8)
	for id in ["long_slack", "full_stomach"]:
		for i in s.c.s.hand: if s.c.s.cards[i].id == id: s.c.do({"t": "play", "iid": i, "target": 1 if id == "long_slack" else -1})
	s._sync(s._snap(s.c))
	await w(0.6)
	await shot("bond_pair")
	s.select(hand(s, "F"))
	s.propose_first()
	await w(0.5)
	await shot("bond_feed")
	s = fight("puller", ["dark_matron", "page_of_suns", "starved_comet"], "stage_noon_3", "normal", ["salt", "orchard", "noon"], 2)
	await w(1.8)
	await shot("bond_trio")
	Piles.enemy(s.c, 1)
	await w(0.4)
	await shot("bond_study")
	App.main.close_modal()
	s = fight("mirror", ["the_city_that_swims"], "stage_salt_4", "boss", ["salt", "orchard", "noon"], 0)
	await w(2.8)
	s.c.s.foes[0].flag["wF"] = 1
	s.c.s.foes[0].flag["wT"] = 1
	s._sync(s._snap(s.c))
	await w(0.5)
	await shot("bond_city")
	Piles.enemy(s.c, 0)
	await w(0.4)
	await shot("bond_city_study")
	App.main.close_modal()
	App.new_run({"hero": "breakwater", "seed": "bond", "regions": ["salt", "orchard", "noon"]})
	App.run.open_event("crab_court")
	await see("bond_story", "story", {}, 0.8)
	await see("bond_heroes", "heroes", {}, 0.8)
## Somebody walking along, someone lying in wait, and a debt in the hand.
func s_company() -> void:
	var i := 0
	for x in [["somebodys_dog", ["rope_mother", "kelp_hound"], "stage_salt_3"], ["the_patient_snail", ["pocket_choir", "kite_eel", "stilt_walker"], "stage_market_2"], ["the_unpaid_gull", ["matchbox_king", "brass_mantis"], "stage_noon_5"], ["the_spare_shadow", ["grave_hen", "pruner"], "stage_orchard_5"], ["the_smallest_ferry", ["lidless", "moon_calf"], "stage_under_5"], ["somebodys_dog", ["wet_accountant", "quill_boar"], "stage_marsh_5"]]:
		App.new_run({"hero": DB.HERO_ORDER[i % 5], "seed": "company", "regions": ["salt", "orchard", "noon"]})
		App.run.s.friend = {"id": x[0], "left": 3}
		App.run._add_card("old_grief")
		App.run.s.stats.fights = 5
		if i == 0:
			App.run._enter_region()
			await see("co_chart", "chart")
		App.run._begin_fight({"foes": x[1], "kind": "normal", "stage": x[2]})
		App.main.show_screen("combat", {"fresh": true})
		await w(1.7)
		await shot("co_%d" % i)
		if i == 0:
			App.main.screen.submit({"t": "end"})
			await strip("co_dog", 20, 0.12)
		i += 1
	for id in ["somebodys_dog", "itemized_bill", "signpost_painter"]:
		App.new_run({"hero": "puller", "seed": "co", "regions": ["salt", "orchard", "noon"]})
		App.run.s.gold = 50
		App.run.open_event(id)
		await see("co_ev_" + id, "story", {}, 0.8)
## Every chart shape, and each region's merchant and refuge.
func s_places() -> void:
	var all := [["salt", "orchard", "noon"], ["market", "marsh", "under"]]
	for i in 6:
		App.new_run({"hero": DB.HERO_ORDER[i % 5], "seed": "place%d" % i, "regions": all[i / 3]})
		App.run.s.region_i = i % 3
		App.run._enter_region()
		App.run.s.gold = 180
		App.main.show_screen("chart", {})
		await w(0.7)
		await shot("chart_%d_%s" % [i, App.run.s.shapes[-1]])
		App.run._open_shop()
		App.main.show_screen("shop", {})
		await w(0.9)
		await shot("shop_" + App.run.region())
		App.run.s.shop = null
		App.run.s.phase = "refuge"
		App.main.show_screen("refuge", {})
		await w(0.9)
		await shot("refuge_" + App.run.region())

## Screens that carry their own paper: logbooks, contracts, filters, custom voyage, reward choice, the opening.
func s_desk() -> void:
	lived()
	App.save_profile()
	until("map", "breakwater")
	App.save_run()
	for i in 5: App.solved(i)
	App.main.close_modal()
	await see("slots", "slots")
	await see("contracts", "contracts", {"i": 1})
	await see("contracts_one", "contracts", {"i": 5})
	await see("contracts_three", "contracts", {"i": 11})
	await see("custom", "custom")
	await see("codex_cards", "codex", {"tab": "cards"}, 1.0)
	var x = App.main.screen
	x.rare = "rare"
	x.query = "guard"
	x._more()
	x._list()
	x.layout()
	await w(0.6)
	await shot("codex_filter")
	voyage("mirror", 0, ["market", "marsh", "under"])
	App.main.show_screen("chart", {"fresh": true})
	await w(0.35)
	await shot("chart_arrive")
	await w(1.2)
	await shot("chart_labels")
	until("reward", "mirror")
	App.run.s.reward.cards[1].up = 1
	await see("reward_open", "reward")
	App.main.screen._choose(1)
	await w(0.4)
	await shot("reward_chosen")
func s_opening() -> void:
	App.settings.setup_seen = true
	App.main.show_screen("intro")
	for i in 20:
		await shot("open_%02d" % i)
		await w(0.42)
	App.profile = App.fresh_profile()
	App.run = null
	await see("title_blank", "title")
	load("res://game/ui/screens/title.gd").begin()
	await w(1.8)
	await shot("begin_first")

## Every pilgrim swings once and is swung at once, frame by frame.
func _moves(list: Array) -> void:
	for x in list:
		var s := fight(x[0], [x[1]], x[2], "normal", x[3], x[4])
		await w(1.5)
		s.submit({"t": "play", "iid": hand(s, "F"), "target": 0})
		await strip("move_" + x[0], 16, 0.034)
		await w(0.5)
		s.submit({"t": "end"})
		await strip("foe_" + x[1], 20, 0.05)
		await w(1.0)
func s_moves1() -> void: await _moves([["breakwater", "tithe_crab", "stage_salt_2", ["salt", "orchard", "noon"], 0], ["mirror", "toll_gull", "stage_market_2", ["market", "orchard", "noon"], 0], ["gardener", "quill_boar", "stage_marsh_2", ["market", "marsh", "noon"], 1]])
func s_moves2() -> void: await _moves([["astronomer", "bark_witch", "stage_orchard_2", ["salt", "orchard", "noon"], 1], ["puller", "brass_mantis", "stage_noon_2", ["salt", "orchard", "noon"], 2]])

## Each pilgrim's own finishing move: the big hit that uses their tool.
func s_moves3() -> void:
	for x in [["mirror", "toll_gull", "stage_market_2", ["market", "orchard", "noon"], 0], ["gardener", "quill_boar", "stage_marsh_2", ["market", "marsh", "noon"], 1], ["astronomer", "bark_witch", "stage_orchard_2", ["salt", "orchard", "noon"], 1], ["puller", "brass_mantis", "stage_noon_2", ["salt", "orchard", "noon"], 2]]:
		var s := fight(x[0], [x[1]], x[2], "normal", x[3], x[4])
		await w(1.5)
		s._signature(s._foe_at(0), true)
		await strip("sig_" + x[0], 16, 0.034)

## Elites striking, one strip each.
func s_moves4() -> void:
	for x in [["breakwater", "postmistress", "stage_marsh_3", ["salt", "marsh", "noon"], 1], ["puller", "ninefold_lion", "stage_noon_3", ["salt", "orchard", "noon"], 2], ["astronomer", "sleepless", "stage_under_2", ["salt", "orchard", "under"], 2]]:
		var s := fight(x[0], [x[1]], x[2], "elite", x[3], x[4])
		await w(1.5)
		s.submit({"t": "end"})
		await strip("foe_" + x[1], 20, 0.05)
		await w(1.0)

## Every boss leaving its first form, one strip each.
func _changes(list: Array) -> void:
	for x in list:
		var s := fight(x[0], [x[1]], x[2], "final" if x[1] == "the_first_hunger" else "boss", x[3], x[4])
		await w(2.6)
		s.c.s.foes[0].hp = int(s.c.s.foes[0].max / 2)
		s.submit({"t": "end"})
		for i in 200:
			if s.c.s.foes[0].phase == 1 and s.stage.rage > 0.5: break
			await w(0.02)
		await strip("change_" + x[1], 20, 0.07)
		await w(0.6)
		shot("changed_" + x[1])
		await w(0.2)
func s_changes1() -> void: await _changes([["breakwater", "the_city_that_swims", "stage_salt_4", ["salt", "orchard", "noon"], 0], ["breakwater", "the_dry_fleet", "stage_salt_5", ["salt", "orchard", "noon"], 0], ["mirror", "debt_collector", "stage_market_4", ["market", "orchard", "noon"], 0], ["mirror", "weather_seller", "stage_market_5", ["market", "orchard", "noon"], 0]])
func s_changes2() -> void: await _changes([["gardener", "the_bride_of_thorns", "stage_orchard_4", ["salt", "orchard", "noon"], 1], ["gardener", "the_glasshouse_wolf", "stage_orchard_5", ["salt", "orchard", "noon"], 1], ["puller", "unsent_letter", "stage_marsh_4", ["salt", "marsh", "noon"], 1]])
func s_changes3() -> void: await _changes([["puller", "ink_tide", "stage_marsh_5", ["salt", "marsh", "noon"], 1], ["astronomer", "the_noon_regent", "stage_noon_4", ["salt", "orchard", "noon"], 2], ["astronomer", "the_last_shadow", "stage_noon_5", ["salt", "orchard", "noon"], 2]])
func s_changes4() -> void: await _changes([["breakwater", "upside_down_king", "stage_under_4", ["salt", "orchard", "under"], 2], ["breakwater", "mother_of_tides", "stage_under_5", ["salt", "orchard", "under"], 2], ["mirror", "the_first_hunger", "stage_sun", ["salt", "orchard", "noon"], 2]])

## The deck list in its three orders, and the loud moments with motion turned down.
func s_calm() -> void:
	fight("puller", ["net_widow"], "stage_salt_2", "normal", ["salt", "orchard", "noon"], 0, ["patient_star", "long_slack", "fallow"])
	await w(1.2)
	for i in 3:
		Piles.deck_order = i
		Piles.deck(App.run)
		await w(0.5)
		await shot("deck_order%d" % i)
		App.main.close_modal()
		await w(0.3)
	Piles.deck_order = 0
	App.settings.reduced_motion = true
	App.settings.reduced_flash = true
	App.settings.shake = false
	pre = "calm_"
	await _changes([["gardener", "the_glasshouse_wolf", "stage_orchard_5", ["salt", "orchard", "noon"], 1]])
	pre = ""
	var s := fight("breakwater", ["tithe_crab"], "stage_salt_2")
	await w(1.0)
	s.submit({"t": "end"})
	await strip("calm_melee", 20, 0.08)
	await w(1.4)
	s = fight("breakwater", ["postmistress"], "stage_marsh_3", "elite", ["salt", "marsh", "noon"], 1)
	await w(1.0)
	s.submit({"t": "end"})
	await strip("calm_thrown", 20, 0.08)
	await w(1.4)
	s = fight("breakwater", ["tithe_crab"], "stage_salt_2")
	await w(1.0)
	s.select(hand(s, "F"))
	s.propose_first()
	await w(0.3)
	s.commit_feed()
	await strip("calm_feed", 24, 0.08)
	s.submit({"t": "end"})
	await strip("calm_foe", 28, 0.1)
	s.memory_pressed()
	await strip("calm_memory", 28, 0.1)

## Enemies closing up behind their Guard, and a blow landing on it.
func s_guards() -> void:
	for x in [["breakwater", "tithe_crab", "stage_salt_2", ["salt", "orchard", "noon"], 0], ["mirror", "ink_bailiff", "stage_salt_3", ["salt", "orchard", "noon"], 0]]:
		var s := fight(x[0], [x[1]], x[2], "normal", x[3], x[4])
		await w(1.5)
		s.submit({"t": "end"})
		for i in 300:  # from the moment the Shell is raised until it has settled
			if s.tiles[0].any(func(t): return t.k == "S" and t.state == "done"): break
			await get_tree().process_frame
		await strip("guard_" + x[1], 16, 0.06)
		await w(1.2)
		s.submit({"t": "play", "iid": hand(s, "F"), "target": 0})
		await strip("guarded_" + x[1], 16, 0.04)
		await w(0.8)
