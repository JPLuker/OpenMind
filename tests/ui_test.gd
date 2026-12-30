extends "res://tests/harness.gd"
## Drives the real app through its controls at phone and desktop sizes,
## and checks the readability floors (DESIGN.md A8) on every screen it visits.

const SAVE := "user://ui_test_save.json"

var app: Control


func _initialize() -> void:
	_run.call_deferred()


func frames(count: int = 3) -> void:
	for i in range(count):
		await process_frame


func stat(which: String) -> String:
	var card := node("Stat_" + which)
	var value := card.find_child("Value", true, false) as Label if card != null else null
	return value.text if value != null else "missing"


func node(node_name: String) -> Node:
	return app.screen.find_child(node_name, true, false)


func press(node_name: String) -> void:
	var b := node(node_name) as BaseButton
	check(b != null, "'%s' exists on %s" % [node_name, app.screen_name])
	if b == null:
		return
	check(b.is_visible_in_tree() and not b.disabled, "'%s' is visible and enabled" % node_name)
	if b is CheckButton:
		b.button_pressed = not b.button_pressed
	else:
		b.pressed.emit()
	await frames()


func controls(from: Node, out: Array) -> Array:
	for child in from.get_children():
		if child is Control and (child as Control).visible:
			out.append(child)
		controls(child, out)
	return out


func lint(where: String) -> void:
	var view := root.get_visible_rect().size
	for c in controls(app.screen, []):
		var rect: Rect2 = (c as Control).get_global_rect()
		if c is Button and (c as Button).text != "":
			var b := c as Button
			var font := b.get_theme_font("font")
			var fs := b.get_theme_font_size("font_size")
			var lines := font.get_multiline_string_size(b.text, HORIZONTAL_ALIGNMENT_LEFT, rect.size.x - 16.0, fs, -1, TextServer.BREAK_MANDATORY | TextServer.BREAK_WORD_BOUND)
			check(rect.size.y + 0.5 >= lines.y and lines.x <= rect.size.x, "%s: '%s' fits its text" % [where, b.text.left(24)])
		if c is BaseButton:
			check(rect.size.y >= 87.5, "%s: '%s' is at least 88 tall (%.0f)" % [where, c.name, rect.size.y])
			check(rect.position.x >= -0.5 and rect.end.x <= view.x + 0.5, "%s: '%s' is inside the screen" % [where, c.name])
		if c is Label and (c as Label).text.length() > 2 and (c as Label).autowrap_mode != TextServer.AUTOWRAP_OFF:
			check(rect.size.x >= 120.0, "%s: label '%s' isn't squeezed (%.0f wide)" % [where, (c as Label).text.left(20), rect.size.x])
			check((c as Label).get_theme_font_size("font_size") >= 24, "%s: label '%s' is readable" % [where, (c as Label).text.left(20)])


func start(size: Vector2i, mobile: bool) -> void:
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))
	root.size = size
	app = load("res://scenes/main.tscn").instantiate()
	app.save_path = SAVE
	app.force_mobile = mobile
	app.today_override = Day.from_date(2026, 12, 29)
	root.add_child(app)
	await frames()
	check(app.screen_name == "first launch", "a fresh install opens on the first-launch questions")
	await press("SkipAll")


func _run() -> void:
	for setup in [[Vector2i(720, 1280), true, "phone"], [Vector2i(1280, 720), false, "desktop"]]:
		await start(setup[0], setup[1])
		var where: String = setup[2]
		check(app.screen_name == "menu", "%s: opens on the menu" % where)
		var version_label := app.find_child("Version", true, false) as Label
		check(version_label != null and version_label.text == "v" + Main.read_version(), "%s: version shows in the corner" % where)
		lint(where + " menu")
		for button in ["Daily", "Practice", "Progress", "Settings"]:
			await press(button)
			check(app.screen_name != "menu", "%s: %s opens a screen" % [where, button])
			lint("%s %s" % [where, button])
			if button == "Settings":
				await press("BuildTests")
				check(app.screen_name == "build tests", "%s: build tests open" % where)
				lint(where + " build tests")
				await press("Back")
				await press("Credits")
				lint(where + " credits")
				await press("Back")
			app.go_back()
			await frames()
			check(app.screen_name == "menu", "%s: back returns to the menu from %s" % [where, button])
		# Every game, as Practice shows it.
		for game in Catalog.GAMES:
			app.start_practice(game)
			await frames()
			lint("%s practice %s" % [where, game])
			var card := app.screen.find_child("GotIt", true, false) as Button
			if card != null:
				card.pressed.emit()
				await frames()
				lint("%s practice %s questions" % [where, game])
			app.show_menu()
			await frames()
		# Settings persist across a restart.
		await press("Settings")
		await press("Sound")
		check(app.store.data.settings.sound == false, "%s: sound turns off" % where)
		app.queue_free()
		await frames()
		app = load("res://scenes/main.tscn").instantiate()
		app.save_path = SAVE
		root.add_child(app)
		await frames()
		check(app.store.data.settings.sound == false, "%s: sound stays off after a restart" % where)
		app.queue_free()
		await frames()
	await _progress()
	await _first_launch()
	await _info()
	_store()
	_build_tests()
	finish("ui_test")


## 60 days of saved results; every number on the Progress screen is checked
## against a count worked out here, separately from the app's own code.
func _progress() -> void:
	await start(Vector2i(720, 1280), true)
	var today := Day.from_date(2026, 12, 29)
	var first := today - 59
	var skipped := [10, 25]
	var repaired_i := 40
	var d: Dictionary = app.store.data
	d.done = []
	d.repaired = [first + repaired_i]
	d.results = []
	for i in range(60):
		if i in skipped or i == repaired_i:
			continue
		d.done.append(first + i)
		d.results.append({"day": first + i, "kind": "daily", "area": "memory", "game": "sequence", "score": i % 10, "max": 10})
		d.results.append({"day": first + i, "kind": "daily", "area": "maps", "game": "find", "score": 5, "max": 5})
		d.results.append({"day": first + i, "kind": "daily", "area": "lessons", "game": "lesson", "score": 3, "max": 4})
	d.results.append({"day": today, "kind": "practice", "area": "memory", "game": "sequence", "score": 0, "max": 10})
	d.bests = {"sequence": 9, "find": 5}
	# Worked out by hand: days 26..59 run unbroken (40 repaired), 25 was missed.
	var memory_total := 0.0
	var memory_rounds := 0
	for i in range(30, 60):
		if i != repaired_i:
			memory_total += (i % 10) / 10.0
			memory_rounds += 1
	check(memory_rounds == 29, "progress fixture: 29 memory rounds in the last 30 days")
	await press("Progress")
	var totals := "%s %s %s" % [stat("Streak"), stat("Best"), stat("Days")]
	check(totals == "34 34 57", "progress: streak, best and days read 34, 34, 57 (%s)" % totals)
	var trend := (node("Trend_memory") as Node).find_child("TrendText", true, false) as Label
	var want := "%s: %d%% over 29 rounds" % [Names.area("memory"), roundi(memory_total / memory_rounds * 100.0)]
	check(trend.text == want, "progress: memory trend '%s' is '%s'" % [trend.text, want])
	var bar := (node("Trend_memory") as Node).find_child("TrendBar", true, false) as ProgressBar
	check(absf(bar.value - memory_total / memory_rounds * 100.0) < 0.01, "progress: memory bar matches the trend")
	trend = (node("Trend_maps") as Node).find_child("TrendText", true, false) as Label
	check(trend.text == "%s: 100%% over 29 rounds" % Names.area("maps"), "progress: maps trend reads 100%% (%s)" % trend.text)
	trend = (node("Trend_lessons") as Node).find_child("TrendText", true, false) as Label
	check(trend.text == "%s: 75%% over 29 rounds" % Names.area("lessons"), "progress: lessons trend reads 75%% (%s)" % trend.text)
	trend = (node("Trend_words") as Node).find_child("TrendText", true, false) as Label
	check(trend.text == "%s: no rounds yet" % Names.area("words"), "progress: words with no rounds says so")
	check((node("Best_sequence") as Label).text == "%s: 9" % Names.game("sequence"), "progress: sequence best shows 9")
	check((node("Best_find") as Label).text == "%s: 5" % Names.game("find"), "progress: find best shows 5")
	check((node("MonthName") as Label).text == "December 2026", "progress: calendar opens on this month")
	check((node("Day29") as Label).text == "29 ✓", "progress: today shows trained")
	check((node("Day10") as Label).text == "10 ○", "progress: the repaired day shows as repaired")
	check(node("Later") == null, "progress: no later month past this one")
	lint("phone progress")
	await press("Earlier")
	check((node("MonthName") as Label).text == "November 2026", "progress: Earlier shows November")
	check((node("Day25") as Label).text == "25", "progress: the missed day shows no mark")
	check((node("Day26") as Label).text == "26 ✓", "progress: the day after shows trained")
	await press("Later")
	check((node("MonthName") as Label).text == "December 2026", "progress: Later comes back to December")
	await press("Back")
	check(app.screen_name == "menu", "progress: back to the menu")
	app.queue_free()
	await frames()


func _store() -> void:
	var path := "user://store_test.json"
	var s := Store.new(path)
	s.data.done = [10, 11]
	s.data.settings.sound = false
	check(s.save(), "save writes")
	var t := Store.new(path)
	t.load_or_blank()
	check(t.data.done == [10, 11] and typeof(t.data.done[0]) == TYPE_INT, "save reads back with whole days")
	check(t.data.settings.sound == false, "settings read back")
	var exported := t.export_text()
	var u := Store.new("user://store_test_2.json")
	check(u.import_text(exported) and u.data.done == [10, 11], "export and import round trip")
	check(not u.import_text("not a save"), "garbage is refused")
	check(u.data.done == [10, 11], "a refused import changes nothing")
	check(Store.parse('{"format": 99}') == null, "unknown format is refused")
	var partial = Store.parse('{"format": 1, "done": [3]}')
	check(partial is Dictionary and partial.settings.has("sound"), "missing fields are filled in")


func _build_tests() -> void:
	var list := BuildTests.load_list()
	check(list.get("version", "") == Main.read_version(), "test list is for this version (%s)" % list.get("version", ""))
	var count: int = list.get("checks", []).size()
	check(count > 0 and count <= BuildTests.LIMIT, "test list has 1 to 15 checks (%d)" % count)
	var url := BuildTests.issue_url("https://github.com/JPLuker/OpenMind/issues/new", "0.1.0", "Android")
	check(url.begins_with("https://github.com/JPLuker/OpenMind/issues/new?title=") and url.contains("Android"), "report link")


## The first-launch questions: skipping gives the defaults, and each answer
## changes what it says it will (ROADMAP.md 1b).
func _first_launch() -> void:
	await start(Vector2i(720, 1280), true)
	var p: Dictionary = app.store.data.profile
	check(p.set and p.areas.is_empty() and int(p.minutes) == 5 and int(p.level) == 1, "skip all keeps the defaults")
	check(Profile.scale(p, "maps", "daily") == 1.0 and Profile.scale(p, "memory", "daily") == 1.0, "defaults: every round full length")
	app.queue_free()
	await frames()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))
	app = load("res://scenes/main.tscn").instantiate()
	app.save_path = SAVE
	app.force_mobile = true
	app.today_override = Day.from_date(2026, 12, 29)
	root.add_child(app)
	await frames()
	lint("phone first launch")
	await press("Want_maps")
	check((node("Want_maps") as Button).button_pressed, "a picked area shows as picked")
	await press("Want_words")
	await press("Want_words")
	check(not (node("Want_words") as Button).button_pressed, "tapping again unpicks it")
	await press("Next")
	lint("phone first launch minutes")
	await press("Minutes10")
	check((node("Minutes10") as Button).button_pressed, "a picked length shows as picked")
	await press("Next")
	check(app.screen_name == "menu", "the last answer lands on the menu")
	p = app.store.data.profile
	check(p.areas == ["maps"] and int(p.minutes) == 10, "answers are saved (%s)" % str(p))
	check(Profile.level({"level": 2}) == 1, "an old level answer is ignored (no level question)")
	check(Profile.scale(p, "maps", "daily") == 2.0, "a picked area gets the full long round")
	check(Profile.scale(p, "memory", "daily") == 1.0, "an unpicked area gets half")
	check(Profile.scale(p, "memory", "practice") == 1.0, "practice is always a standard round")
	# Rounds follow the answers.
	app.instant_rounds = false
	app.show_workout()
	await frames()
	check(app.screen_name == "intro" and node("IntroName") != null, "a workout game opens with its own intro screen")
	lint("phone intro")
	await press("Start")
	check(app.screen_name == "round", "Start on the intro opens the game")
	app.instant_rounds = true
	app.show_menu()
	app.show_workout()
	await frames()
	var r: Node = app.screen.find_child("Round", true, false)
	check(Catalog.area_of(r.game) == "memory", "the workout opens with a memory game (%s)" % r.game)
	app.start_practice("sequence")
	await frames()
	r = app.screen.find_child("Round", true, false)
	check(r.game == "sequence" and r.length == 4 and r.tries_left == 0, "Sequence starts at 4 the first time, with one try")
	app.show_menu()
	app.show_workout()
	await frames()
	r = app.screen.find_child("Round", true, false)
	check(WorkoutSession.sequence_start([{"game": "sequence", "score": 7}, {"game": "find", "score": 3}]) == 6, "Sequence starts one below your last best")
	check(WorkoutSession.sequence_start([{"game": "sequence", "score": 2}]) == 3, "never below 3")
	var long_seq: Node = Catalog.make_round("sequence")
	root.add_child(long_seq)
	long_seq.begin({"scale": 2.0, "start": 3, "instant": true, "seed": 3})
	await frames()
	check(long_seq.length == 3 and long_seq.tries_left == 1, "a full long round of Sequence gives a second try; the start comes from context")
	long_seq.queue_free()
	app.session.index = 1
	app.play()
	await frames()
	r = app.screen.find_child("Round", true, false)
	check(Catalog.area_of(r.game) == "maps" and r.ids.size() == 10, "a long workout asks 10 places in a picked area (%d)" % r.ids.size())
	# The five games added in 0.4.20.
	check(find_script_pool("flag").all(func(i): return String(i).begins_with("flag:")), "Whose flag keeps its own review items")
	check(find_script_pool("capital").all(func(i): return Content.country(String(i).get_slice(":", 1)).capital != Content.country(String(i).get_slice(":", 1)).name), "Capitals skips capitals named like their country")
	for c in Content.world().countries.filter(func(x): return x.un):
		if not ResourceLoader.exists("res://data/flags/%s.svg" % String(c.iso2).to_lower()):
			check(false, "%s has a flag" % c.name)
	check(WorkoutSession.start_for("recall", []) == 4 and WorkoutSession.start_for("recall", [{"game": "recall", "score": 5, "max": 5}]) == 6 and WorkoutSession.start_for("recall", [{"game": "recall", "score": 2, "max": 5}]) == 4, "Recall grows after a perfect list and shrinks after a miss")
	check(WorkoutSession.start_for("palace", [{"game": "palace", "score": 4, "max": 4}]) == 5, "Memory palace adds a place after a perfect walk")
	check(WorkoutSession.start_for("math", [{"game": "math", "score": 8, "max": 8}, {"game": "math", "score": 3, "max": 8}]) == 1, "Quick math steps up for each round at 80% or more")
	var math_script: GDScript = load("res://scripts/rounds/math_round.gd")
	check(math_script.value_of("7+5") == 12 and math_script.value_of("9-4") == 5 and math_script.value_of("6x7") == 42, "Quick math works out its sums")
	var palace: Node = Catalog.make_round("palace")
	root.add_child(palace)
	palace.begin({"start": 4, "instant": true, "seed": 5})
	await frames()
	check(palace.questions.size() == 5 and palace.questions[0].cards.size() == 4, "a four-place walk: four cards, then four questions")
	check(palace.questions.slice(1).all(func(q): return q.options.has(q.answer) and q.options.size() == 4), "each walk-back question has the right thing among four")
	palace.queue_free()
	var find_script: GDScript = load("res://scripts/rounds/find_round.gd")
	check(find_script.pool_for({}, 2).size() > find_script.pool_for({}, 1).size(), "level 'A lot' starts with more countries")
	check(find_script.view_step({}, "FRA") == 0, "a new country starts close up")
	check(find_script.view_step({"FRA": {"step": 3}}, "FRA") >= find_script.SPANS.size(), "a learned country starts on the whole world")
	app.show_menu()
	await frames()
	await press("Practice")
	var first_row: Node = app.screen.find_child("Column", true, false).get_children().filter(func(c): return c.name.begins_with("Row_"))[0]
	check(Catalog.area_of(str(first_row.name).trim_prefix("Row_")) == "maps", "Free play lists picked areas first")
	app.show_menu()
	await frames()
	await press("Settings")
	await press("FirstLaunch")
	check(app.screen_name == "first launch" and (node("Want_maps") as Button).button_pressed, "Settings reruns the questions with your answers")
	await press("SkipAll")
	check(app.store.data.profile.areas == ["maps"], "skipping a rerun keeps your answers")
	app.queue_free()
	await frames()


## The About button on every game: honest text and its sources.
func _info() -> void:
	await start(Vector2i(720, 1280), true)
	var banned := ["improve your memory", "improves memory", "brain health", "prevent", "smarter", "sharper", "boost", "doomscroll"]
	var data := Content.load_json("info.json")
	check(String(data.sources_url).begins_with("https://github.com/"), "the sources link goes to GitHub only (README network table)")
	for game in Catalog.GAMES:
		var entry: Dictionary = data.games.get(game, {})
		check(entry.get("helps", "") != "" and entry.get("sources", []).size() >= 2, "%s has info and at least two sources" % game)
		for word in banned:
			check(not String(entry.get("helps", "")).to_lower().contains(word), "%s's info makes no '%s' claim" % [game, word])
	await press("Practice")
	await press("Info_find")
	var overlay := app.find_child("InfoOverlay", true, false)
	check(overlay != null, "About opens the info panel")
	if overlay != null:
		var src := overlay.find_child("Source1", true, false) as Label
		check(src != null and src.text.contains("2013"), "the panel lists its sources")
		(overlay.find_child("Close", true, false) as Button).pressed.emit()
		await frames()
	check(app.find_child("InfoOverlay", true, false) == null and app.screen_name == "practice", "Close returns to Practice")
	app.instant_rounds = true
	app.start_practice("sequence")
	await frames()
	await press("Info")
	check(app.find_child("InfoOverlay", true, false) != null, "About works during a round")
	app.go_back()
	await frames()
	check(app.find_child("InfoOverlay", true, false) == null and app.screen_name == "round", "back closes the panel and keeps the round")
	app.queue_free()
	await frames()


func find_script_pool(kind: String) -> Array:
	return load("res://scripts/rounds/find_round.gd").pool_for({}, 1, kind)
