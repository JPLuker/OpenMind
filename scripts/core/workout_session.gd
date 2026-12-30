class_name WorkoutSession
extends RefCounted
## A run of rounds: today's workout, a catch-up that repairs yesterday's streak,
## or one Practice round. Progress is saved after every answer, so closing the
## app mid-round picks up in the same round, with the same score, until midnight.

var store: Store
var kind := "daily"     # daily, repair, practice
var day := 0            # the day this run counts for (the missed day, for a repair)
var today := 0
var plan: Array = []    # [{area, game}]
var index := 0
var results: Array = [] # finished rounds' results
var partial: Dictionary = {}


static func daily(s: Store, on_day: int) -> WorkoutSession:
	var w := WorkoutSession.new()
	w.store = s
	w.kind = "daily"
	w.day = on_day
	w.today = on_day
	w.plan = DailyPlan.plan_for(on_day, Catalog.by_area())
	var saved: Dictionary = s.data.progress
	if saved.get("kind", "") == "daily" and int(saved.get("day", -1)) == on_day:
		w.index = int(saved.get("index", 0))
		w.results = saved.get("results", [])
		w.partial = saved.get("partial", {})
	return w


## The short catch-up for a missed day: that day's first two rounds.
static func repair(s: Store, missed: int, on_day: int) -> WorkoutSession:
	var w := WorkoutSession.new()
	w.store = s
	w.kind = "repair"
	w.day = missed
	w.today = on_day
	w.plan = DailyPlan.plan_for(missed, Catalog.by_area()).slice(0, 2)
	var saved: Dictionary = s.data.progress
	if saved.get("kind", "") == "repair" and int(saved.get("day", -1)) == missed and int(saved.get("today", -1)) == on_day:
		w.index = int(saved.get("index", 0))
		w.results = saved.get("results", [])
		w.partial = saved.get("partial", {})
	return w


static func practice(s: Store, game: String, on_day: int) -> WorkoutSession:
	var w := WorkoutSession.new()
	w.store = s
	w.kind = "practice"
	w.day = on_day
	w.today = on_day
	w.plan = [{"area": Catalog.area_of(game), "game": game}]
	return w


func is_done() -> bool:
	return index >= plan.size()


func current() -> Dictionary:
	return plan[index] if not is_done() else {}


## Same seed for the same day and round everywhere; practice varies each time.
func seed_for_round() -> int:
	var salt := "practice:%d:%d" % [today, store.data.results.size()] if kind == "practice" else "%s:%d:%d" % [kind, day, index]
	return StableHash.of(salt)


## The review state for the current area lives in the save, so answers update
## it in place and it's written with every save (RESEARCH.md W1).
func context() -> Dictionary:
	var reviews: Dictionary = store.data.review
	var area: String = current().get("area", "")
	if not reviews.has(area):
		reviews[area] = {}
	var profile: Dictionary = store.data.profile
	return {"day": today, "seed": seed_for_round(), "difficulty": 0, "resume": partial, "review": reviews[area],
		"scale": Profile.scale(profile, area, kind), "level": Profile.level(profile),
		"start": start_for(str(current().get("game", "")), store.data.results)}


## Sequence starts one tile below the longest you reached last time (at least
## 3), so it adapts from play instead of a question. 4 the first time.
static func sequence_start(results: Array) -> int:
	for i in range(results.size() - 1, -1, -1):
		var r: Dictionary = results[i]
		if r.get("game", "") == "sequence" and int(r.get("score", 0)) > 0:
			return clampi(int(r.score) - 1, 3, 8)
	return 4


## Where a game starts, measured by play (RESEARCH.md B10, F2):
##   sequence: one below your longest last time, 3 to 8, 4 the first time
##   recall: one word more after a perfect list, one fewer after a miss
##   palace: one more place after a perfect walk, 3 to 8, 4 the first time
##   math: one step harder for each round you got 80% or more, up to 3
static func start_for(game: String, results: Array) -> int:
	match game:
		"sequence":
			return sequence_start(results)
		"recall":
			for i in range(results.size() - 1, -1, -1):
				var r: Dictionary = results[i]
				if r.get("game", "") == "recall":
					return clampi(int(r.max) + (1 if int(r.score) >= int(r.max) else -1), 3, 8)
			return 4
		"palace":
			for i in range(results.size() - 1, -1, -1):
				var r: Dictionary = results[i]
				if r.get("game", "") == "palace":
					return clampi(int(r.max) + (1 if int(r.score) >= int(r.max) else 0), 3, 8)
			return 4
		"math":
			var good := 0
			for r in results:
				if r.get("game", "") == "math" and int(r.get("max", 0)) > 0 and float(r.score) / float(r.max) >= 0.8:
					good += 1
			return mini(good, 3)
	return 0


func save_partial(round_state: Dictionary) -> void:
	partial = round_state
	_persist()


func finish_round(result: Dictionary) -> void:
	var entry := {"day": today, "kind": kind, "area": current().area, "game": current().game, "score": int(result.score), "max": int(result.max)}
	results.append(entry)
	store.data.results.append(entry)
	var bests: Dictionary = store.data.bests
	bests[entry.game] = maxi(int(bests.get(entry.game, 0)), entry.score)
	index += 1
	partial = {}
	if is_done():
		_complete()
	_persist()


func _complete() -> void:
	if kind == "daily" and not store.data.done.has(day):
		store.data.done.append(day)
	elif kind == "repair" and not store.data.repaired.has(day):
		store.data.repaired.append(day)


func _persist() -> void:
	if kind == "practice":
		store.save()
		return
	if is_done():
		store.data.progress = {}
	else:
		store.data.progress = {"kind": kind, "day": day, "today": today, "index": index, "results": results, "partial": partial}
	store.save()


## This run's rounds as results lines, with each area's recent average.
static func recent_percent(all_results: Array, area: String, before_day: int, count: int = 7) -> float:
	var picked: Array = []
	for i in range(all_results.size() - 1, -1, -1):
		var r: Dictionary = all_results[i]
		if r.area == area and int(r.day) < before_day and r.get("kind", "daily") != "practice" and int(r.max) > 0:
			picked.append(float(r.score) / float(r.max))
			if picked.size() >= count:
				break
	if picked.is_empty():
		return -1.0
	var total := 0.0
	for p in picked:
		total += p
	return total / picked.size()
