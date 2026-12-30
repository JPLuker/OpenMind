extends QuizRound
## Memory: quick sums, answered from four. A warm-up like Sequence (F1): it
## makes you quicker at sums and claims nothing more. No clock on screen
## (PHILOSOPHY.md: calm, no pressure). Gets one step harder for each round
## you got 80% or more (WorkoutSession.start_for).

const QUESTIONS := 8


func _pick_ids() -> Array:
	var count := maxi(4, roundi(QUESTIONS * float(context.get("scale", 1.0))))
	var level := clampi(int(context.get("start", 0)), 0, 3)
	var r := rng()
	var out: Array = []
	for n in range(count):
		out.append(_make(level, r))
	return out


## One sum as an id: "a+b", "a-b" or "axb".
static func _make(level: int, r: SeededRandom) -> String:
	var kinds: Array = ["+", "-"] if level < 2 else ["+", "-", "x"]
	var op: String = kinds[r.below(kinds.size())]
	var top: int = [10, 20, 50, 100][level]
	if op == "x":
		var most: int = [5, 5, 5, 9][level]
		return "%dx%d" % [2 + r.below(most - 1), 2 + r.below(most - 1)]
	var a := 1 + r.below(top - 1)
	var b := 1 + r.below(top - 1)
	if op == "-" and b > a:
		var keep := a
		a = b
		b = keep
	return "%d%s%d" % [a, op, b]


static func value_of(id: String) -> int:
	for op in ["+", "-", "x"]:
		if id.contains(op):
			var a := int(id.get_slice(op, 0))
			var b := int(id.get_slice(op, 1))
			match op:
				"+":
					return a + b
				"-":
					return a - b
				"x":
					return a * b
	return 0


func _question_for(id: String) -> Dictionary:
	var answer := value_of(id)
	var r := SeededRandom.new(StableHash.of(id + str(context.get("seed", 1)) + str(ids.find(id))))
	var near: Array = []
	for d in r.shuffle([1, -1, 2, -2, 10, -10, 3]):
		if near.size() < 3 and answer + d >= 0 and (absi(d) < 10 or answer >= 20) and not near.has(str(answer + d)):
			near.append(str(answer + d))
	var shown := id.replace("x", " × ").replace("+", " + ").replace("-", " − ")
	return {"id": id, "prompt": "%s = ?" % shown, "answer": str(answer), "options": r.shuffle([str(answer)] + near), "note": "", "review_id": ""}


func asks_confidence() -> bool:
	return false
