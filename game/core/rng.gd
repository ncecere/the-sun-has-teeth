class_name Rng
## Small deterministic generator (mulberry32) whose whole state is one integer in a dictionary.
## Streams live in the run state as {name: int} so a save restores them exactly.

static func seed_from(text: String) -> int:
	var h := 2166136261
	for b in text.to_utf8_buffer():
		h = ((h ^ b) * 16777619) & 0xFFFFFFFF
	return h

static func next(streams: Dictionary, key: String) -> int:
	var a: int = (int(streams[key]) + 0x6D2B79F5) & 0xFFFFFFFF
	streams[key] = a
	var t := _imul(a ^ (a >> 15), a | 1)
	t = (t ^ (t + _imul(t ^ (t >> 7), t | 61))) & 0xFFFFFFFF
	return (t ^ (t >> 14)) & 0xFFFFFFFF

static func below(streams: Dictionary, key: String, n: int) -> int:
	return next(streams, key) % n if n > 0 else 0

static func shuffle(streams: Dictionary, key: String, a: Array) -> void:
	for i in range(a.size() - 1, 0, -1):
		var j := below(streams, key, i + 1)
		var t = a[i]
		a[i] = a[j]
		a[j] = t

static func _imul(a: int, b: int) -> int:
	# 32-bit multiply without 64-bit overflow surprises
	var lo := (a & 0xFFFF) * b
	var hi := (((a >> 16) & 0xFFFF) * b) & 0xFFFF
	return (lo + (hi << 16)) & 0xFFFFFFFF
