class_name Store
## Atomic JSON files: write a sibling, flush, read it back, swap it in, keep the last good copy.
const VERSION := 1
static var last_error := ""
## Tests set this to simulate a failure at a given step: "write", "validate", "swap", "move".
static var fail_at := ""

static func save(path: String, data: Dictionary) -> bool:
	last_error = ""
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	var text := JSON.stringify(data)
	var head := JSON.stringify({"version": VERSION, "sum": text.md5_text()})
	var tmp := path + ".tmp"
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	if f == null or fail_at == "write":
		last_error = "Could not write the save. %s" % error_string(FileAccess.get_open_error())
		return false
	f.store_string(head + "\n" + text)
	f.flush()
	var bad := f.get_error() != OK
	f.close()
	if bad or fail_at == "validate" or parse(tmp).is_empty():
		last_error = "The disk refused the save. Your last good save is untouched."
		DirAccess.remove_absolute(tmp)
		return false
	# Only a readable save may replace the backup: a damaged one must never push out the last good copy.
	if FileAccess.file_exists(path) and not parse(path).is_empty():
		if FileAccess.file_exists(path + ".bak"): DirAccess.remove_absolute(path + ".bak")
		DirAccess.rename_absolute(path, path + ".bak")
	elif FileAccess.file_exists(path): DirAccess.remove_absolute(path)  # already kept as .broken by read()
	if fail_at == "swap": return false
	if DirAccess.rename_absolute(tmp, path) != OK:
		last_error = "Could not replace the save."
		return false
	return true

static func parse(path: String) -> Dictionary:
	if not FileAccess.file_exists(path): return {}
	var raw := FileAccess.get_file_as_string(path)
	var cut := raw.find("\n")
	if cut < 0: return {}
	var h := JSON.new()
	var j := JSON.new()
	var body := raw.substr(cut + 1)
	if h.parse(raw.substr(0, cut)) != OK or typeof(h.data) != TYPE_DICTIONARY or h.data.get("sum", "") != body.md5_text(): return {}
	if j.parse(body) != OK or typeof(j.data) != TYPE_DICTIONARY: return {}
	return migrate({"version": int(h.data.get("version", 0)), "data": DB.ints(j.data)})

## One step per version. Never skip a step and never edit an old one. See docs/SAVE_MIGRATION.md.
static func migrate(d: Dictionary) -> Dictionary:
	if d.version > VERSION: return {}
	while d.version < VERSION:
		match int(d.version):
			0: d.data["migrated_from"] = 0
		d.version += 1
	return d

## {"data":…, "state": ok|empty|recovered|broken}
static func read(path: String) -> Dictionary:
	var a := parse(path)
	if not a.is_empty(): return {"data": a.data, "state": "ok"}
	var there := FileAccess.file_exists(path)
	var b := parse(path + ".bak")
	if there:
		# Keep the damaged original for support instead of overwriting it.
		DirAccess.copy_absolute(path, path + ".broken")
	# Stopped mid-swap: the new file was complete and checked, but never got its name.
	var t := parse(path + ".tmp")
	if not there and not t.is_empty(): return {"data": t.data, "state": "recovered"}
	if not b.is_empty(): return {"data": b.data, "state": "recovered"}
	return {"data": {}, "state": "broken" if there else "empty"}

## Gives a save another name. Nothing is written, so it works on a full disk, and there is never a moment without the data.
static func move(from: String, to: String) -> bool:
	if fail_at == "move": return false
	if not FileAccess.file_exists(from) and FileAccess.file_exists(from + ".tmp"): DirAccess.rename_absolute(from + ".tmp", from)
	for x in [".bak", ""]:  # the voyage itself goes last, so "it was left where it is" stays true
		if fail_at == "move_late" and x == "": return false
		if FileAccess.file_exists(from + x) and DirAccess.rename_absolute(from + x, to + x) != OK: return false
	if FileAccess.file_exists(from + ".tmp"): DirAccess.remove_absolute(from + ".tmp")
	return not read(to).data.is_empty()

static func erase(path: String) -> void:
	for x in ["", ".bak", ".tmp"]:
		if FileAccess.file_exists(path + x): DirAccess.remove_absolute(path + x)
