extends Node
## Development only. Checks that need the real screens and the real save files.
##   godot --headless --path . -- --check --save-root=user://check_x <flow|pad|saves|meta|turns|moves> [hero] [seed]
var fails := 0
var checks := 0
func ok(c: bool, m: String) -> void:
	checks += 1
	if not c:
		fails += 1
		print("  FAIL ", m)
func _ready() -> void:
	await get_tree().process_frame
	App.settings.intro_seen = true
	App.settings.speed = 2
	var a := []
	for x in OS.get_cmdline_user_args(): if not x.begins_with("--"): a.append(x)
	for i in 3: App.erase_slot(i + 1)
	App.load_slot(1)
	await call("c_" + a[0], a.slice(1))
	print("%s %s: %s of %d" % [a[0], " ".join(a.slice(1)), "PASS" if fails == 0 and checks > 0 else "FAILED %d" % fails, checks])
	get_tree().quit(0 if fails == 0 and checks > 0 else 1)
func frames(n: int) -> void: for i in n: await get_tree().process_frame

## A bot voyage where every phase opens its real screen, and combat commands go through the real battle screen.
func c_flow(a: Array) -> void:
	App.profile.wins = {"breakwater": 1, "mirror": 1, "gardener": 1}
	App.new_run({"hero": a[0], "seed": a[1], "assist": {"hp": true}})
	var last := ""
	var used := {}
	var over := false
	for i in 4000:
		var r := App.run
		var ph: String = r.s.phase
		used[ph] = 1
		# keep the voyage alive so the whole route gets exercised
		if ph != "over" and r.s.hp < 40: r.s.hp = 40
		if r.fight != null and r.fight.s.hp < 30: r.fight.s.hp = 30
		if ph != last:
			App.main.show_screen({"map": "chart", "over": "end"}.get(ph, ph), {"fresh": true})
			await frames(3)
			ok(App.main.screen != null and App.main.screen.get_child_count() > 1, "%s screen builds" % ph)
			last = ph
		if ph == "over":
			over = true
			while App.main.screen.page < App.main.screen.pages.size():
				if App.main.screen.res == "secret" and App.main.screen.chosen == "": App.main.screen._choose("names")
				else: App.main.screen._next()
				await frames(2)
			break
		var c: Dictionary = Bot.choose(r, "greedy", i)
		if ph == "combat" and r.fight.s.over == "":
			var sc = App.main.screen
			sc.submit(c.cmd)
			var n := 0
			while (sc.playing or not sc.queue.is_empty()) and n < 400:
				await get_tree().process_frame
				n += 1
			ok(n < 400, "battle playback finishes: %s" % c.cmd)
			App.main.close_all()
			if App.run.s.phase != "combat": continue
			var s: Dictionary = r.fight.s
			ok(sc.cards.size() == s.hand.size(), "hand on screen %d matches rules %d" % [sc.cards.size(), s.hand.size()])
			ok(sc.disp.hp == s.hp and sc.disp.guard == s.guard, "numbers on screen match")
		else:
			var e := App.act(c)
			ok(e == "", "bot command accepted: %s %s" % [c, e])
			if e != "": break
			if App.run.s.phase == ph and ph in ["shop", "refuge", "story", "reward"] and App.run.s.pick == null:
				App.main.show_screen(ph)
				await frames(1)
	ok(over, "voyage reached an ending")
	print("  phases ", used.keys(), " result ", App.run.s.result, " region ", App.run.s.region_i, " credits ", App.profile.heroes[a[0]].credits, " wins ", App.run.s.stats.wins)
	ok(App.profile.heroes[a[0]].credits == App.run.s.stats.wins, "one mastery credit per fight won")
	var before := JSON.stringify(App.profile)
	Meta.finish(App.profile, App.run)
	Meta.credit_win(App.profile, App.run)
	ok(JSON.stringify(App.profile) == before, "finishing twice grants nothing twice")

## Controller only: boot to a fight and beyond with synthetic pad events. Focus must never be lost.
func c_pad(a: Array) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(a[0])
	App.pad = true
	App.nav = true
	App.main.show_screen("title")
	await frames(4)
	var seen := {}
	var lost := 0
	var btn := [JOY_BUTTON_A, JOY_BUTTON_A, JOY_BUTTON_A, JOY_BUTTON_A, JOY_BUTTON_DPAD_DOWN, JOY_BUTTON_DPAD_RIGHT, JOY_BUTTON_DPAD_LEFT, JOY_BUTTON_DPAD_UP, JOY_BUTTON_X, JOY_BUTTON_Y, JOY_BUTTON_RIGHT_SHOULDER, JOY_BUTTON_B]
	for i in 3000:
		seen[App.main.current] = 1
		if App.main.current == "combat" and App.main.screen.c != null and i % 9 == 0 and not App.main.modal_open() and not App.main.screen._busy(): App.main.screen.end_turn()
		var f := get_viewport().gui_get_focus_owner()
		if f == null and not App.main.going and not (App.main.current == "combat"):
			lost += 1
			if lost < 5: print("  focus lost on ", App.main.current, " modal ", App.main.modal_open())
		if f is Button and f.text in [UI.T("Quit"), UI.T("Quit to desktop"), UI.T("Erase")]:
			f = null
			for b in [JOY_BUTTON_DPAD_UP]: _press(b)
			await frames(1)
			continue
		_press(btn[rng.randi() % btn.size()])
		await frames(1)
	print("  screens reached ", seen.keys(), " fights ", App.profile.fights)
	ok(lost < 30, "focus kept (%d frames without)" % lost)
	ok(seen.has("combat"), "controller alone reaches a fight")
func _press(b: int) -> void:
	for on in [true, false]:
		var e := InputEventJoypadButton.new()
		e.button_index = b as JoyButton
		e.pressed = on
		e.pressure = 1.0 if on else 0.0
		get_viewport().push_input(e)  # the headless display server drops Input.parse_input_event

## End turn is pressed on every single frame, at the speed people play. No turn may end before its hand and moves were on the table.
func c_turns(a: Array) -> void:
	App.settings.speed = 0
	App.settings.end_warn = false
	App.settings.text_scale = 1.0
	App.new_run({"hero": "breakwater", "seed": "turns", "regions": ["salt", "orchard", "noon"]})
	App.run.s.region_i = 2 if a[0] == "the_last_shadow" else 0
	App.run._begin_fight({"foes": [a[0]], "kind": "boss" if a[0] == "the_last_shadow" else "normal", "stage": "stage_salt_1"})
	App.main.show_screen("combat", {"fresh": true})
	var sc = App.main.screen
	var c: Combat = App.run.fight
	var shown := -1
	var shown_at := 0
	var changed := false
	var ended := 0
	c.s.max_hp = 5000
	c.s.hp = 5000
	if a[0] == "the_last_shadow": c.s.foes[0].hp = int(c.s.foes[0].max * 0.5) + 1  # the first scratch makes it change
	var t0 := Time.get_ticks_msec()
	while ended < 6 and Time.get_ticks_msec() - t0 < 45000 and c.s.over == "":
		await get_tree().process_frame
		var full: bool = sc.tiles[0].size() == c.s.foes[0].tiles.size() and sc.cards.size() >= c.s.hand.size() and sc.disp.get("turn", 0) == c.s.turn
		if full and shown != c.s.turn:
			shown = c.s.turn
			shown_at = Time.get_ticks_msec()
		var was: int = c.s.turn
		ok(not sc.end_b.disabled or not full or Time.get_ticks_msec() - shown_at < 1500 or sc.playing, "End turn lights up by itself (turn %d)" % was)
		ok(sc.end_b.disabled or full, "End turn is only lit on a turn that is laid out (turn %d)" % was)
		if ended == 1 and not changed and not sc.playing and a[0] == "the_last_shadow":
			for i in c.s.hand: if c.def(i).suit == "F" and not changed:
				sc.submit({"t": "play", "iid": i, "target": 0})
				changed = c.s.foes[0].phase == 1
				break
		sc.end_turn()
		if sc.playing: ok(sc.loss == 0 and not sc.dies, "nothing is forecast while the turn is being shown (turn %d: %d)" % [was, sc.loss])
		if c.s.turn != was:
			ended += 1
			ok(shown == was and Time.get_ticks_msec() - shown_at >= 250, "turn %d was on the table before it ended (%d ms)" % [was, Time.get_ticks_msec() - shown_at])
	ok(ended >= 4, "several turns were played (%d)" % ended)
	if a[0] == "the_last_shadow": ok(c.s.foes[0].phase == 1, "the boss changed on the way")
	else: await _lesson()

## The first lesson may not ask for what the player has already spent, in whatever order the cards were played.
func _lesson() -> void:
	App.settings.hints = true
	for line in [["brace", "riptide", "milk_tooth"], ["riptide", "brace"], ["riptide"], []]:
		App.clear_run()
		App.new_run({"hero": "breakwater", "seed": "t", "tutorial": true, "classic": true})
		App.act({"t": "travel", "node": 0})
		App.main.show_screen("combat", {"fresh": true})
		var sc = App.main.screen
		var c: Combat = App.run.fight
		var by := func(id: String) -> String: return c.s.hand.filter(func(i): return c.s.cards[i].id == id).front()
		for k in 300:
			if not sc.end_b.disabled: break
			await get_tree().process_frame
		for id in line: sc.submit({"t": "play", "iid": by.call(id), "target": 0 if c.def(by.call(id)).target == "enemy" else -1})
		sc.submit({"t": "feed", "iid": by.call("sounding"), "eid": 0, "ord": 0})
		for k in 900:
			if not sc.playing and sc.queue.is_empty(): break
			await get_tree().process_frame
		ok(c.s.fed_turn and c.s.plays.size() == line.size(), "lesson after %s: every card was played" % str(line))
		var can: bool = c.s.hand.any(func(i): return c.play_error(i, 0) == "")
		var says: String = sc.hint_text.text if sc.hint_box.visible else ""
		ok(says != "" and (c.s.spark > 0 or not says.contains("spend your Spark")), "lesson after %s, Spark %d, can play %s: %s" % [str(line), c.s.spark, can, says.replace("\n", " ")])
		print("  lesson after ", line, ": ", says.replace("\n", " "))

## Every authored group, every lurker with company and everybody alone, on every row of moves: no move, name of a rule, tooth or button may cover another.
func c_moves(a: Array) -> void:
	App.settings.text_scale = float(a[0])
	UI.rebuild()
	var wh: String = a[1] if a.size() > 1 else "1600x900"  # without a real shape nothing is ever crowded
	get_window().size = Vector2i(int(wh.get_slice("x", 0)), int(wh.get_slice("x", 1)))
	await frames(2)
	ok(is_equal_approx(App.main.size.x / App.main.size.y, float(wh.get_slice("x", 0)) / float(wh.get_slice("x", 1))), "the page has the shape asked for")
	App.new_run({"hero": "breakwater", "seed": "moves", "regions": ["salt", "orchard", "noon"]})
	var all := []
	for reg in DB.groups: for g in DB.groups[reg]: all.append(g.foes)
	for e in DB.enemy_list: all.append([e.id])
	for l in DB.LURK:
		for e in DB.enemy_list: if e.region == DB.enemies[l].region and e.kind == "normal": all.append([l, e.id])
	for foes in all:
		App.run._begin_fight({"foes": foes, "kind": "normal" if foes.size() > 1 else DB.enemies[foes[0]].kind, "stage": "stage_salt_1"})
		App.main.show_screen("combat", {})
		await frames(3)
		var sc = App.main.screen
		for row in 3:
			for f in App.run.fight.s.foes:
				var pat: Array = DB.enemies[f.id].patterns[-1]
				f.tiles = pat[row % pat.size()].duplicate(true)
			sc._sync(sc._snap(App.run.fight), true)
			sc.layout()
			await frames(1)
			var boxes := []
			for eid in sc.tiles:
				for t in sc.tiles[eid]: boxes.append(["%s move %d" % [foes[eid], t.ord + 1], Rect2(t.position + IntentTile.SIZE * (Vector2.ONE - t.scale) / 2 if t.pivot_offset != Vector2.ZERO else t.position, IntentTile.SIZE * t.scale).grow(-3)])
				var hb: Rect2 = sc.plates[eid].habit_box()
				if hb.size.x > 0: boxes.append(["%s rule name" % foes[eid], hb])
			boxes.append(["teeth", Rect2(sc.sockets.position, sc.sockets.size)])
			if sc.rule_box.visible: boxes.append(["rule", Rect2(sc.rule_box.position, sc.rule_box.size)])
			var tr: Control = sc.hud.get_meta("tr")
			boxes.append(["buttons", Rect2(tr.position, tr.size)])
			for i in boxes.size():
				ok(boxes[i][1].position.x >= 0 and boxes[i][1].end.x <= sc.size.x + 1, "%s row %d: %s is on the screen" % ["+".join(foes), row, boxes[i][0]])
				for j in i:
					var cut: Rect2 = boxes[i][1].intersection(boxes[j][1])
					ok(cut.size.x < 2 or cut.size.y < 2, "%s row %d: %s over %s by %dx%d" % ["+".join(foes), row, boxes[i][0], boxes[j][0], cut.size.x, cut.size.y])
			if row == 0:
				_looks(sc, "+".join(foes))
				await _asks(sc, "+".join(foes), boxes)
			await _asks(sc, "%s row %d, long names" % ["+".join(foes), row], boxes, "long")

## Looking at a card, or picking one up, never hides whose health it would take.
func _looks(sc, who: String) -> void:
	for iid in sc.order.duplicate():
		for how in ["hover", "select"]:
			var v: CardView = sc.cards[iid]
			if how == "hover":
				v.hot = true
				sc._fan()
			else: sc.select(iid)
			var d: Dictionary = v.dest
			var card := Rect2(d.p - CardView.BASE * d.s * Vector2(0.5, 1), CardView.BASE * d.s)
			for p in sc.plates:
				var r := Rect2(p.position, p.size * p.scale)
				if r.intersects(card): ok(p.z_index > v.z_index and p.mouse_filter == Control.MOUSE_FILTER_IGNORE, "%s: %s over the plate of %s" % [who, how, p.eid])
				var text_from: float = card.position.y + card.size.y * 0.54
				ok(not r.intersects(card) or r.position.y >= card.position.y + 50 * d.s, "%s: and off its name and cost (%d)" % [who, r.position.y - card.position.y - 50 * d.s])
				ok(not r.intersects(card) or r.end.y <= text_from, "%s: the plate stays off the words of the card (%d)" % [who, r.end.y - text_from])
			v.hot = false
			sc.cancel(false)
	for p in sc.plates: ok(p.z_index == 1 and p.mouse_filter == Control.MOUSE_FILTER_STOP, who + ": and the plates go back")

## The Feed question, and the card held up beside it, leave every enemy's moves, name and health in sight.
const LONG := {"F": "undertakers_discount", "S": "both_sides_of_the_pier", "T": "what_the_rope_remembers"}
func _asks(sc, who: String, boxes: Array, long: String = "") -> void:
	var cc: Combat = App.run.fight
	for t in sc.tiles.values().reduce(func(a, b): return a + b, []):
		if cc.s.foes[t.eid].tiles[t.ord].get("lock", false): continue
		var hand: Array = sc.order.duplicate()
		hand.reverse()  # the card nearest the enemies is the one that could cover them
		for iid in hand:
			if long != "" and not cc.def(iid).get("junk", false): cc.s.cards[iid].id = LONG[cc.def(iid).suit]  # the longest names in the game
			if cc.feed_error(iid, t.eid, t.ord) != "": continue
			sc.select(iid)
			sc.propose(t.eid, t.ord, false)
			await frames(1)
			if sc.prop.is_empty(): break
			var v: CardView = sc.cards[iid]
			var card := Rect2(v.dest.p - Vector2(CardView.BASE.x * v.dest.s / 2, CardView.BASE.y * v.dest.s), CardView.BASE * v.dest.s)
			for o in sc.order: ok(sc.cards[o].dest.s <= v.dest.s + 0.001, "%s: the offered card is no smaller than its neighbours (%.2f, %.2f)" % [who, v.dest.s, sc.cards[o].dest.s])
			var ask := Rect2(sc.confirm_box.position, sc.confirm_box.size * sc.confirm_box.scale)
			ok(ask.position.y >= 0 and ask.end.y <= sc.mem_slot.position.y + 1, "%s: the question stays between the top and the Memory (%s)" % [who, ask])
			for b in boxes: if b[0].contains(" move ") or b[0].contains("rule name") or b[0] == "teeth":
				var cut: Rect2 = b[1].intersection(ask)
				ok(cut.size.x < 2 or cut.size.y < 2, "%s: the question over %s by %dx%d" % [who, b[0], cut.size.x, cut.size.y])
			for p in sc.plates:
				var r := Rect2(p.position, p.size * p.scale)
				for q in [["question", ask], ["card", card]]:
					var cut: Rect2 = r.intersection(q[1])
					ok(cut.size.x < 2 or cut.size.y < 2, "%s: the %s over the plate of %s by %dx%d" % [who, q[0], cc.s.foes[p.eid].id, cut.size.x, cut.size.y])
			sc.cancel(false)
			break

## Quit and reopen after every accepted step, then damage files on purpose.
func c_saves(a: Array) -> void:
	App.new_run({"hero": a[0], "seed": "saves" + a[0]})
	for i in 260:
		if App.run.s.phase == "over": break
		if App.run.s.hp < 40: App.run.s.hp = 40
		if App.run.fight != null and App.run.fight.s.hp < 30: App.run.fight.s.hp = 30
		var c := Bot.choose(App.run, "greedy", i)
		var e := App.act(c)
		if e != "":
			ok(false, "refused " + e)
			break
		if App.run.s.phase == "over": break
		var want := JSON.stringify(App.run.s)
		var cr: int = Meta.hero(App.profile, a[0]).credits
		App.load_slot(1)
		ok(App.run != null and JSON.stringify(App.run.s) == want, "step %d reopens exactly (%s)" % [i, c.t])
		ok(Meta.hero(App.profile, a[0]).credits == cr, "credit survives reopening at step %d" % i)
		if App.run == null: break
	var p := App.slot_dir(1) + "/profile.json"
	App.profile["marker"] = 1
	App.save_profile()
	App.profile["marker"] = 2
	App.save_profile()
	var f := FileAccess.open(p, FileAccess.WRITE)
	f.store_string("{\"version\":1,\"sum\":\"nope\"}\n{\"mark")
	f.close()
	App.load_slot(1)
	ok(App.profile.get("marker", 0) == 1, "damaged profile falls back to the last good copy, got %s" % App.profile.get("marker", 0))
	ok(App.save_note != "", "the player is told")
	ok(FileAccess.file_exists(p + ".broken") or DirAccess.get_files_at(App.slot_dir(1)).has("profile.json.broken"), "the damaged file is kept: %s" % DirAccess.get_files_at(App.slot_dir(1)))
	for stage in ["write", "validate", "swap", "swap damaged"]:
		if stage == "swap damaged":  # the main copy is broken and the swap is cut short
			App.save_profile()
			App.save_profile()
			var g := FileAccess.open(p, FileAccess.WRITE)
			g.store_string("junk")
			g.close()
		Store.fail_at = stage.get_slice(" ", 0)
		App.profile["marker"] = 77
		App.save_profile()
		Store.fail_at = ""
		var back := Store.read(p)
		ok(back.data.get("marker", 0) in [1, 77], "a failure at %s leaves a readable save (%s, %s)" % [stage, back.state, back.data.get("marker", 0)])

	_endings(a[0])

## A disk that refuses at the very end must not cost the voyage, and neither must an update to the rules.
func _endings(hero: String) -> void:
	var file := App.slot_dir(1) + "/run.json"
	var over := func() -> int:
		App.new_run({"hero": hero, "seed": "ending"})
		App.act({"t": "travel", "node": 0})
		App.save_profile()
		var deaths: int = Meta.hero(App.profile, hero).deaths
		App.run.fight.s.hp = 1
		App.run.s.assist = {}
		App.save_run()
		for k in 40:
			if App.run.s.phase == "over": break
			if App.run.fight.forecast().left <= 0: Store.fail_at = stage_now
			App.act({"t": "combat", "cmd": {"t": "end"}})
		Store.fail_at = ""
		return deaths
	for stage in ["write", "validate", "swap"]:
		# closed at once: the last step is still there, or the ending is
		stage_now = stage
		var d: int = over.call()
		ok(App.run.s.phase == "over" and App.unsaved_end, "%s: the game knows the ending is not on disk" % stage)
		App.load_slot(1)
		ok(App.run != null or Meta.hero(App.profile, hero).deaths == d + 1, "%s: closing the game loses neither the voyage nor its ending" % stage)
		ok(App.run == null or Meta.hero(App.profile, hero).deaths == d, "%s: and never keeps both" % stage)
		# the button on the last page
		d = over.call()
		ok(App.save_profile() and not App.unsaved_end, "%s: saving again works" % stage)
		App.load_slot(1)
		ok(App.run == null and Meta.hero(App.profile, hero).deaths == d + 1 and not FileAccess.file_exists(file), "%s: the ending is in the logbook once, and the voyage is closed" % stage)
		# straight into another voyage
		d = over.call()
		App.clear_run()
		App.new_run({"hero": hero, "seed": "next"})
		App.save_profile()
		App.load_slot(1)
		ok(App.run != null and App.run.s.seed == "next" and Meta.hero(App.profile, hero).deaths == d + 1, "%s: the next voyage is not mistaken for the last" % stage)
		# the disk goes on refusing, and the player goes on asking for another voyage
		d = over.call()
		Store.fail_at = stage
		App.clear_run()
		for k in 3: ok(not App.new_run({"hero": hero, "seed": "greedy"}), "%s: no new voyage while the last ending is only in memory" % stage)
		Store.fail_at = ""
		App.load_slot(1)
		ok(App.run != null and App.run.s.seed == "ending" or Meta.hero(App.profile, hero).deaths == d + 1, "%s: and nothing was lost by asking" % stage)
		App.new_run({"hero": hero, "seed": "next"})
		# an older voyage that cannot be set aside stays where it was
		App.run.s.content = 1
		App.save_run()
		Store.fail_at = "move"
		App.load_slot(1)
		ok(not App.new_run({"hero": hero, "seed": "after"}), "%s: and no new voyage takes its place" % stage)
		Store.fail_at = ""
		ok(App.run == null and Store.read(file).data.get("content", 0) == 1, "%s: a voyage that could not be set aside is still there" % stage)
		ok(App.save_note.contains("could not be moved"), "and the player is told so")
		Store.fail_at = "move_late"  # the copy moved, the voyage did not
		App.load_slot(1)
		ok(Store.parse(file).data.get("content", 0) == 1, "%s: the voyage itself is the last thing to move" % stage)
		Store.fail_at = ""
		App.new_run({"hero": hero, "seed": "after"})
		ok(Store.read(App.slot_dir(1) + "/run.v1.json").data.get("seed", "") == "next", "%s: it is set aside before anything takes its place" % stage)
		Store.erase(App.slot_dir(1) + "/run.v1.json")
		# a real voyage from the build before these rules, not one made up here
		App.clear_run()
		DirAccess.copy_absolute(ProjectSettings.globalize_path("res://tests/fixtures/run_v5.save"), ProjectSettings.globalize_path(file))
		App.load_slot(1)
		ok(App.run == null and App.save_note.contains("earlier version"), "a voyage from version 5 is not continued under other rules, and the player is told")
		ok(Store.read(App.slot_dir(1) + "/run.v5.json").data.get("id", "") == "genuine-five", "and it is kept")
		Store.erase(App.slot_dir(1) + "/run.v5.json")
var stage_now := ""

## Demo milestones come across once, only add, and never touch the demo's own file.
func _demo_import() -> void:
	var keep: Dictionary = App.profile.duplicate(true)
	var d: Dictionary = App.fresh_profile()
	d.fights = 9
	d.attempts = 3
	d.unlocked = ["breakwater", "mirror", "puller"]
	d.heroes = {"breakwater": {"credits": 9, "wins": 0, "rank": 0, "best_turns": 0, "deaths": 1, "assisted": 0}, "puller": {"credits": 30, "wins": 9, "rank": 9, "best_turns": 0, "deaths": 0, "assisted": 0}}
	d.ach = {"first_feed": 5, "not_real": 5}
	d.seen.cards = {"sounding": 1}
	App.demo_root = App.root + "/other_demo"
	var f: String = App.demo_root + "/slot%d/profile.json" % int(App.settings.slot)
	Store.save(f, d)
	var before := FileAccess.get_file_as_string(f)
	ok(not App.demo_logbook().is_empty(), "the demo logbook is found")
	Meta.hero(App.profile, "breakwater").credits = 4
	App.bring_demo()
	var p: Dictionary = App.profile
	ok(p.heroes.breakwater.credits == 9 and p.unlocked.has("mirror") and p.unlocked.has("gardener"), "milestones arrive")
	ok(not p.unlocked.has("puller") and not p.heroes.has("puller") and p.wins.is_empty(), "nothing the demo cannot earn")
	ok(p.ach.has("first_feed") and not p.ach.has("not_real"), "only real achievements")
	ok(App.demo_logbook().is_empty(), "offered once")
	p.heroes.breakwater.credits = 20
	App.bring_demo()
	ok(p.heroes.breakwater.credits == 20, "a second import changes nothing")
	ok(FileAccess.get_file_as_string(f) == before, "the demo file is untouched")
	App.profile = keep
	App.save_profile()

## The top of the chart: teeth, cloth, relics and buttons side by side, however large the print and however many relics.
func _chart_top() -> void:
	for scale in [1.0, 1.5]: for wh in [Vector2i(1280, 720), Vector2i(1280, 800), Vector2i(1600, 900), Vector2i(2560, 1080)]:
		App.settings.text_scale = scale
		UI.rebuild()
		get_window().size = wh
		await frames(2)
		for reg in ["salt", "market", "marsh"]:
			for many in [0, 5, 14]:
				App.new_run({"hero": "breakwater", "seed": "top", "regions": [reg, "marsh", "noon"]})
				App.run.s.relics = DB.relic_list.slice(0, many).map(func(d): return {"id": d.id, "n": 0})
				App.main.show_screen("chart", {"fresh": false})
				await frames(3)
				var sc = App.main.screen
				var bar = sc.get_node("Vitals")
				var cloth: Control = sc.get_node("Cloth")
				var teeth: float = 452 + 80 + 18 + bar._more()
				var who := "%s at %s, print %s, %d relics" % [reg, wh, scale, many]
				ok(cloth.position.x >= teeth, "%s: the cloth hides the teeth by %d" % [who, teeth - cloth.position.x])
				ok(cloth.position.x + cloth.size.x <= bar.menu_b.get_parent().position.x, who + ": and stops short of the buttons")
				var shown := 0
				for r in bar.relics.get_children(): if r.visible:
					if r is RelicIcon: shown += 1
					ok(r.position.y < 20 and bar.relics.position.x + r.position.x + r.size.x <= bar.menu_b.get_parent().position.x, who + ": relics keep to one row")
				ok(shown == many or bar.more_b.visible and bar.more_b.text == "+%d" % (many - shown), who + ": and the rest are counted")
	App.settings.text_scale = 1.0
	UI.rebuild()

func c_meta(_a: Array) -> void:
	_demo_import()
	var p: Dictionary = App.profile
	ok(p.unlocked == ["breakwater"], "one pilgrim at first")
	for i in 3:
		App.new_run({"hero": "breakwater", "seed": "m%d" % i})
		App.act({"t": "travel", "node": 0})
		App.run.fight.s.hp = 1
		App.run.s.assist = {}
		for k in 40:
			if App.run.s.phase == "over": break
			App.act({"t": "combat", "cmd": {"t": "end"}})
		ok(App.run.s.result == "loss", "idle player loses")
	ok(p.unlocked.has("mirror"), "Sela after three fights")
	ok(p.attempts == 0, "one-fight voyages are not attempts")
	ok(not Meta.secret_open(p), "secret shut")
	p.wins = {"breakwater": 1, "mirror": 1, "puller": 1}
	ok(Meta.secret_open(p), "secret opens with three different people home")
	ok(Meta.locked(p).size() == 50, "ten held back per hero at the start, got %d" % Meta.locked(p).size())
	Meta.hero(p, "mirror").credits = 36
	ok(Meta.locked(p).size() == 40, "full mastery frees ten")
	ok(Meta.daily("2026-01-01") == Meta.daily("2026-01-01") and Meta.daily("2026-01-01") != Meta.daily("2026-01-02"), "daily is fixed per day")
	for i in Contracts.all().size():
		App.begin_trial(i)
		for m in Contracts.all()[i].solution: ok(App.act({"t": "combat", "cmd": m}) == "", "contract %d step" % i)
		ok(App.run.fight.s.over == "win", "contract %s solution wins" % Contracts.all()[i].id)
		App.solved(i)
		App.end_trial()
	ok(p.ach.has("contract12"), "all contracts pay out")
	ok(Meta.ACH.size() == 32, "32 achievements")
	App.demo = true
	App.new_run({"hero": "mirror", "seed": "demo", "classic": true})
	ok(App.run.s.demo and App.run.s.regions[0] == "salt", "demo starts on the Salt Roads")
	await _chart_top()
