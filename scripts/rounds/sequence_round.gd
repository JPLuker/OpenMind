extends Round
## Memory: tiles light up in order, then you repeat the order.
## Starts near four (RESEARCH.md F2, Cowan 2001) and grows by one each time you
## get it right. A wrong tap ends the round. Score: the longest order repeated.

const TILES := 9
const LONGEST := 9

var sequence: Array[int] = []
var length := 3
var typed := 0
var best := 0
var first_length := 3
var accepting := false
var tries_left := 0
var tiles: Array[Button] = []
var status: Label
var hint: Label


func _start() -> void:
	# Starts one below your last best (WorkoutSession.sequence_start); a long
	# workout gives a second try.
	var start: int = int(context.get("start", 4))
	length = clampi(start + int(context.get("difficulty", 0)), 3, LONGEST)
	first_length = length
	tries_left = 1 if float(context.get("scale", 1.0)) >= 1.5 else 0
	var resume: Dictionary = context.get("resume", {})
	if resume.has("length"):
		length = int(resume.length)
		best = int(resume.get("best", 0))
		tries_left = int(resume.get("tries_left", tries_left))
	sequence = _make_sequence()
	status = Kit.title("Watch", "Status")
	add_child(status)
	hint = Kit.small("Watch the order, then tap it back", "Hint")
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(hint)
	add_child(Kit.spacer())
	var grid := GridContainer.new()
	grid.name = "Grid"
	grid.columns = 3
	grid.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	grid.add_theme_constant_override("h_separation", 18)
	grid.add_theme_constant_override("v_separation", 18)
	add_child(grid)
	for i in range(TILES):
		var b := Button.new()
		b.name = "Tile%d" % i
		b.custom_minimum_size = Vector2(188, 188)
		b.focus_mode = Control.FOCUS_ALL
		b.theme_type_variation = "Tile"
		b.pressed.connect(tap.bind(i))
		grid.add_child(b)
		tiles.append(b)
	add_child(Kit.spacer())
	_play_level()


func _make_sequence() -> Array[int]:
	var r := rng()
	var out: Array[int] = []
	var previous := -1
	for i in range(LONGEST):
		var v := r.below(TILES)
		while v == previous:
			v = r.below(TILES)
		out.append(v)
		previous = v
	return out


func state() -> Dictionary:
	return {"length": length, "best": best, "tries_left": tries_left}


## A lit tile turns yellow and shows a dot, so it never relies on color alone.
func _set_lit(i: int, lit: bool) -> void:
	tiles[i].theme_type_variation = "TileLit" if lit else "Tile"
	tiles[i].text = "●" if lit else ""


func _set_wrong(i: int) -> void:
	tiles[i].theme_type_variation = "TileWrong"
	tiles[i].text = "✗"


## A quick flash on a right tap, without holding up the round.
func _flash(i: int) -> void:
	_set_lit(i, true)
	if context.get("instant", false) or not is_inside_tree():
		_set_lit(i, false)
		return
	get_tree().create_timer(0.18).timeout.connect(func():
		if is_instance_valid(self) and accepting:
			_set_lit(i, false))


func _play_level() -> void:
	accepting = false
	typed = 0
	for i in range(TILES):
		tiles[i].disabled = true
		_set_lit(i, false)
	status.text = "Watch"
	hint.text = "%d tiles" % length
	await pause(0.6)
	for i in range(length):
		_set_lit(sequence[i], true)
		await pause(0.6)
		_set_lit(sequence[i], false)
		await pause(0.25)
	if done:
		return
	for t in tiles:
		t.disabled = false
	accepting = true
	status.text = "Your turn"
	hint.text = "Tap them in the same order"


func tap(i: int) -> void:
	if not accepting or done:
		return
	if i == sequence[typed]:
		_flash(i)
		typed += 1
		if typed < length:
			return
		best = length
		note_answer("length%d" % length, true)
		if length >= LONGEST:
			end(best, LONGEST)
			return
		length += 1
		accepting = false
		status.text = "✓ Right"
		hint.text = "Next: %d tiles" % length
		await pause(0.4)
		_play_level()
	else:
		accepting = false
		note_answer("length%d" % length, false)
		_set_wrong(i)
		_set_lit(sequence[typed], true)
		status.text = "✗ Not quite"
		hint.text = "It was the yellow tile with the dot"
		await pause(1.0)
		if tries_left > 0:
			tries_left -= 1
			progressed.emit(state())
			_play_level()
			return
		end(best, LONGEST)


## How far through the round, for the top bar.
func fraction() -> float:
	return clampf(float(length - first_length) / float(LONGEST - first_length + 1), 0.0, 1.0)
