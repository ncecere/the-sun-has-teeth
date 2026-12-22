class_name DB
## Read-only content registry. Loaded once, shared by rules, tests, tools and UI.

const CONTENT_VERSION := 6
static var cards := {}
static var enemies := {}
static var relics := {}
static var powers := {}
static var events := {}
static var card_list: Array = []
static var enemy_list: Array = []
static var relic_list: Array = []
static var event_list: Array = []
static var loaded := false

const HEROES := {
	"breakwater": {"id": "breakwater", "name": "Orrin", "title": "the Breakwater", "hp": 72, "tag": "Approachable",
		"quote": "I can get you across. Coming back costs extra.",
		"bio": "A harbor pilot. His harpoon is still tied to the rope he cut when he saved his village instead of his sister.",
		"passive": "The first time you reach 5 Guard each turn, gain 1 Surge. Surge stays with you, up to 4.",
		"ways": ["Pile up Guard, then turn it into a Keelhaul", "Bank Surge for one King Tide", "Cast cheap and often with Short Cast"],
		"deck": ["sounding", "sounding", "tow_line", "salt_wall", "salt_wall", "oilskin", "milk_tooth", "rook_post", "brace", "riptide"], "art": "orrin", "res": "surge"},
	"mirror": {"id": "mirror", "name": "Sela", "title": "the Glazier", "hp": 66, "tag": "Tactical",
		"quote": "I charge double for an honest likeness.",
		"bio": "She repaired a palace mirror and found that the king's reflection had aged without him.",
		"passive": "The first time each turn you play two different suits in a row, gain a Facet. When you end your turn, up to 2 Facets become 3 Guard each. Holds 6.",
		"ways": ["Weave cheap suits into steady Guard", "Save Facets to Cut to Pieces", "Steal Shells to set up Borrowed Face"],
		"deck": ["sounding", "sounding", "offcut", "salt_wall", "salt_wall", "hand_glass", "milk_tooth", "rook_post", "bevel", "silver_lining"], "art": "sela", "res": "facet"},
	"gardener": {"id": "gardener", "name": "Yew", "title": "the Grave Gardener", "hp": 68, "tag": "Patient",
		"quote": "Some weeds are the last of their kind.",
		"bio": "He plants a flower wherever a person is forgotten. His coat has grown too heavy to remove.",
		"passive": "Feeding a card puts 1 Briar on the enemy you stole from. Briar hurts its host before it acts, if it gets through Guard. Then half of it fades. Up to 12 each.",
		"ways": ["Spread Briar and wait behind a fence", "Grow one patch and Reap it", "Steal small to mark the right enemy"],
		"deck": ["sounding", "sounding", "thistle", "salt_wall", "salt_wall", "leaf_litter", "milk_tooth", "rook_post", "plant", "mulch"], "art": "yew", "res": "briar"},
	"astronomer": {"id": "astronomer", "name": "Vesper", "title": "the Astronomer", "hp": 60, "tag": "Expert",
		"quote": "We used to have a word for tomorrow.",
		"bio": "She charted the night so precisely that the stars started following her pencil.",
		"passive": "Every play turns the Orbit: Dawn, Noon, Dark. Dawn gives 2 Guard. Noon adds 2 to the first hit. Every third Dark play draws 1.",
		"ways": ["Line big hits up with Noon", "Circle back to Dawn for Guard", "Live in the Dark and never run dry"],
		"deck": ["sounding", "sounding", "star_pin", "salt_wall", "salt_wall", "night_shawl", "milk_tooth", "rook_post", "ephemeris", "moon_hook"], "art": "vesper", "res": "orbit"},
	"puller": {"id": "puller", "name": "Maren", "title": "the Tooth-Puller", "hp": 76, "tag": "Reckless",
		"quote": "This will hurt one of us.",
		"bio": "A town dentist. Years ago she pulled one tooth from the sun. It has been asking for her by name.",
		"passive": "Start each fight with 3 Ivory. When you Feed, gain Ivory for each tooth now lit: 1, then 2, then 3 as it bites. Holds 8. The bite costs you 2 HP less.",
		"ways": ["Live at two lit teeth, where every blow lands harder", "Hoard Ivory for one Full Extraction", "Let it bite, and be paid for it"],
		"deck": ["sounding", "sounding", "small_pliers", "salt_wall", "salt_wall", "bitten_apron", "milk_tooth", "rook_post", "extraction", "numb"], "art": "maren", "res": "ivory"},
}
## A second way to begin, open after a hero's first homecoming: two shared cards out, two of their own in.
const SATCHELS := {
	"breakwater": {"name": "Rope and gaff", "out": ["sounding", "salt_wall"], "in": ["haul_away", "slip_knot"], "text": "Surge from the first turn, and something to spend it on."},
	"mirror": {"name": "Offcuts", "out": ["sounding", "sounding"], "in": ["hairline", "other_hand"], "text": "Smaller pieces, more pairs, more Facets."},
	"gardener": {"name": "Seed tin", "out": ["sounding", "salt_wall"], "in": ["nettle", "topsoil"], "text": "Briar before the first theft."},
	"astronomer": {"name": "Night bag", "out": ["sounding", "milk_tooth"], "in": ["perihelion", "tide_table"], "text": "Turn the Orbit faster and hit at Noon."},
	"puller": {"name": "House calls", "out": ["sounding", "milk_tooth"], "in": ["loose_tooth", "bite_block"], "text": "Spend Ivory early. Get hungry on purpose."},
}
static func starter(hero: String, satchel: bool) -> Array:
	var d: Array = HEROES[hero].deck.duplicate()
	if satchel:
		for i in SATCHELS[hero].out: d.erase(i)
		d.append_array(SATCHELS[hero]["in"])
	return d
const HERO_ORDER := ["breakwater", "mirror", "gardener", "astronomer", "puller"]
const REGIONS := {
	"salt": {"name": "Salt Roads", "slot": 0, "line": "Everyone here is fishing for their own name.", "stages": ["stage_salt_1", "stage_salt_2", "stage_salt_3", "stage_salt_5"], "boss_stage": "stage_salt_4", "chart": "chart_salt"},
	"market": {"name": "The Hanging Market", "slot": 0, "line": "Everything is for sale, including the way down.", "stages": ["stage_market_1", "stage_market_2", "stage_market_3", "stage_market_5"], "boss_stage": "stage_market_4", "chart": "chart_market"},
	"orchard": {"name": "Orchard of Glass", "slot": 1, "line": "Each fruit holds a life you could have led.", "stages": ["stage_orchard_1", "stage_orchard_2", "stage_orchard_3", "stage_orchard_5"], "boss_stage": "stage_orchard_4", "chart": "chart_orchard"},
	"marsh": {"name": "The Paper Marsh", "slot": 1, "line": "Letters nobody sent have taken root.", "stages": ["stage_marsh_1", "stage_marsh_2", "stage_marsh_3", "stage_marsh_5"], "boss_stage": "stage_marsh_4", "chart": "chart_marsh"},
	"noon": {"name": "Palace of Noon", "slot": 2, "line": "It runs on the shadows of vanished cities.", "stages": ["stage_noon_1", "stage_noon_2", "stage_noon_3", "stage_noon_5"], "boss_stage": "stage_noon_4", "chart": "chart_noon"},
	"under": {"name": "The Night Underneath", "slot": 2, "line": "The palace keeps its dark down here.", "stages": ["stage_under_1", "stage_under_2", "stage_under_3", "stage_under_5"], "boss_stage": "stage_under_4", "chart": "chart_under"},
	"sun": {"name": "Inside the Sun", "slot": 3, "line": "Which of us gets to forget?", "stages": ["stage_sun"], "boss_stage": "stage_sun", "chart": "chart_noon"},
}
const SUIT_NAME := {"F": "Fang", "S": "Shell", "T": "Star"}
## What some groups do for each other. The numbers live in combat.gd beside the rules that use them.
const BONDS := {
	"front": "In Front. While the first of them stands, your hits on the others do 3 less.",
	"lean": "Shoulder to Shoulder. When one gains Guard from its own Shell, the others gain half as much.",
	"avenge": "Blood Price. When one falls, each one left gains 3 Power.",
	"cover": "Covering Blow. Steal from one and the first Fang of the others hits for 3 more.",
	"slight": "Overlooked. End your turn without hitting one of them and its first Fang hits for 3 more.",
	"nerve": "Lost Nerve. When one falls, the others' last moves this turn are called off. This gives no Memory.",
	"rope": "Roped Together. Steal from one and the first Fang of the others hits for 3 less.",
}
static var groups := {}
## Relic effects that never touch a fight.
const ROAD_STATS := ["gold_normal", "gold_elite", "gold_region", "refuge_upgrade_heal", "refuge_heal", "refuge_enter", "heal_elite", "heal_win", "letter_home", "green_flash", "skip_gold", "shop_card_off", "shop_first_off", "removal_off", "draft_plus", "story_heal", "rest_half", "auto_upgrade", "elite_extra"]

static func load_all() -> void:
	if loaded:
		return
	loaded = true
	card_list = read_json("res://game/content/cards.json")
	enemy_list = read_json("res://game/content/enemies.json")
	relic_list = read_json("res://game/content/relics.json")
	for c in card_list: cards[c.id] = c
	for e in enemy_list: enemies[e.id] = e
	for r in relic_list: relics[r.id] = r
	for p in read_json("res://game/content/powers.json"): powers[p.id] = p
	groups = read_json("res://game/content/formations.json")
	if FileAccess.file_exists("res://game/content/events.json"):
		event_list = read_json("res://game/content/events.json")
		for e in event_list: events[e.id] = e

static func read_json(path: String) -> Variant:
	return ints(JSON.parse_string(FileAccess.get_file_as_string(path)))

## JSON turns every number into a float. The rules only use integers, so put them back.
static func ints(v: Variant) -> Variant:
	match typeof(v):
		TYPE_FLOAT:
			return int(v)
		TYPE_ARRAY:
			for i in v.size(): v[i] = ints(v[i])
		TYPE_DICTIONARY:
			for k in v: v[k] = ints(v[k])
	return v

static func region_enemies(region: String, kind: String) -> Array:
	var out := []
	for e in enemy_list:
		if e.region == region and e.kind == kind: out.append(e.id)
	return out

## Every distinct battle in a region: solo foes, authored pairs and trios, elites and bosses.
static func formations(region: String, kind: String) -> Array:
	var ids := region_enemies(region, kind)
	var out := []
	for i in ids: out.append([i])
	if kind == "normal": for g in groups.get(region, []): out.append(g.foes.duplicate())
	return out

## How this group fights together, or "".
static func bond(ids: Array) -> String:
	if ids.size() < 2 or not enemies.has(ids[0]): return ""
	for g in groups.get(enemies[ids[0]].region, []): if g.foes == ids: return g.bond
	return LURK.get(ids[0], "")
## Whoever waits in ambush brings a habit of their own to any company they are found in.
## Which of its rows each member of a group starts on, where the usual first, second, third is unkind.
const START_ROWS := {"shard_stag+soot_moth+fruit_thief": [0, 0, 2]}
const LURK := {"rope_mother": "rope", "pocket_choir": "lean", "grave_hen": "nerve", "wet_accountant": "cover", "matchbox_king": "nerve", "lidless": "rope"}

static func fights(relic: String) -> bool:
	var r: Dictionary = relics[relic]
	return r.has("t") and not r.t.is_empty() or r.get("stat", {}).keys().any(func(k): return not ROAD_STATS.has(k))

static func pool(id: String) -> Array:
	var out := []
	for c in card_list:
		if c.pool == id: out.append(c)
	return out
