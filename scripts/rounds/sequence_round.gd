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
var accepting := false
var tries_left := 0
var tiles: Array[Button] = []
var status: Label


func _start() -> void:
	# First-launch level sets the start; a long workout gives a second try.
	var start: int = [3, 4, 5][clampi(int(context.get("level", 1)), 0, 2)]
	length = clampi(start + int(context.get("difficulty", 0)), 3, LONGEST)
	tries_left = 1 if float(context.get("scale", 1.0)) >= 1.5 else 0
	var resume: Dictionary = context.get("resume", {})
	if resume.has("length"):
		length = int(resume.length)
		best = int(resume.get("best", 0))
		tries_left = int(resume.get("tries_left", tries_left))
	sequence = _make_sequence()
	status = Kit.label("Watch the order, then tap it back.", "Status")
	status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(status)
	var grid := GridContainer.new()
	grid.name = "Grid"
	grid.columns = 3
	grid.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	grid.add_theme_constant_override("h_separation", 16)
	grid.add_theme_constant_override("v_separation", 16)
	add_child(grid)
	for i in range(TILES):
		var b := Button.new()
		b.name = "Tile%d" % i
		b.toggle_mode = true
		b.custom_minimum_size = Vector2(150, 150)
		b.focus_mode = Control.FOCUS_ALL
		b.pressed.connect(tap.bind(i))
		grid.add_child(b)
		tiles.append(b)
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


func _set_lit(i: int, lit: bool) -> void:
	tiles[i].set_pressed_no_signal(lit)
	tiles[i].text = "●" if lit else ""


func _play_level() -> void:
	accepting = false
	typed = 0
	for t in tiles:
		t.disabled = true
	status.text = "Watch: %d" % length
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


func tap(i: int) -> void:
	_set_lit(i, false)
	if not accepting or done:
		return
	if i == sequence[typed]:
		typed += 1
		if typed < length:
			return
		best = length
		note_answer("length%d" % length, true)
		if length >= LONGEST:
			end(best, LONGEST)
			return
		length += 1
		status.text = "Right"
		await pause(0.4)
		_play_level()
	else:
		accepting = false
		note_answer("length%d" % length, false)
		_set_lit(sequence[typed], true)
		status.text = "It was the lit tile"
		await pause(1.0)
		if tries_left > 0:
			tries_left -= 1
			progressed.emit(state())
			_set_lit(sequence[typed], false)
			_play_level()
			return
		end(best, LONGEST)
