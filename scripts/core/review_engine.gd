class_name ReviewEngine
extends RefCounted
## Spaced review shared by Maps, Words and Lessons (RESEARCH.md W1 to W5).
## Missed items come back the next day. Correct answers push an item out along
## GAPS, counting at most one step per day, because spaced recalls are what
## make it stick (successive relearning). Three spaced correct recalls = learned.
##
## state: Dictionary of item id -> entry Dictionary (see _blank).

const GAPS: Array[int] = [1, 3, 7, 14, 30]
const LEARNED_AFTER := 3


static func _blank(today: int) -> Dictionary:
	return {"step": 0, "due": today, "seen": 0, "right": 0, "wrong": 0, "sure_wrong": 0, "last": -1, "last_right": -1}


static func record(state: Dictionary, id: String, correct: bool, today: int, sure: bool = false) -> void:
	var e: Dictionary = state.get(id, _blank(today))
	e.seen += 1
	if correct:
		e.right += 1
		if e.last_right != today:
			e.step += 1
			e.last_right = today
		e.due = today + GAPS[clampi(e.step - 1, 0, GAPS.size() - 1)]
	else:
		e.wrong += 1
		e.step = 0
		e.due = today + 1
		if sure:
			e.sure_wrong += 1
	e.last = today
	state[id] = e


static func is_learned(state: Dictionary, id: String) -> bool:
	return state.has(id) and int(state[id].step) >= LEARNED_AFTER


static func due_ids(state: Dictionary, today: int) -> Array[String]:
	var ids: Array[String] = []
	for id in state:
		if int(state[id].due) <= today:
			ids.append(id)
	ids.sort_custom(func(a: String, b: String) -> bool:
		var da := int(state[a].due)
		var db := int(state[b].due)
		return da < db or (da == db and a < b))
	return ids


## Picks `size` items: up to half review that's due (oldest first), the rest new
## from pool, topped up with whichever is left. rnd keeps new picks varied.
static func pick_round(state: Dictionary, pool: Array, today: int, size: int, rnd: SeededRandom) -> Array[String]:
	var chosen: Array[String] = []
	var in_pool := {}
	for id in pool:
		in_pool[id] = true
	var due := due_ids(state, today).filter(func(id): return in_pool.has(id))
	var review_slots := ceili(size / 2.0)
	for id in due:
		if chosen.size() >= review_slots:
			break
		chosen.append(id)
	var fresh := rnd.shuffle(pool.filter(func(id): return not state.has(id)))
	for id in fresh:
		if chosen.size() >= size:
			break
		chosen.append(id)
	for id in due:
		if chosen.size() >= size:
			break
		if not chosen.has(id):
			chosen.append(id)
	if chosen.size() < size:
		for id in rnd.shuffle(pool):
			if chosen.size() >= size:
				break
			if not chosen.has(id):
				chosen.append(id)
	return chosen
