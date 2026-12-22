extends Screen
var box: PanelContainer
func _ready() -> void:
	backdrop("stage_sun", 0.35)
	Sound.music("sun", "hush")
	box = UI.panel({"edge": UI.SUN})
	var v := UI.vbox(18, [UI.title(UI.T("The way in"), 64, UI.SUN, {"center": true})])
	v.add_child(UI.label(UI.T("You have taken a hit, a hiding place and a wish out of its mouth. It noticed. Between two teeth there is a gap about as wide as a person, and warm air coming out of it that smells of your own kitchen."), 30, UI.BONE, null, {"wrap": 820}))
	v.add_child(UI.rich(UI.mark(UI.T("Go in and you heal %d HP before The First Hunger. If you lose in there, this voyage still counts as won.") % ceili(run().s.max_hp * 0.3)), 27, 820, UI.TEAL))
	var teeth := UI.hbox(16)
	teeth.alignment = BoxContainer.ALIGNMENT_CENTER
	for id in run().teeth(): teeth.add_child(CardView.make(id, 0, 0.62, {"interactive": false}))
	v.add_child(UI.label(UI.T("Three of its teeth are carved with your choices:"), 26, UI.DIM, null, {"center": true}))
	v.add_child(teeth)
	var row := UI.hbox(16)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_child(UI.button(UI.T("Go home instead"), func(): _go(false)))
	var go := UI.button(UI.T("Climb in"), func(): _go(true), {"hot": true, "w": 260})
	go.name = "In"
	row.add_child(go)
	v.add_child(row)
	box.add_child(v)
	add_child(box)
	layout()
func layout() -> void:
	box.reset_size()
	box.position = (size - box.size) / 2
func first_focus() -> Control: return box.find_child("In", true, false)
func _go(on: bool) -> void:
	App.act({"t": "gate", "go": on})
	App.main.resume({"fresh": true})
