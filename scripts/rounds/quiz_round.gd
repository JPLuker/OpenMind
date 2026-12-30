class_name QuizRound
extends Round
## A round of multiple-choice questions, shared by Words and Lessons.
## The right answer always shows straight after you answer (RESEARCH.md W4).
## Every third question asks "sure or guessing?" first; a sure answer that turns
## out wrong comes back sooner and is noted (W5, hypercorrection).
##
## Subclasses pick the round's item ids in _pick_ids() and turn one id into a
## question in _question_for(id): {id, prompt, answer, options, note, review_id}
## where review_id ("" for none) goes to the review engine. The ids are saved,
## so a resumed round asks the same questions.

var ids: Array = []
var questions: Array = []
var asked := 0
var score := 0
var prompt: Label
var choices: VBoxContainer
var feedback: Label
var next_button: Button
var banner: PanelContainer
var heading: Label
var ask_row: HBoxContainer
var picked_answer := ""
var tag_label: Label
var card_index := 0
var showing_card := false


func _start() -> void:
	var resume: Dictionary = context.get("resume", {})
	asked = int(resume.get("asked", 0))
	score = int(resume.get("score", 0))
	ids = resume.get("ids", [])
	if ids.is_empty():
		ids = _pick_ids()
	questions = []
	for id in ids:
		var q := _question_for(id)
		if not q.is_empty():
			questions.append(q)
	_before_questions()


## Override: the item ids for this round.
func _pick_ids() -> Array:
	return []


## Override: one question for an id.
func _question_for(_id: String) -> Dictionary:
	return {}


## Override to show something first (a word card, a lesson); call begin_questions() after.
func _before_questions() -> void:
	begin_questions()


func begin_questions() -> void:
	_build()
	_show_question()


## The question on top, the choices under it, and a banner at the bottom that
## says right or not quite, with the button that moves on.
func _build() -> void:
	tag_label = Kit.tag("", "QuestionTag")
	add_child(tag_label)
	prompt = Kit.strong("", "Prompt")
	prompt.add_theme_font_size_override("font_size", 38)
	add_child(prompt)
	choices = VBoxContainer.new()
	choices.name = "Choices"
	choices.add_theme_constant_override("separation", 14)
	add_child(choices)
	add_child(Kit.spacer())
	banner = PanelContainer.new()
	banner.name = "Banner"
	add_child(banner)
	var inside := VBoxContainer.new()
	inside.add_theme_constant_override("separation", 12)
	banner.add_child(inside)
	heading = Kit.label("", "FeedbackHeading")
	heading.add_theme_font_size_override("font_size", 36)
	inside.add_child(heading)
	feedback = Kit.label("", "Feedback")
	inside.add_child(feedback)
	ask_row = HBoxContainer.new()
	ask_row.name = "AskRow"
	inside.add_child(ask_row)
	next_button = Kit.primary("Next", "Next", _advance)
	inside.add_child(next_button)
	_set_banner("")


## kind: "" hides the banner; "plain" shows only the button; "good", "bad"
## and "ask" color it.
func _set_banner(kind: String) -> void:
	banner.visible = kind != ""
	banner.theme_type_variation = {"good": "GoodBanner", "bad": "BadBanner", "ask": "AskBanner"}.get(kind, "Plain")
	heading.visible = kind in ["good", "bad", "ask"]
	heading.theme_type_variation = {"good": "OnColor", "bad": "OnColor"}.get(kind, "Strong")
	feedback.visible = kind in ["good", "bad"] and feedback.text != ""
	feedback.add_theme_color_override("font_color", Color.WHITE if kind in ["good", "bad"] else Kit.INK)
	next_button.theme_type_variation = {"good": "WhiteGood", "bad": "WhiteBad"}.get(kind, "PrimaryButton")
	ask_row.visible = kind == "ask"
	if kind != "ask":
		for c in ask_row.get_children():
			ask_row.remove_child(c)
			c.queue_free()


func state() -> Dictionary:
	return {"asked": asked, "score": score, "ids": ids}


func current() -> Dictionary:
	return questions[asked] if asked < questions.size() else {}


func _clear_choices() -> void:
	for c in choices.get_children():
		choices.remove_child(c)
		c.queue_free()


func _show_question() -> void:
	showing_card = false
	feedback.text = ""
	next_button.visible = false
	_set_banner("")
	_clear_choices()
	if asked >= questions.size():
		end(score, scored_count())
		return
	var q := current()
	prompt.text = q.prompt
	tag_label.text = str(q.get("tag", "")).to_upper()
	tag_label.visible = tag_label.text != ""
	tag_label.add_theme_color_override("font_color", Kit.game_color(game).darkened(0.1) if game != "lesson" else Kit.INK)
	if q.has("cards"):
		_show_card()
		return
	# Four short answers sit in a chunky two-by-two grid; longer ones in a list.
	var short: bool = q.options.size() == 4 and q.options.all(func(o): return str(o).length() <= 16)
	var holder: Container = choices
	if short:
		var grid := GridContainer.new()
		grid.name = "ChoiceGrid"
		grid.columns = 2
		grid.add_theme_constant_override("h_separation", 16)
		grid.add_theme_constant_override("v_separation", 16)
		choices.add_child(grid)
		holder = grid
	var number := 0
	for option in q.options:
		number += 1
		if short:
			var b := Kit.button(option, "Option%d" % number, choose.bind(option))
			b.toggle_mode = true
			b.set_meta("option", option)
			b.custom_minimum_size.y = 170
			b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			b.add_theme_font_size_override("font_size", 36)
			holder.add_child(b)
		else:
			holder.add_child(_option_row(option, number))


## A long answer as a row: a lettered circle, then the words. The button sits
## behind the row's contents so the row grows with its text.
func _option_row(option: String, number: int) -> Control:
	var row := PanelContainer.new()
	row.name = "OptionRow%d" % number
	row.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	var b := Kit.button("", "Option%d" % number, choose.bind(option))
	b.toggle_mode = true
	b.set_meta("option", option)
	b.custom_minimum_size.y = 0
	b.tooltip_text = option
	row.add_child(b)
	var inside := MarginContainer.new()
	inside.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for side in [["left", 20], ["right", 24], ["top", 18], ["bottom", 24]]:
		inside.add_theme_constant_override("margin_" + side[0], side[1])
	var line := HBoxContainer.new()
	line.add_theme_constant_override("separation", 20)
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	inside.add_child(line)
	var dot := PanelContainer.new()
	dot.custom_minimum_size = Vector2(60, 60)
	dot.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dot.add_theme_stylebox_override("panel", Kit.box(Kit.game_color(game).lightened(0.85), Color.TRANSPARENT, 0, 0, 31))
	var letter := Kit.label("ABCDEFGH"[number - 1], "Letter")
	letter.autowrap_mode = TextServer.AUTOWRAP_OFF
	letter.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	letter.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	letter.theme_type_variation = "Strong"
	letter.add_theme_color_override("font_color", Kit.game_color(game).darkened(0.15) if game != "lesson" else Kit.INK)
	letter.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dot.add_child(letter)
	line.add_child(dot)
	var words := Kit.label(option, "OptionText")
	words.theme_type_variation = "Strong"
	words.mouse_filter = Control.MOUSE_FILTER_IGNORE
	line.add_child(words)
	row.add_child(inside)
	b.set_meta("dot", dot)
	b.set_meta("letter", letter)
	b.set_meta("words", words)
	return row


## Every answer button, in a list or in the grid.
func _option_buttons() -> Array:
	var out: Array = []
	for c in choices.get_children():
		if c is GridContainer:
			out.append_array(c.get_children())
		elif c is Button:
			out.append(c)
		elif c is PanelContainer and c.name.begins_with("OptionRow"):
			out.append(c.get_child(0))
	return out


## Marks a row or tile as the right answer or your wrong pick.
func _mark(b: Button, right: bool) -> void:
	b.theme_type_variation = "ChoiceRight" if right else "ChoiceWrong"
	var colour := Kit.GOOD if right else Kit.BAD
	if b.has_meta("dot"):
		(b.get_meta("dot") as PanelContainer).add_theme_stylebox_override("panel", Kit.box(colour, Color.TRANSPARENT, 0, 0, 31))
		var letter: Label = b.get_meta("letter")
		letter.text = "✓" if right else "✗"
		letter.add_theme_color_override("font_color", Color.WHITE)
		(b.get_meta("words") as Label).add_theme_color_override("font_color", Kit.GOOD_TEXT if right else Kit.BAD_TEXT)
	else:
		b.text = ("✓ " if right else "✗ ") + str(b.get_meta("option", ""))


func scored_count() -> int:
	return questions.filter(func(q): return q.get("scored", true) and not q.has("cards")).size()


## Reading cards: one at a time, each with its source, then Next.
func _show_card() -> void:
	var q := current()
	var cards: Array = q.cards
	var c: Dictionary = cards[card_index]
	choices.add_child(Kit.art([str(q.get("art", "light-bulb"))], "CardArt", 240))
	var box := Kit.card("Card")
	box[1].add_child(Kit.label(c.text, "CardText"))
	if str(c.get("source", "")) != "":
		box[1].add_child(Kit.small("Source: " + c.source, "CardSource"))
	choices.add_child(box[0])
	var dots := Kit.small("%d of %d" % [card_index + 1, cards.size()], "CardCount")
	dots.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	choices.add_child(dots)
	next_button.text = "Next" if card_index < cards.size() - 1 else str(q.get("go", "Questions"))
	next_button.visible = true
	_set_banner("plain")
	showing_card = true


func asks_confidence() -> bool:
	return asked % 3 == 2 and current().get("scored", true)


func _lock_choices() -> void:
	for b in _option_buttons():
		(b as Button).disabled = true


func choose(option: String) -> void:
	if done or next_button.visible or ask_row.visible:
		return
	picked_answer = option
	if asks_confidence():
		for b in _option_buttons():
			(b as Button).set_pressed_no_signal(b.get_meta("option", "") == option)
		_lock_choices()
		heading.text = "Sure, or a guess?"
		_set_banner("ask")
		ask_row.add_child(Kit.button("I'm sure", "Sure", _answer.bind(true)))
		ask_row.add_child(Kit.button("I'm guessing", "Guessing", _answer.bind(false)))
	else:
		_answer(false)


func _answer(sure: bool) -> void:
	var q := current()
	var right: bool = picked_answer == q.answer
	if right and q.get("scored", true):
		score += 1
	var review_id: String = q.get("review_id", "")
	if review_id != "" and context.has("review"):
		ReviewEngine.record(context.review, review_id, right, int(context.get("day", 0)), sure and not right)
	asked += 1
	# The choices stay on screen: the right one turns green with a check, a
	# wrong pick red with a cross, so color is never the only sign.
	for b in _option_buttons():
		var option: String = b.get_meta("option", "")
		(b as Button).set_pressed_no_signal(false)
		if option == q.answer:
			_mark(b, true)
		elif option == picked_answer:
			_mark(b, false)
	_lock_choices()
	var lines: Array[String] = []
	if not right:
		lines.append("The answer: " + q.answer)
		if sure:
			lines.append("This one comes back tomorrow.")
	if str(q.get("note", "")) != "":
		lines.append(q.note)
	feedback.text = "\n".join(lines)
	heading.text = "✓ Right" if right else "✗ Not quite"
	next_button.text = "Next"
	next_button.visible = true
	_set_banner("good" if right else "bad")
	note_answer(q.id, right, sure)
	if not is_mobile_test():
		next_button.grab_focus.call_deferred()


## No keyboard focus ring on a touch screen, or in tests.
func is_mobile_test() -> bool:
	return context.get("instant", false) or context.get("touch", false)


func _advance() -> void:
	var q := current()
	if showing_card and q.has("cards"):
		card_index += 1
		if card_index >= q.cards.size():
			card_index = 0
			asked += 1
			note_answer(q.id, true, false)
		_show_question()
		return
	next_button.text = "Next"
	_show_question()


## Picks `count` wrong options from `pool` that differ from `answer`.
static func distractors(answer: String, pool: Array, count: int, r: SeededRandom) -> Array:
	var others := pool.filter(func(x): return x != answer)
	var unique: Array = []
	for x in r.shuffle(others):
		if not unique.has(x):
			unique.append(x)
		if unique.size() >= count:
			break
	return unique


func fraction() -> float:
	return float(asked) / float(maxi(1, questions.size()))
