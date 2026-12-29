extends "res://tests/harness.gd"
## Pure logic: days, hashing, daily picks, streak, review engine.


func _initialize() -> void:
	_days()
	_hash_and_random()
	_daily_plan()
	_streak()
	_review()
	finish("core_test")


func _days() -> void:
	var d := Day.from_date(2026, 12, 29)
	check(Day.to_iso(d) == "2026-12-29", "day round trip (%s)" % Day.to_iso(d))
	check(Day.from_iso("2026-12-29") == d, "iso parse")
	check(Day.from_iso("bad") == -1, "bad iso is -1")
	check(Day.from_date(2027, 1, 1) - d == 3, "days across new year")
	check(Day.from_date(2028, 3, 1) - Day.from_date(2028, 2, 28) == 2, "leap day counted")
	check(Day.weekday(Day.from_date(2026, 12, 29)) == 2, "29 Dec 2026 is a Tuesday")


func _hash_and_random() -> void:
	check(StableHash.of("") == 2166136261, "fnv offset basis")
	check(StableHash.of("a") == 0xE40C292C, "fnv-1a of 'a'")
	var a := SeededRandom.new(42)
	var b := SeededRandom.new(42)
	var same := true
	for i in range(100):
		if a.next_u32() != b.next_u32():
			same = false
	check(same, "same seed, same sequence")
	var r := SeededRandom.new(7)
	var hits := {}
	for i in range(1000):
		var v := r.below(10)
		check(v >= 0 and v < 10, "below() in range") if v < 0 or v >= 10 else null
		hits[v] = true
	check(hits.size() == 10, "below() reaches every value")
	var shuffled := SeededRandom.new(3).shuffle([1, 2, 3, 4, 5])
	shuffled.sort()
	check(shuffled == [1, 2, 3, 4, 5], "shuffle keeps every item")


func _daily_plan() -> void:
	var catalog := {"memory": ["sequence", "math", "color", "recall"], "maps": ["find", "flag"], "words": ["word"], "lessons": ["lesson", "trivia", "x"]}
	var start := Day.from_date(2026, 1, 1)
	var previous := {}
	var repeats := 0
	var counts := {}
	for i in range(400):
		var plan := DailyPlan.plan_for(start + i, catalog)
		check(plan.size() == 4, "four rounds a day") if plan.size() != 4 else null
		check(plan == DailyPlan.plan_for(start + i, catalog), "same date, same plan") if plan != DailyPlan.plan_for(start + i, catalog) else null
		var order := plan.map(func(p): return p.area)
		check(order == ["memory", "maps", "words", "lessons"], "area order") if order != ["memory", "maps", "words", "lessons"] else null
		for p in plan:
			if catalog[p.area].size() > 1 and previous.get(p.area, "") == p.game:
				repeats += 1
			previous[p.area] = p.game
			counts[p.game] = counts.get(p.game, 0) + 1
	check(repeats == 0, "no game repeats two days in a row (%d repeats)" % repeats)
	for game in ["sequence", "math", "color", "recall"]:
		check(absi(counts.get(game, 0) - 100) <= 2, "each memory game gets its fair share (%s: %d)" % [game, counts.get(game, 0)])
	var shuffled_catalog := {"memory": ["recall", "color", "math", "sequence"]}
	check(DailyPlan.plan_for(start, shuffled_catalog)[0].game == DailyPlan.plan_for(start, catalog)[0].game, "catalog order doesn't change picks")


func _streak() -> void:
	var t := 1000
	check(Streak.current([], [], t) == 0, "no days, no streak")
	check(Streak.current([t - 2, t - 1, t], [], t) == 3, "three days ending today")
	check(Streak.current([t - 2, t - 1], [], t) == 2, "streak alive before today's workout")
	check(Streak.current([t - 3, t - 2], [], t) == 0, "missed yesterday ends the streak")
	check(Streak.current([t - 3, t - 2], [t - 1], t) == 3, "a repaired day keeps it going")
	check(Streak.current([t, t + 1], [], t) == 2, "clock moved backward keeps the run")
	check(Streak.best([1, 2, 3, 10, 11], []) == 3, "best streak")
	check(Streak.best([1, 2, 3, 10, 11], [4, 5]) == 5, "best counts repairs")
	check(Streak.repairable_day([t - 3, t - 2], [], t) == t - 1, "yesterday can be repaired")
	check(Streak.repairable_day([t - 3], [], t) == -1, "two missed days can't be repaired")
	check(Streak.repairable_day([t - 2, t - 1], [], t) == -1, "nothing to repair")
	check(Streak.repairable_day([], [], t) == -1, "no run to save")
	# Missing a day touches only the current count: best and the log stay.
	var done := [t - 5, t - 4, t - 3]
	check(Streak.best(done, []) == 3 and Streak.current(done, [], t) == 0, "best survives a break")


func _review() -> void:
	var s := {}
	var today := 2000
	ReviewEngine.record(s, "fr", false, today)
	check(s.fr.due == today + 1, "missed comes back tomorrow")
	ReviewEngine.record(s, "fr", true, today + 1)
	check(s.fr.due == today + 2 and s.fr.step == 1, "first right: 1 day")
	ReviewEngine.record(s, "fr", true, today + 1)
	check(s.fr.step == 1, "a second right the same day doesn't count as spaced")
	ReviewEngine.record(s, "fr", true, today + 2)
	check(s.fr.due == today + 5, "second right: 3 days")
	ReviewEngine.record(s, "fr", true, today + 5)
	check(ReviewEngine.is_learned(s, "fr") and s.fr.due == today + 12, "third spaced right: learned, 7 days")
	ReviewEngine.record(s, "fr", false, today + 12, true)
	check(s.fr.step == 0 and s.fr.due == today + 13 and s.fr.sure_wrong == 1, "sure but wrong resets and is noted")
	# 90 simulated days: every item's next date follows the schedule.
	var state := {}
	var pool: Array = []
	for i in range(40):
		pool.append("item%d" % i)
	var rnd := SeededRandom.new(9)
	var bad := 0
	for d in range(90):
		var day := today + d
		var round_ids := ReviewEngine.pick_round(state, pool, day, 8, rnd)
		check(round_ids.size() == 8, "round is full") if round_ids.size() != 8 else null
		for id in round_ids:
			var right := rnd.below(4) != 0
			ReviewEngine.record(state, id, right, day)
			var e: Dictionary = state[id]
			if not right and e.due != day + 1:
				bad += 1
			if right and e.due != day + ReviewEngine.GAPS[clampi(e.step - 1, 0, 4)]:
				bad += 1
	check(bad == 0, "90 days of answers follow the schedule (%d off)" % bad)
	var due_state := {"a": {"due": today - 1, "step": 1}, "b": {"due": today + 5, "step": 2}}
	var picked := ReviewEngine.pick_round(due_state, ["a", "b", "c", "d"], today, 4, SeededRandom.new(1))
	check(picked[0] == "a", "due review comes first")
	check(picked.slice(1, 2).all(func(id): return id == "c" or id == "d"), "then new items")
