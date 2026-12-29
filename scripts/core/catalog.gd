class_name Catalog
extends RefCounted
## Every game, the area it belongs to, and the scene script that plays it.
## Adding a game here puts it in Practice and in the daily rotation.

const GAMES := {
	"sequence": {"area": "memory", "script": "res://scripts/rounds/sequence_round.gd"},
	"maps_stub": {"area": "maps", "script": "res://scripts/rounds/stub_round.gd"},
	"words_stub": {"area": "words", "script": "res://scripts/rounds/stub_round.gd"},
	"lessons_stub": {"area": "lessons", "script": "res://scripts/rounds/stub_round.gd"},
}


## area -> [game ids], the shape DailyPlan wants.
static func by_area() -> Dictionary:
	var out := {}
	for id in GAMES:
		var area: String = GAMES[id].area
		if not out.has(area):
			out[area] = []
		out[area].append(id)
	return out


static func area_of(game: String) -> String:
	return GAMES.get(game, {}).get("area", "")


static func make_round(game: String) -> Round:
	var script: GDScript = load(GAMES[game].script)
	var r: Round = script.new()
	r.game = game
	r.name = "Round"
	return r
