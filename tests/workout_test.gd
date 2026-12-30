extends "res://tests/harness.gd"
## Plays real workouts through the real controls: a full day, a restart
## mid-round, a missed day and its repair, and every game in Practice.

const SAVE := "user://workout_test_save.json"
const DAY1 := 20800

var app: Control


func _initialize() -> void:
	_run.call_deferred()


func frames(count: int = 3) -> void:
	for i in range(count):
		await process_frame


func open(day: int, fresh: bool = false) -> void:
	if fresh:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))
	if app != null:
		app.queue_free()
		await frames()
	root.size = Vector2i(720, 1280)
	app = load("res://scenes/main.tscn").instantiate()
	app.save_path = SAVE
	app.force_mobile = true
	app.instant_rounds = true
	app.today_override = day
	root.add_child(app)
	await frames()
	if app.screen_name == "first launch":
		app._finish_first_launch(true)
		await frames()


func find(node_name: String) -> Node:
	return app.screen.find_child(node_name, true, false)


func press(node_name: String) -> bool:
	var b := find(node_name) as BaseButton
	if b == null:
		check(false, "'%s' exists on %s" % [node_name, app.screen_name])
		return false
	b.pressed.emit()
	await frames()
	return true


## Plays the round on screen. Sequence: repeats `reach` levels then misses.
## Other rounds: answers the first `right` questions correctly, the rest wrong.
func play_round(reach: int = 2, right: int = 99) -> void:
	var r := find("Round")
	check(r != null, "a round is on screen")
	if r == null:
		return
	if r.game == "sequence":
		var levels := 0
		while not r.done:
			if levels >= reach:
				var wrong: int = (r.sequence[r.typed] + 1) % 9
				r.tap(wrong)
				break
			for i in range(r.length):
				r.tap(r.sequence[i])
			levels += 1
			await frames(1)
	else:
		var n := 0
		var guard := 0
		while is_instance_valid(r) and not r.done and guard < 60:
			guard += 1
			await answer_one(r, n < right)
			n += 1
	await frames()


## Answers the question on screen (or reads past a card), then presses Next.
func answer_one(r: Node, right: bool) -> void:
	if r.game == "find":
		r.answer(r.target if right else "")
		r.next_button.pressed.emit()
		await frames(1)
		return
	var card := r.find_child("GotIt", true, false) as Button
	if card != null:
		card.pressed.emit()
		await frames(1)
		return
	var q: Dictionary = r.current()
	if q.has("cards"):
		r.next_button.pressed.emit()
		await frames(1)
		return
	var options: Array = q.options
	var pick: String = q.answer if right else options.filter(func(o): return o != q.answer)[0]
	r.choose(pick)
	if r.find_child("Sure", true, false) != null:
		r._answer(true)
	r.next_button.pressed.emit()
	await frames(1)


func _run() -> void:
	await _full_day()
	await _resume_mid_round()
	await _missed_day_and_repair()
	await _practice()
	finish("workout_test")


func _full_day() -> void:
	await open(DAY1, true)
	check(find("Daily") != null and find("Workout") == null, "the menu offers modes; the daily challenge is one of them")
	await press("Daily")
	check(app.screen_name == "daily", "the daily challenge opens its own screen")
	await press("Workout")
	check(app.screen_name == "round", "workout starts with a round")
	check((find("RoundHeader") as Label).text.begins_with("1 of 4"), "header shows 1 of 4")
	var plan := DailyPlan.plan_for(DAY1, Catalog.by_area())
	for i in range(4):
		check(find("Round").game == plan[i].game, "round %d is today's pick (%s)" % [i + 1, plan[i].game])
		await play_round()
	check(app.screen_name == "results", "results after four rounds")
	check(app.store.data.done.has(DAY1), "the day counts as trained")
	check((find("Streak") as Label).text == "Streak: 1 day", "streak shows 1 day")
	check(find("Result4") != null and find("Result5") == null, "one line per area")
	await press("Back")
	check(app.screen_name == "daily", "results go back to the daily challenge")
	check((find("Workout") as Button).text == "Today's results", "daily challenge offers today's results")
	await press("Workout")
	check(app.screen_name == "results", "today's results reopen")


func _resume_mid_round() -> void:
	var day := DAY1 + 1
	await open(day)
	await press("Daily")
	await press("Workout")
	await play_round(3)
	# Second round: answer two of five, then the app closes.
	var r := find("Round")
	var game: String = r.game
	if game == "sequence":
		for i in range(r.length):
			r.tap(r.sequence[i])
	else:
		await answer_one(r, true)
		await answer_one(r, false)
	await frames()
	var before: Dictionary = r.state()
	await open(day)
	await press("Daily")
	check((find("Workout") as Button).text == "Carry on with today's workout", "daily challenge offers to carry on")
	await press("Workout")
	var again := find("Round")
	check(again.game == game, "same round after a restart (%s)" % game)
	check(again.state() == before, "same progress inside the round (%s vs %s)" % [again.state(), before])
	check((find("RoundHeader") as Label).text.begins_with("2 of 4"), "still on round 2")
	await play_round()
	await play_round()
	await play_round()
	check(app.store.data.done.has(day), "day 2 finished after the restart")
	check(app.store.data.results.filter(func(x): return int(x.day) == day).size() == 4, "four results for day 2, no duplicates")


func _missed_day_and_repair() -> void:
	var today := DAY1 + 3  # DAY1 + 2 is missed
	await open(today)
	check(find("StreakLine") == null, "no streak line after a missed day")
	await press("Daily")
	check(find("Repair") != null, "daily challenge offers the repair")
	await press("Repair")
	check((find("RoundHeader") as Label).text.begins_with("1 of 2"), "the catch-up is two rounds")
	await play_round()
	await play_round()
	check(app.screen_name == "results", "results after the catch-up")
	check(app.store.data.repaired.has(DAY1 + 2), "the missed day is repaired")
	check(not app.store.data.done.has(today), "today's own workout is still to do")
	check(Streak.current(app.store.data.done, app.store.data.repaired, today) == 3, "streak is 3 again")
	await press("Back")
	check(find("Repair") == null, "no repair offered once used")
	await press("Workout")
	for i in range(4):
		await play_round()
	check(Streak.current(app.store.data.done, app.store.data.repaired, today) == 4, "streak 4 after today")
	check(app.screen_name == "results" and find("Practice") != null, "the workout's results offer Practice (play as much as you like)")
	check(not _screen_text().contains("Done for today"), "results don't say done for today")
	# Two missed days can't be repaired; best stays.
	await open(today + 3)
	var words := _screen_text().to_lower()
	check(not words.contains("streak") and not words.contains("lost") and not words.contains("broke") and not words.contains("missed"), "coming back after a break: no streak-loss wording (S8)")
	await press("Daily")
	check(find("Repair") == null, "two missed days: no repair")
	words = _screen_text().to_lower()
	check(not words.contains("lost") and not words.contains("broke") and not words.contains("missed"), "daily challenge after a break: no loss wording")
	app.go_back()
	await frames()
	await press("Progress")
	var streak_now := find("Stat_Streak").find_child("Value", true, false) as Label
	var best := find("Stat_Best").find_child("Value", true, false) as Label
	check(streak_now.text == "0" and best.text == "4", "best streak survives the break")


func _practice() -> void:
	await open(DAY1 + 10)
	var before: int = app.store.data.done.size()
	for game in Catalog.GAMES:
		await press("Practice")
		await press("Play_" + game)
		check(app.screen_name == "round" and find("Round").game == game, "practice opens %s" % game)
		await play_round()
		check(app.screen_name == "results", "practice %s shows its result" % game)
		await press("Back")
		await press("Back")
	check(app.store.data.done.size() == before, "practice doesn't count as a workout")
	check(app.store.data.progress.is_empty(), "practice leaves no workout in progress")


func _screen_text() -> String:
	var out := ""
	var stack: Array = [app.screen]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		if n is Label:
			out += (n as Label).text + "\n"
		elif n is Button:
			out += (n as Button).text + "\n"
		stack.append_array(n.get_children())
	return out
