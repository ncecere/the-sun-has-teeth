extends Screen
var v: VBoxContainer
var y := 0.0
var held := false
const LINES := [["", "The Sun Has Teeth"], ["Design, code, writing, sound and direction", "Claude Opus 5.6, working from the owner's production brief"], ["Illustration", "Generated with OpenAI image tools directed by GPT-6.3 Astra, then cut, checked and composed for this game"],
	["Original concept, seven cards, seven bosses and the first paintings", "From the owner's agent kit"], ["Music and sound", "Synthesised for this game from scratch. Drums, wood, reeds, breath."], ["Reviews", "GPT-6.3 Astra, Gemini 4 Neon and Claude Opus 5.6"],
	["Type", "Grenze by Omnibus-Type\nAlegreya Sans by Juan Pablo del Peral, Huerta Tipografica\nBoth under the SIL Open Font License 1.1"], ["Engine", "Godot Engine, MIT License\nCopyright 2014 to present, Godot Engine contributors\nCopyright 2007 to 2014, Juan Linietsky and Ariel Manzur"],
	["With thanks to", "Everyone who ever kept a card because it was pretty"], ["", "Something remembers you."]]
func _ready() -> void:
	backdrop("ending_island", 0.55)
	Sound.music("title", "calm")
	v = UI.vbox(12)
	add_child(v)
	for l in LINES:
		if l[0] != "": v.add_child(UI.outline(UI.label(UI.T(l[0]), 27, UI.SUN, UI.bold, {"center": true}), 7))
		v.add_child(UI.outline(UI.title(l[1], 72 if l[0] == "" else 38, UI.BONE, {"center": true}), 10))
		v.add_child(UI.spacer(44, 1))
	back_button(func(): App.main.go(args.get("back", "hub")))
	y = size.y * 0.8
	layout()
func layout() -> void:
	v.size.x = size.x
	v.position.x = 0
func _process(dt: float) -> void:
	if App.still(): y = 60
	else: y -= dt * (52.0 if not Input.is_action_pressed("ui_accept") and not Input.is_action_pressed("ui_down") else 260.0)
	var end := size.y * 0.5 - v.size.y + 60
	v.position.y = maxf(y, end)
	if App.still() and v.size.y > size.y - 80: v.scale = Vector2.ONE * (size.y - 80) / v.size.y; v.position.x = size.x * (1 - v.scale.x) / 2
