extends Screen
var row: HBoxContainer
var v: VBoxContainer
func _ready() -> void:
	backdrop("reward", 0.35)
	Sound.music(run().region(), "hush")
	vitals()
	v = UI.vbox(16)
	add_child(v)
	var t := UI.title(UI.T("What the boss was carrying"), 60, UI.BONE, {"center": true})
	UI.outline(t, 12)
	v.add_child(t)
	var s := UI.label(UI.T("Each bargain bends a rule and says what it costs. You may take one, or none."), 28, UI.BONE, UI.bold, {"center": true})
	UI.outline(s, 8)
	v.add_child(s)
	row = UI.hbox(24)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	for i in run().s.bargain.relics.size(): row.add_child(Picks.relic_card(run().s.bargain.relics[i], UI.T("Accept"), func(): _do(i)))
	v.add_child(row)
	var d := UI.button(UI.T("Decline them all"), func(): _do(-1), {"w": 340})
	d.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	v.add_child(d)
	var m := int(ceil((run().s.max_hp - run().s.hp) * 0.25))
	v.add_child(UI.outline(UI.label(UI.T("Either way you rest on the crossing and heal %d HP.") % m, 26, UI.TEAL, UI.bold, {"center": true}), 7))
	layout()
	deal(row.get_children(), Vector2(0, 130), 0.1)
	back_cb = func(): Pause.open()
func layout() -> void:
	v.reset_size()
	v.position = (size - v.size) / 2 + Vector2(0, 30)
func _do(i: int) -> void:
	var e := App.act({"t": "bargain", "i": i})
	if e != "":
		App.main.say(e)
		return
	Sound.sfx("relic" if i >= 0 else "page")
	App.main.go("chart", {"fresh": true})
