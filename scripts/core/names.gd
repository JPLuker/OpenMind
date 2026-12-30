class_name Names
extends RefCounted
## Area and game names live in data/names.json. They're Joseph's to write. The
## working names show plainly on screen (Joseph, 2026-12-30: "Plain names for
## now"); "final": false in the file marks the ones still his to write.

const PATH := "res://data/names.json"
static var _cache: Dictionary = {}


static func _data() -> Dictionary:
	if _cache.is_empty():
		var parsed = JSON.parse_string(FileAccess.get_file_as_string(PATH))
		_cache = parsed if parsed is Dictionary else {"areas": {}, "games": {}}
	return _cache


static func area(id: String) -> String:
	return _label(_data().areas.get(id, {"label": id, "final": false}))


static func game(id: String) -> String:
	return _label(_data().games.get(id, {"label": id, "final": false}))


static func _label(entry: Dictionary) -> String:
	return str(entry.label)


## Names Joseph hasn't written yet, for the docs and the build's test list.
static func unwritten() -> Array:
	var out: Array = []
	for group in ["areas", "games"]:
		for id in _data()[group]:
			if not _data()[group][id].get("final", false):
				out.append(_data()[group][id].label)
	return out
