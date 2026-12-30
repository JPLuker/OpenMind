class_name Credits
extends RefCounted
## Credits come from data/credits.json, which also lists where every piece of
## content and art came from (docs/CONTENT_SOURCES.md).

const PATH := "res://data/credits.json"


static func load_data() -> Dictionary:
	var parsed = JSON.parse_string(FileAccess.get_file_as_string(PATH))
	return parsed if parsed is Dictionary else {}


static func lines() -> Array[String]:
	var out: Array[String] = []
	var d := load_data()
	for person in d.get("people", []):
		out.append("%s: %s" % [person.role, person.name])
	for source in d.get("sources", []):
		out.append("%s, %s" % [source.name, source.license])
	for item in d.get("art", []):
		out.append("%s: %s (%s)" % [item.get("name", item.path.get_file()), item.creator, item.license])
	return out
