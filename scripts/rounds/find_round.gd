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
var banner: PanelContainer
var heading: Label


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
	prompt = Kit.title("", "Prompt")
	add_child(prompt)
	var frame := PanelContainer.new()
	frame.name = "MapFrame"
	frame.theme_type_variation = "MapFrame"
	frame.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	frame.size_flags_vertical = Control.SIZE_EXPAND_FILL
	add_child(frame)
	map = MapView.new()
	map.name = "Map"
	map.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	map.size_flags_vertical = Control.SIZE_EXPAND_FILL
	map.custom_minimum_size = Vector2(0, 520)
	map.tapped.connect(answer)
	frame.add_child(map)
	# The banner sits in a fixed slot under the map, so the map doesn't jump
	# when the answer shows.
	banner = PanelContainer.new()
	banner.name = "Banner"
	banner.theme_type_variation = "Plain"
	add_child(banner)
	var inside := VBoxContainer.new()
	inside.add_theme_constant_override("separation", 12)
	banner.add_child(inside)
	heading = Kit.label("", "FeedbackHeading")
	heading.add_theme_font_size_override("font_size", 36)
	inside.add_child(heading)
	feedback = Kit.label("", "Feedback")
	inside.add_child(feedback)
	next_button = Kit.primary("Next", "Next", _ask)
	inside.add_child(next_button)
	_ask()


func state() -> Dictionary:
	return {"asked": asked, "score": score, "ids": ids}


## Degrees across the first view, by how many spaced right answers you have.
const SPANS := [25.0, 45.0, 80.0]


static func view_step(review: Dictionary, id: String) -> int:
	return int(review.get(id, {}).get("step", 0))


func _ask() -> void:
	_set_banner("")
	map.marks.clear()
	map.accepting = true
	if asked >= ids.size():
		end(score, ids.size())
		return
	target = ids[asked]
	prompt.text = Content.country(target).name
	# How much help the map gives depends on how well you know this country,
	# measured by play rather than asked (docs/RESEARCH.md B10): new or missed
	# countries start close up, off centre so the middle isn't always the
	# answer; each spaced right answer widens the view, and a learned country
	# starts on the whole world. Pinch to zoom out.
	var step := view_step(context.get("review", {}), target)
	var c := Content.country(target)
	var label: Array = c.get("label", [])
	if step >= SPANS.size() or label.size() < 2:
		map.fit()
	else:
		var r := SeededRandom.new(StableHash.of("view:%s:%d" % [target, _day()]))
		map.show_around(float(label[0]), float(label[1]), SPANS[step], r)
	map.queue_redraw()


## "" shows a hint where the banner goes; "good" and "bad" color the answer.
func _set_banner(kind: String) -> void:
	banner.theme_type_variation = {"good": "GoodBanner", "bad": "BadBanner"}.get(kind, "Plain")
	heading.theme_type_variation = {"good": "GoodText", "bad": "BadText"}.get(kind, "Muted")
	feedback.visible = kind != "" and feedback.text != ""
	feedback.add_theme_color_override("font_color", {"good": Kit.GOOD_TEXT, "bad": Kit.BAD_TEXT}.get(kind, Kit.INK))
	next_button.visible = kind != ""
	next_button.theme_type_variation = {"good": "GoodButton", "bad": "BadButton"}.get(kind, "PrimaryButton")
	if kind == "":
		heading.text = "Tap it on the map. Pinch to zoom."
		heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		heading.add_theme_font_size_override("font_size", Kit.SMALL)
		feedback.text = ""
	else:
		heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		heading.add_theme_font_size_override("font_size", 36)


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
		heading.text = "✓ Right"
		feedback.text = ""
	elif hit == "":
		heading.text = "✗ Not quite"
		feedback.text = "That's the sea. %s is the green one." % name
	else:
		map.marks[hit] = "wrong"
		heading.text = "✗ Not quite"
		feedback.text = "That's %s. %s is the green one." % [Content.country(hit).name, name]
	if not right and maxf(MapView.shape(target).box.size.x, MapView.shape(target).box.size.y) * map.scale_now() < 40.0:
		map.focus(target)
	map.queue_redraw()
	_set_banner("good" if right else "bad")
	note_answer(target, right)


func fraction() -> float:
	return float(asked) / float(maxi(1, ids.size()))
