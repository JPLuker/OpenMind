extends QuizRound
## Lessons: one question to guess first, the lesson's cards, then two questions
## (one "why" or "how"), then today's trivia and any lesson questions due for
## review (RESEARCH.md L1 to L5). Lessons not yet approved by Joseph show [Draft].

var lesson: Dictionary


func _day() -> int:
	return int(context.get("day", 0))


static func next_lesson(review: Dictionary) -> Dictionary:
	for l in Content.lessons():
		if not review.has("lq:%s:0" % l.id):
			return l
	return {}


func _pick_ids() -> Array:
	var review: Dictionary = context.get("review", {})
	var picked: Array = []
	lesson = next_lesson(review)
	if not lesson.is_empty():
		picked.append("pre:" + lesson.id)
		picked.append("cards:" + lesson.id)
		for i in range(lesson.questions.size()):
			picked.append("lq:%s:%d" % [lesson.id, i])
	var scale := float(context.get("scale", 1.0))
	var trivia_ids := Content.trivia().map(func(t): return "trivia:" + t.id)
	var today_trivia := Content.pick_for_day("trivia", trivia_ids, _day())
	if today_trivia != "":
		picked.append(today_trivia)
	if scale >= 1.5:
		var extra := Content.pick_for_day("trivia", trivia_ids, _day() + 1000)
		if extra != "" and not picked.has(extra):
			picked.append(extra)
	var due_limit := roundi((2 if not lesson.is_empty() else 3) * scale)
	for id in ReviewEngine.due_ids(review, _day()):
		if due_limit <= 0:
			break
		if not picked.has(id) and _question_for(id).size() > 0:
			picked.append(id)
			due_limit -= 1
	return picked


func _question_for(id: String) -> Dictionary:
	var r := SeededRandom.new(StableHash.of("%s:%d" % [id, _day()]))
	var parts := id.split(":")
	if parts[0] == "trivia":
		var t := Content.trivia_item(parts[1])
		if t.is_empty():
			return {}
		return {"id": id, "prompt": t.question, "answer": t.answer, "options": r.shuffle([t.answer] + t.wrong), "note": "%s (%s)" % [t.fact, t.source], "review_id": id, "tag": "Trivia"}
	var l := Content.lesson(parts[1])
	if l.is_empty():
		return {}
	var tag := "" if l.get("approved", false) else " [Draft]"
	match parts[0]:
		"pre":
			return {"id": id, "tag": "Take a guess", "prompt": "%s%s\n%s" % [l.title, tag, l.pre.q], "answer": l.pre.answer, "options": r.shuffle([l.pre.answer] + l.pre.wrong), "note": "The lesson explains it.", "review_id": "", "scored": false}
		"cards":
			return {"id": id, "prompt": l.title + tag, "cards": l.cards, "review_id": "", "tag": "Lesson", "art": str(l.get("art", "light-bulb"))}
		"lq":
			var q: Dictionary = l.questions[int(parts[2])]
			return {"id": id, "prompt": q.q, "answer": q.answer, "options": r.shuffle([q.answer] + q.wrong), "note": "From \"%s\"" % l.title, "review_id": id, "tag": "Question"}
	return {}
