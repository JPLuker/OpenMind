extends QuizRound
## Memory: the memory palace (RESEARCH.md F3, B8). You walk through your own
## home in your head; the game names a place and a thing to picture there,
## one card each, then asks you to walk back: what was at each place?
## No art: the pictures are yours. Starts at four places and adds one after a
## perfect walk (WorkoutSession.start_for).

var places: Array = []
var items: Array = []


func _pick_ids() -> Array:
	var data := Content.load_json("palace.json")
	var all_places: Array = data.get("places", [])
	var length := clampi(int(context.get("start", 4)), 3, all_places.size())
	var picked: Array = rng().shuffle(data.get("items", []).duplicate())
	var out: Array = ["walk"]
	for i in range(length):
		out.append("place:%d:%s" % [i, picked[i]])
	return out


func _question_for(id: String) -> Dictionary:
	var data := Content.load_json("palace.json")
	var all_places: Array = data.get("places", [])
	var all_items: Array = data.get("items", [])
	if id == "walk":
		var cards: Array = []
		for other in ids:
			if other == "walk":
				continue
			var i := int(other.get_slice(":", 1))
			var thing: String = other.get_slice(":", 2)
			cards.append({"text": "At %s: %s.\nPicture it there, as big and odd as you can." % [all_places[i], thing]})
		return {"id": id, "prompt": "Walk through your home", "cards": cards, "art": "house", "go": "Walk back", "review_id": ""}
	var i := int(id.get_slice(":", 1))
	var thing: String = id.get_slice(":", 2)
	# Wrong options come from the other things on today's walk first, so the
	# question is which one was here, not which one was on the walk at all.
	var today: Array = []
	for other in ids:
		if other != "walk" and other != id:
			today.append(other.get_slice(":", 2))
	var r := SeededRandom.new(StableHash.of(id + str(context.get("seed", 1))))
	var wrong: Array = r.shuffle(today).slice(0, 3)
	var extra: Array = r.shuffle(all_items.filter(func(x): return x != thing and not wrong.has(x)))
	while wrong.size() < 3:
		wrong.append(extra.pop_back())
	return {"id": id, "prompt": "What was at %s?" % all_places[i], "answer": thing, "options": r.shuffle([thing] + wrong), "note": "", "review_id": ""}


## The walk back is a plain list; no "sure or guessing?" here.
func asks_confidence() -> bool:
	return false
