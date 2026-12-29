class_name Streak
extends RefCounted
## The daily streak: days in a row with a finished workout.
## Joseph's exception to his no-streaks rule (docs/DECISIONS.md, 2026-12-29),
## built on RESEARCH.md S1 to S5:
## - A missed day can be repaired the next day with a short catch-up (S1).
## - The streak never gates anything (S4), and the log keeps every day (S5).
##
## done: Array of day numbers with a finished workout.
## repaired: Array of day numbers that were missed and then repaired.


static func counted(done: Array, repaired: Array) -> Dictionary:
	var days := {}
	for d in done:
		days[int(d)] = true
	for d in repaired:
		days[int(d)] = true
	return days


## Days in a row, ending today or yesterday. If the clock moved backward and the
## last counted day is after today, the run ending there still counts.
static func current(done: Array, repaired: Array, today: int) -> int:
	var days := counted(done, repaired)
	if days.is_empty():
		return 0
	var last: int = days.keys().max()
	if last < today - 1:
		return 0
	var run := 0
	var d := last
	while days.has(d):
		run += 1
		d -= 1
	return run


static func best(done: Array, repaired: Array) -> int:
	var days := counted(done, repaired)
	var top := 0
	for d in days:
		if days.has(d - 1):
			continue
		var run := 0
		var cursor: int = d
		while days.has(cursor):
			run += 1
			cursor += 1
		top = maxi(top, run)
	return top


## The day that can be repaired today, or -1. Only yesterday, only if it was
## missed, and only if the day before it was counted (there is a run to save).
static func repairable_day(done: Array, repaired: Array, today: int) -> int:
	var days := counted(done, repaired)
	var missed := today - 1
	if days.has(missed) or not days.has(missed - 1):
		return -1
	return missed
