extends Round
## Maps, Find it: a country's name shows; tap it on the world map. Missed
## countries come back through the review engine (RESEARCH.md M1 to M3).
## New countries start with the best-known (Natural Earth label rank 2) and
## the pool widens as you learn them.

const QUESTIONS := 5

var ids: Array = []
var asked := 0
var score := 0
var target := ""
var map: MapView
var prompt: Label
var feedback: Label
var next_button: Button


func _day() -> int:
	return int(context.get("day", 0))


## Level (first-launch "How much do you know already?") sets where the pool
## starts and how fast it widens.
static func pool_for(review: Dictionary, level: int = 1) -> Array:
	var un: Array = Content.world().countries.filter(func(c): return c.un)
	var learned := un.filter(func(c): return ReviewEngine.is_learned(review, c.id)).size()
	var base: int = [2, 2, 4][clampi(level, 0, 2)]
	var step: int = [16, 12, 12][clampi(level, 0, 2)]
	var limit := mini(base + learned / step, 6)
	return un.filter(func(c): return int(c.rank) <= limit).map(func(c): return c.id)


func _start() -> void:
	var resume: Dictionary = context.get("resume", {})
	asked = int(resume.get("asked", 0))
	score = int(resume.get("score", 0))
	ids = resume.get("ids", [])
	var review: Dictionary = context.get("review", {})
	if ids.is_empty():
		var count := maxi(2, roundi(QUESTIONS * float(context.get("scale", 1.0))))
		ids = ReviewEngine.pick_round(review, pool_for(review, int(context.get("level", 1))), _day(), count, rng())
	prompt = Kit.label("", "Prompt")
	prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(prompt)
	map = MapView.new()
	map.name = "Map"
	map.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	map.size_flags_vertical = Control.SIZE_EXPAND_FILL
	map.custom_minimum_size = Vector2(0, 560)
	map.tapped.connect(answer)
	add_child(map)
	feedback = Kit.label("", "Feedback")
	add_child(feedback)
	next_button = Kit.button("Next", "Next", _ask)
	next_button.visible = false
	add_child(next_button)
	_ask()


func state() -> Dictionary:
	return {"asked": asked, "score": score, "ids": ids}


func _ask() -> void:
	next_button.visible = false
	feedback.text = ""
	map.marks.clear()
	map.accepting = true
	if asked >= ids.size():
		end(score, ids.size())
		return
	target = ids[asked]
	prompt.text = "Tap: " + Content.country(target).name
	map.queue_redraw()


func answer(hit: String) -> void:
	if done or not map.accepting:
		return
	map.accepting = false
	var right := hit == target
	if right:
		score += 1
	if context.has("review"):
		ReviewEngine.record(context.review, target, right, _day())
	asked += 1
	var name: String = Content.country(target).name
	map.marks[target] = "target"
	if right:
		feedback.text = "Right: " + name
	elif hit == "":
		feedback.text = "That's the sea. %s is marked." % name
	else:
		map.marks[hit] = "wrong"
		feedback.text = "That's %s. %s is marked." % [Content.country(hit).name, name]
	if not right and maxf(MapView.shape(target).box.size.x, MapView.shape(target).box.size.y) * map.scale_now() < 40.0:
		map.focus(target)
	map.queue_redraw()
	note_answer(target, right)
	next_button.visible = true
