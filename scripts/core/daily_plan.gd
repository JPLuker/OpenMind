class_name DailyPlan
extends RefCounted
## Today's workout: one game per area, picked from the date alone, so every
## device gets the same workout with no server. Within an area a game never
## repeats two days in a row.

const AREA_ORDER: Array[String] = ["memory", "maps", "words", "lessons"]


## catalog: area -> Array of game ids. Returns [{area, game}] in workout order.
static func plan_for(day: int, catalog: Dictionary) -> Array[Dictionary]:
	var plan: Array[Dictionary] = []
	for area in AREA_ORDER:
		var games: Array = catalog.get(area, [])
		if games.is_empty():
			continue
		plan.append({"area": area, "game": pick(day, area, games)})
	return plan


static func pick(day: int, area: String, games: Array) -> String:
	var n := games.size()
	if n == 0:
		return ""
	var sorted := games.duplicate()
	sorted.sort()
	if n == 1:
		return sorted[0]
	if n == 2:
		return sorted[posmod(day + StableHash.of(area), 2)]
	# Days come in blocks of n. Each block is a shuffle of every game, so no
	# game repeats inside a block; where two blocks meet, the first two of the
	# new block swap if needed. Positions n-1 never move, so this never chains.
	var block := floori(day / float(n))
	var order := _block_order(block, area, sorted)
	if order[0] == _raw_order(block - 1, area, sorted)[n - 1]:
		var keep = order[0]
		order[0] = order[1]
		order[1] = keep
	return order[day - block * n]


static func _raw_order(block: int, area: String, sorted: Array) -> Array:
	return _block_order(block, area, sorted)


static func _block_order(block: int, area: String, sorted: Array) -> Array:
	return SeededRandom.new(StableHash.of("%s:%d" % [area, block])).shuffle(sorted)
