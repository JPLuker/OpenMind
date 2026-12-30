extends "res://tests/harness.gd"
## The built content: every item has a source with a license, every UN member
## can be tapped on a phone-size map, and questions never offer the answer twice.


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	_sources()
	# Plain working names on screen (Joseph, 2026-12-30), still listed as his to write.
	check(Names.game("find") == "Find it" and Names.area("maps") == "Maps", "names show plainly")
	check(Names.unwritten().size() == 13, "names.json still lists the 13 names Joseph hasn't written")
	await _map_taps()
	_words()
	_trivia_and_lessons()
	_lesson_cards_in_order()
	finish("content_test")


func _sources() -> void:
	for file in ["world.json", "words.json", "trivia.json"]:
		var d := Content.load_json(file)
		var sources: Dictionary = d.get("sources", {})
		check(not sources.is_empty(), "%s lists its sources" % file)
		for key in sources:
			check(str(sources[key].get("license", "")) != "", "%s: %s has a license" % [file, key])
		var items: Array = d.get("countries", d.get("words", d.get("questions", [])))
		check(items.size() > 0, "%s has items" % file)
		var bad := items.filter(func(i): return i.get("src", []).is_empty() or not i.src.all(func(s): return sources.has(s)))
		check(bad.is_empty(), "%s: every item names a listed source (%d don't)" % [file, bad.size()])
	var credits := Credits.load_data()
	var names: Array = credits.get("sources", []).map(func(s): return s.name)
	for file in ["world.json", "words.json", "trivia.json"]:
		for key in Content.load_json(file).sources:
			check(names.has(Content.load_json(file).sources[key].name), "credits list %s" % key)


func _map_taps() -> void:
	var map := MapView.new()
	map.size = Vector2(672, 600)
	root.add_child(map)
	await process_frame
	map.fit()
	var un: Array = Content.world().countries.filter(func(c): return c.un)
	check(un.size() >= 193, "every UN member is on the map (%d)" % un.size())
	var missed: Array = []
	for c in un:
		map.focus(c.id)
		var s := MapView.shape(c.id)
		var hit := map.hit_test(map.to_screen(s.label))
		if hit != c.id:
			missed.append("%s->%s" % [c.id, hit])
	check(missed.is_empty(), "every UN member can be tapped at its label once zoomed in (%s)" % ", ".join(missed))
	map.fit()
	check(map.hit_test(map.to_screen(MapView.project(2.3, 46.5))) == "FRA", "tapping central France at world zoom hits France")
	check(map.hit_test(map.to_screen(MapView.project(-30.0, 0.0))) == "", "the Atlantic is the sea")
	map.queue_free()


func _words() -> void:
	var words := Content.words()
	check(words.size() >= 30, "at least 30 words (%d)" % words.size())
	for w in words:
		check(w.definition != "" and w.example != "", "%s has a definition and example" % w.word)
		var blank: String = load("res://scripts/rounds/words_round.gd")._blank(w.example, w.word)
		check(blank.contains("____") and not blank.to_lower().contains(w.word.to_lower()), "%s: the blank hides the word ('%s')" % [w.word, blank])
	var seen := {}
	var start := 693 * words.size()
	for d in range(words.size()):
		seen[Content.word_for_day(start + d).id] = true
	check(seen.size() == words.size(), "no word repeats until the list runs out")
	check(Content.word_for_day(start).id == Content.word_for_day(start).id, "same day, same word")
	var script: GDScript = load("res://scripts/rounds/words_round.gd")
	for d in range(5):
		var r: Round = script.new()
		r.context = {"day": start + d, "review": {}}
		for id in r._pick_ids():
			var q: Dictionary = r._question_for(id)
			check(q.options.count(q.answer) == 1, "word question offers the answer once (%s)" % id)
			check(q.options.size() == 4, "four options (%s)" % id)
		r.free()


func _trivia_and_lessons() -> void:
	for t in Content.trivia():
		check(not t.wrong.has(t.answer), "trivia %s: wrong options differ from the answer" % t.id)
		check(str(t.source_url).begins_with("https://"), "trivia %s has a source link" % t.id)
	var lessons := Content.lessons()
	check(lessons.size() >= 3, "three lessons drafted")
	for l in lessons:
		check(not l.pre.wrong.has(l.pre.answer), "%s: guess-first question" % l.id)
		check(l.cards.size() >= 3 and l.cards.all(func(c): return str(c.url).begins_with("https://") and c.source != ""), "%s: every card has a source" % l.id)
		check(l.questions.any(func(q): return q.kind == "why"), "%s asks a why question" % l.id)
		for q in l.questions:
			check(not q.wrong.has(q.answer), "%s: question options differ" % l.id)
	var script: GDScript = load("res://scripts/rounds/lessons_round.gd")
	var r: Round = script.new()
	r.context = {"day": 20800, "review": {}}
	var ids: Array = r._pick_ids()
	check(ids[0] == "pre:" + lessons[0].id and ids[1] == "cards:" + lessons[0].id, "a lesson opens with a guess, then its cards")
	check(ids.any(func(i): return i.begins_with("trivia:")), "a trivia question follows")
	r.free()
	var review := {}
	ReviewEngine.record(review, "lq:%s:0" % lessons[0].id, true, 20800)
	check(script.next_lesson(review).id == lessons[1].id, "the next lesson follows once one is done")


## Reads a lesson through the real round: every card shows once, in order.
func _lesson_cards_in_order() -> void:
	var r: Round = load("res://scripts/rounds/lessons_round.gd").new()
	root.add_child(r)
	r.begin({"day": 20800, "review": {}, "instant": true, "seed": 1})
	var lesson: Dictionary = Content.lessons()[0]
	r.choose(r.current().answer)
	r.next_button.pressed.emit()
	var shown: Array = []
	for i in range(lesson.cards.size()):
		shown.append((r.find_child("CardText", true, false) as Label).text)
		r.next_button.pressed.emit()
		for c in r.choices.get_children():
			if c.is_queued_for_deletion():
				r.choices.remove_child(c)
	check(shown == lesson.cards.map(func(c): return c.text), "lesson cards show once each, in order")
	check(r.current().id == "lq:%s:0" % lesson.id, "questions follow the cards")
	r.queue_free()
