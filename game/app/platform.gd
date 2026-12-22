class_name Platform
## Narrow seam for a storefront. The local build needs none of it. A Steam build would subclass this and
## initialise only with an authorised SDK and app ID, neither of which is in this repository.
static var queue: Array = []
static var backend: RefCounted = null
static func achieve(id: String) -> void:
	if backend != null: backend.achieve(id)
	elif not queue.has(id): queue.append(id)
static func presence(text: String) -> void:
	if backend != null: backend.presence(text)
static func name() -> String: return "local" if backend == null else backend.name()
