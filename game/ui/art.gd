class_name Art
## Lazy texture lookup over assets/runtime. Missing art returns null and is reported once.
static var cache := {}
static var meta := {}
static var warned := {}

static func info() -> Dictionary:
	if meta.is_empty(): meta = JSON.parse_string(FileAccess.get_file_as_string("res://game/content/art.json"))
	return meta

static func tex(path: String) -> Texture2D:
	if cache.has(path): return cache[path]
	var full := "res://assets/runtime/" + path
	var t: Texture2D = load(full) if ResourceLoader.exists(full) else null
	if t == null and not warned.has(path):
		warned[path] = true
		push_warning("art missing: " + path)
	cache[path] = t
	return t

static func has(path: String) -> bool: return ResourceLoader.exists("res://assets/runtime/" + path)
static func card(id: String) -> Texture2D: return tex("cards/%s.webp" % id)
static func relic(id: String) -> Texture2D: return tex("relics/%s.webp" % id)
static func scene(id: String) -> Texture2D: return tex("scenes/%s.webp" % id)
static func event(id: String) -> Texture2D: return tex("events/%s.webp" % id)
static func ui(id: String) -> Texture2D: return tex("ui/%s.png" % id)
static func prop(id: String) -> Texture2D: return tex("props/%s.webp" % id) if has("props/%s.webp" % id) else null
static func actor(id: String) -> Texture2D: return tex("actors/%s.webp" % id)
static func actor_info(id: String) -> Dictionary: return info().actors.get(id, {})
static func floor_y(stage: String) -> float: return float(info().floor.get(stage, 0.66))
## Large scenes are dropped when leaving a screen so memory stays flat over a long session.
static func trim() -> void:
	for k in cache.keys():
		if k.begins_with("scenes/") or k.begins_with("actors/") or k.begins_with("events/"): cache.erase(k)
