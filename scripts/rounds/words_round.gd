extends QuizRound
## Words: today's word once (definition, example, hear it), then the word comes
## back as questions through the review engine (RESEARCH.md V1 to V3).

var word: Dictionary


func _day() -> int:
	return int(context.get("day", 0))


func _pick_ids() -> Array:
	word = Content.word_for_day(_day())
	var review: Dictionary = context.get("review", {})
	var known := Content.words().map(func(w): return w.id)
	var picked: Array = []
	var cap := clampi(roundi(3 * float(context.get("scale", 1.0))), 1, 8)
	for id in ReviewEngine.due_ids(review, _day()):
		if id != word.id and known.has(id) and picked.size() < cap:
			picked.append(id)
	picked.append(word.id)
	if picked.size() < 2:
		picked.append("fill:" + word.id)
	return picked


func _question_for(id: String) -> Dictionary:
	var fill := id.begins_with("fill:")
	var wid := id.trim_prefix("fill:")
	var w := Content.word(wid)
	if w.is_empty():
		return {}
	var r := SeededRandom.new(StableHash.of("%s:%d" % [id, _day()]))
	# Review items alternate between meaning and fill-in by day (V3).
	if not fill and wid != Content.word_for_day(_day()).get("id", "") and (StableHash.of(wid) + _day()) % 2 == 0:
		fill = true
	var others := Content.words().filter(func(x): return x.id != wid)
	if fill:
		var blank := _blank(w.example, w.word)
		var same := others.filter(func(x): return x.pos == w.pos)
		if same.size() < 3:
			same = others
		var options := [w.word] + QuizRound.distractors(w.word, same.map(func(x): return x.word), 3, r)
		return {"id": id, "prompt": "Which word fits?\n\"%s\"" % blank, "answer": w.word, "options": r.shuffle(options), "note": w.definition, "review_id": wid}
	var defs := QuizRound.distractors(w.definition, others.map(func(x): return x.definition), 3, r)
	return {"id": id, "prompt": "What does \"%s\" mean?" % w.word, "answer": w.definition, "options": r.shuffle([w.definition] + defs), "note": "\"%s\"" % w.example, "review_id": wid}


static func _blank(example: String, word_text: String) -> String:
	var re := RegEx.new()
	re.compile("(?i)\\b" + word_text + "\\w*")
	return re.sub(example, "____", true)


func _before_questions() -> void:
	if asked > 0:
		begin_questions()
		return
	var card := VBoxContainer.new()
	card.name = "WordCard"
	add_child(card)
	card.add_child(Kit.small("Today's word", "CardHeading"))
	var title := Kit.title(word.word)
	title.name = "Word"
	card.add_child(title)
	card.add_child(Kit.small(word.pos, "Pos"))
	card.add_child(Kit.label(word.definition, "Definition"))
	card.add_child(Kit.label("\"%s\"" % word.example, "Example"))
	if _voice() != "":
		card.add_child(Kit.button("Hear it", "HearIt", func(): DisplayServer.tts_speak(word.word, _voice())))
	card.add_child(Kit.button("Got it", "GotIt", func():
		card.queue_free()
		begin_questions()))


static func _voice() -> String:
	if not ProjectSettings.get_setting("audio/general/text_to_speech", false):
		return ""
	var voices := DisplayServer.tts_get_voices_for_language("en")
	return voices[0] if not voices.is_empty() else ""
