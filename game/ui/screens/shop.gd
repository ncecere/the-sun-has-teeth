extends Screen
## Every region has its own shopkeeper, counter and opinion of you.
const KEEPER := {
	"salt": ["merchant", "The hermit's counter", ["\"It fell off a boat. The boat fell off a cliff. I'm only the last step.\"", "\"Touch what you like. The crab does the accounts.\"", "\"I had a house once. This is better. It locks from the inside.\""]],
	"market": ["merchant_market", "The hammock stall", ["\"Don't look down. I mean that as a sales technique.\"", "\"Everything here has been dropped at least once. So have I!\"", "\"Mind the rope, darling. It's the only one I'm not selling.\""]],
	"orchard": ["merchant_orchard", "The jar shop", ["\"The red ones are regrets. They keep best in syrup.\"", "\"I don't label them. You'd only choose the one you know.\"", "\"Hold it up to the light. No, the other light.\""]],
	"marsh": ["merchant_marsh", "The heron's post", ["He stamps your hand and appears to consider the matter closed.", "\"Postage due,\" says the heron. It is not clear from whom.", "He has read all of it. He would like you to know he was moved."]],
	"noon": ["merchant_noon", "The golden counter", ["\"One does not haggle. One sighs, and then one pays.\"", "\"We take gold, shadows and long silences.\"", "\"The mask is not for sale. Neither is what's under it.\""]],
	"under": ["merchant_under", "The mole's shelf", ["\"I go by the smell. You smell like somebody who's nearly there.\"", "\"Careful, that's the good candle.\"", "\"Found it, dug it, dusted it. Didn't ask it anything.\""]],
}
func keeper() -> Array: return KEEPER.get(run().region(), KEEPER.salt)
var body: VBoxContainer
func _ready() -> void:
	backdrop(keeper()[0])
	Sound.music(run().region(), "calm")
	vitals()
	body = UI.vbox(14)
	add_child(body)
	back_cb = func(): Pause.open()
	build(true)
func layout() -> void:
	body.reset_size()
	body.position = Vector2(46, 116)
func build(first: bool = false) -> void:
	UI.clear(body)
	var s: Dictionary = run().s.shop
	var lines: Array = keeper()[2]
	var said: String = lines[(run().s.path.size() + run().s.region_i) % lines.size()]
	body.add_child(UI.hbox(26, [UI.title(UI.T(keeper()[1]), 50, UI.SUN), UI.label(UI.T(said), 25, UI.BONE, UI.ital, {"wrap": 560})]))
	var cards := UI.hbox(14)
	for i in s.cards.size():
		var c: Dictionary = s.cards[i]
		var v := UI.vbox(6)
		if c.sold:
			var e := UI.label(UI.T("Sold"), 30, UI.DIM, UI.ital, {"center": true})
			e.custom_minimum_size = CardView.BASE * 0.96
			e.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			v.add_child(e)
		else:
			var cv := CardView.make(c.id, c.up, 0.96)
			cv.picked.connect(func(_x): _buy({"t": "buy", "what": "card", "i": i}, DB.cards[c.id].name))
			cv.inspected.connect(func(_x): Piles.inspect(c.id, c.up))
			v.add_child(cv)
			v.add_child(_price("card", i, func(): _buy({"t": "buy", "what": "card", "i": i}, DB.cards[c.id].name)))
		cards.add_child(v)
	body.add_child(cards)
	var low := UI.hbox(18)
	for i in s.relics.size():
		var r: Dictionary = s.relics[i]
		var p := UI.panel({"pad": [18, 12]})
		var h := UI.hbox(14)
		if r.sold: h.add_child(UI.label(UI.T("Sold"), 28, UI.DIM, UI.ital))
		else:
			h.add_child(UI.img(Art.relic(r.id), 104, 104))
			h.add_child(UI.vbox(4, [UI.label(UI.T(DB.relics[r.id].name), 26, UI.SUN, UI.heavy), UI.rich(UI.mark(UI.T(DB.relics[r.id].text)), 25, 300), _price("relic", i, func(): _buy({"t": "buy", "what": "relic", "i": i}, DB.relics[r.id].name))]))
		p.add_child(h)
		low.add_child(p)
	var sv := UI.vbox(10)
	sv.add_child(_price("upgrade", 0, func(): _service("upgrade"), UI.T("Upgrade a card")))
	sv.add_child(_price("remove", 0, func(): _service("remove"), UI.T("Remove a card")))
	sv.add_child(UI.button(UI.T("Your deck"), func(): Piles.deck(run())))
	sv.add_child(UI.button(UI.T("Leave the shop"), _leave, {"hot": true}))
	low.add_child(sv)
	body.add_child(low)
	layout()
	if first: deal(cards.get_children(), Vector2(0, 70), 0.05)
	App.main.focus_first.call_deferred()
func first_focus() -> Control:
	for c in body.find_children("*", "", true, false): if c is CardView: return c
	return null
func _price(w: String, i: int, cb: Callable, name: String = "") -> Button:
	var p := run().price(w, i)
	var e := run().buy_error({"what": w, "i": i})
	var b := UI.button((name + "  " if name != "" else "") + UI.T("%d gold") % p, cb, {"size": 25})
	b.add_theme_color_override("font_color", UI.SUN)
	if e != "":
		b.disabled = true
		App.tip(b, UI.T(e))
	return b
func _buy(cmd: Dictionary, name: String) -> void:
	var e := run().buy_error(cmd)
	if e != "":
		Sound.sfx("error")
		App.main.say(e)
		return
	var p := run().price(cmd.what, int(cmd.get("i", 0)))
	App.main.ask(UI.T("Buy %s?") % name, UI.T("It costs %d gold. You will have %d left.") % [p, run().s.gold - p], UI.T("Buy"), func():
		var x := App.act(cmd)
		if x != "": App.main.say(x)
		else: Sound.sfx("gold")
		build())
func _service(w: String) -> void:
	var list := []
	for c in run().s.deck: if w == "remove" or Run.mendable(c): list.append({"key": c.iid, "id": c.id, "up": c.up})
	var p := run().price(w)
	Piles.choose((UI.T("Upgrade for %d gold") if w == "upgrade" else UI.T("Remove for %d gold")) % p + UI.T(", leaving %d") % (run().s.gold - p), list, 1, func(ids):
		var x := App.act({"t": "buy", "what": w, "iid": ids[0]})
		if x != "": App.main.say(x)
		else: Sound.sfx("burn" if w == "remove" else "unlock")
		build(), true, w == "upgrade")
func _leave() -> void:
	App.act({"t": "leave"})
	App.main.resume()
