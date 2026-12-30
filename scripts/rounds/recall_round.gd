extends Round
## Memory: Recall. A short list of words from the Words area shows; when you're
## ready it hides, and you tap the words back in order from a mix of those and
## others. Starts at four (RESEARCH.md F2, Cowan 2001); one more after a
## perfect list, one fewer after a miss (WorkoutSession.start_for). A warm-up
## like Sequence (F1): it claims nothing beyond the game.

var list: Array = []
var choices_shown: Array = []
var typed := 0
var phase := "study"
var accepting := false
var status: Label
var hint: Label
var body: VBoxContainer
var buttons: Dictionary = {}
var banner: PanelContainer
var heading: Label
var feedback: Label
var next_button: Button


func _start() -> void:
	var resume: Dictionary = context.get("resume", {})
	list = resume.get("list", [])
	var r := rng()
	var words: Array = Content.words().map(func(w): return str(w.word))
	if list.is_empty():
		var length := clampi(int(context.get("start", 4)), 3, 8)
		list = r.shuffle(words.duplicate()).slice(0, length)
	var others: Array = r.shuffle(words.filter(func(w): return not list.has(w)))
	choices_shown = r.shuffle(list + others.slice(0, list.size()))
	status = Kit.title("", "Status")
	add_child(status)
	hint = Kit.small("", "Hint")
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(hint)
	body = VBoxContainer.new()
	body.name = "Body"
	body.add_theme_constant_override("separation", 14)
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	add_child(body)
	banner = PanelContainer.new()
	banner.name = "Banner"
	add_child(banner)
	var inside := VBoxContainer.new()
	inside.add_theme_constant_override("separation", 12)
	banner.add_child(inside)
	heading = Kit.label("", "FeedbackHeading")
	heading.theme_type_variation = "OnColor"
	heading.add_theme_font_size_override("font_size", 36)
	inside.add_child(heading)
	feedback = Kit.label("", "Feedback")
	feedback.add_theme_color_override("font_color", Color.WHITE)
	inside.add_child(feedback)
	next_button = Kit.primary("Next", "Next", func(): end(typed, list.size()))
	inside.add_child(next_button)
	banner.visible = false
	next_button.visible = false
	_study()


func state() -> Dictionary:
	return {"list": list}


func fraction() -> float:
	if phase == "study":
		return 0.0
	return 0.5 + 0.5 * float(typed) / float(maxi(1, list.size()))


func _clear() -> void:
	for c in body.get_children():
		body.remove_child(c)
		c.queue_free()
	buttons.clear()


func _study() -> void:
	phase = "study"
	_clear()
	status.text = "Remember these"
	hint.text = "%d words, in this order" % list.size()
	for i in range(list.size()):
		var c := Kit.card("Word%d" % i)
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 20)
		var n := Kit.strong(str(i + 1), "Number")
		n.autowrap_mode = TextServer.AUTOWRAP_OFF
		n.add_theme_color_override("font_color", Kit.game_color(game))
		row.add_child(n)
		var w := Kit.strong(list[i], "Text")
		w.add_theme_font_size_override("font_size", 36)
		row.add_child(w)
		c[1].add_child(row)
		body.add_child(c[0])
	body.add_child(Kit.spacer())
	body.add_child(Kit.primary("Ready", "Ready", _recall))


func _recall() -> void:
	phase = "recall"
	_clear()
	status.text = "Tap them in order"
	hint.text = "1 of %d" % list.size()
	var grid := GridContainer.new()
	grid.name = "ChoiceGrid"
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 14)
	grid.add_theme_constant_override("v_separation", 14)
	body.add_child(grid)
	for w in choices_shown:
		var b := Kit.button(w, "Choice_" + w, tap.bind(w))
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.custom_minimum_size.y = 108
		grid.add_child(b)
		buttons[w] = b
	accepting = true
	progressed.emit(state())


func tap(word: String) -> void:
	if not accepting or done:
		return
	var b: Button = buttons.get(word)
	if word == list[typed]:
		typed += 1
		b.theme_type_variation = "ChoiceRight"
		b.text = "%d  %s" % [typed, word]
		b.disabled = true
		hint.text = "%d of %d" % [mini(typed + 1, list.size()), list.size()]
		if typed >= list.size():
			_finish(true)
	else:
		b.theme_type_variation = "ChoiceWrong"
		b.text = "✗  " + word
		_finish(false)


func _finish(all_right: bool) -> void:
	accepting = false
	phase = "done"
	note_answer("recall", all_right)
	banner.theme_type_variation = "GoodBanner" if all_right else "BadBanner"
	heading.text = "✓ All %d in order" % list.size() if all_right else "✗ Not quite"
	feedback.text = "" if all_right else "The order was: " + ", ".join(list)
	feedback.visible = feedback.text != ""
	next_button.theme_type_variation = "WhiteGood" if all_right else "WhiteBad"
	banner.visible = true
	next_button.visible = true
	for w in buttons:
		(buttons[w] as Button).disabled = true


## One step of play, for the tests: read the list, tap a word, or move on.
func auto_step(right: bool) -> void:
	match phase:
		"study":
			_recall()
		"recall":
			tap(list[typed] if right else choices_shown.filter(func(w): return not list.has(w))[0])
		_:
			next_button.pressed.emit()
