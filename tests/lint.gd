extends SceneTree
## Parses every script. Prints what failed.
func _initialize() -> void:
	var bad := 0
	var n := 0
	var todo := ["res://game", "res://tests", "res://tools"]
	while not todo.is_empty():
		var d: String = todo.pop_back()
		for s in DirAccess.get_directories_at(d): todo.append(d + "/" + s)
		for f in DirAccess.get_files_at(d):
			if f.ends_with(".gd"):
				n += 1
				var r = load(d + "/" + f)
				if r == null or not r.can_instantiate():
					bad += 1
					print("BAD ", d, "/", f)
	print("lint: %d scripts, %d bad" % [n, bad])
	quit(1 if bad else 0)
