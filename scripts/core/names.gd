class_name Names
extends RefCounted
## Area and game names live in data/names.json. They're Joseph's to write; until
## one is marked final it shows with [Placeholder] so nobody mistakes it for his.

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
	return entry.label if entry.get("final", false) else "%s [Placeholder]" % entry.label
