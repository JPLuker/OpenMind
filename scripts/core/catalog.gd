class_name Catalog
extends RefCounted
## Every game, the area it belongs to, and the scene script that plays it.
## Adding a game here puts it in Practice and in the daily rotation.

const GAMES := {
	"sequence": {"area": "memory", "script": "res://scripts/rounds/sequence_round.gd"},
	"find": {"area": "maps", "script": "res://scripts/rounds/find_round.gd"},
	"flag": {"area": "maps", "script": "res://scripts/rounds/find_round.gd"},
	"capital": {"area": "maps", "script": "res://scripts/rounds/find_round.gd"},
	"recall": {"area": "memory", "script": "res://scripts/rounds/recall_round.gd"},
	"palace": {"area": "memory", "script": "res://scripts/rounds/palace_round.gd"},
	"math": {"area": "memory", "script": "res://scripts/rounds/math_round.gd"},
	"word": {"area": "words", "script": "res://scripts/rounds/words_round.gd"},
	"lesson": {"area": "lessons", "script": "res://scripts/rounds/lessons_round.gd"},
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
