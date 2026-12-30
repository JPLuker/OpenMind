class_name Content
extends RefCounted
## The built content files (tools/build_content.py), loaded once.

static var _cache: Dictionary = {}


static func load_json(file: String) -> Dictionary:
	if not _cache.has(file):
		var parsed = JSON.parse_string(FileAccess.get_file_as_string("res://data/" + file))
		_cache[file] = parsed if parsed is Dictionary else {}
	return _cache[file]


static func world() -> Dictionary:
	return load_json("world.json")


## Words with the plain-English wording (data/word_plain.json) laid over the
## dictionary's. The dictionary's own definition stays as source_definition.
static func words() -> Array:
	if not _cache.has("words_plain"):
		var plain: Dictionary = load_json("word_plain.json").get("words", {})
		var out: Array = []
		for w in load_json("words.json").get("words", []):
			var merged: Dictionary = w.duplicate()
			if plain.has(w.id):
				merged.source_definition = w.definition
				merged.definition = plain[w.id].plain
				merged.example = plain[w.id].example
				merged.plain = true
			out.append(merged)
		_cache["words_plain"] = out
	return _cache["words_plain"]


static func trivia() -> Array:
	return load_json("trivia.json").get("questions", [])


static func lessons() -> Array:
	return load_json("lessons.json").get("lessons", [])


static func country(id: String) -> Dictionary:
	for c in world().get("countries", []):
		if c.id == id:
			return c
	return {}


## A fixed pick per day from a list of ids: each day takes the next id from a
## seeded shuffle, so no id repeats until the list runs out.
static func pick_for_day(kind: String, ids: Array, day: int) -> String:
	if ids.is_empty():
		return ""
	var sorted := ids.duplicate()
	sorted.sort()
	var cycle := floori(day / float(sorted.size()))
	var order := SeededRandom.new(StableHash.of("%s:%d" % [kind, cycle])).shuffle(sorted)
	return order[day - cycle * sorted.size()]


static func trivia_item(id: String) -> Dictionary:
	for t in trivia():
		if t.id == id:
			return t
	return {}


static func word(id: String) -> Dictionary:
	for w in words():
		if w.id == id:
			return w
	return {}


static func lesson(id: String) -> Dictionary:
	for l in lessons():
		if l.id == id:
			return l
	return {}


## Today's word: each day takes the next word from a fixed shuffle of the list,
## so every phone has the same word and none repeats until the list runs out.
static func word_for_day(day: int) -> Dictionary:
	var list := words()
	if list.is_empty():
		return {}
	var ids: Array = list.map(func(w): return w.id)
	ids.sort()
	var cycle := floori(day / float(ids.size()))
	var order := SeededRandom.new(StableHash.of("words:%d" % cycle)).shuffle(ids)
	var id: String = order[day - cycle * ids.size()]
	for w in list:
		if w.id == id:
			return w
	return {}
