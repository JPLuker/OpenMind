extends SceneTree
## Captures every screen for review (DESIGN.md A10), in the order a player
## meets them. Needs a display; xvfb works. Pixel 8 size, phone layout:
##   xvfb-run -a -s "-screen 0 1200x2500x24" godot --path . --resolution 1080x2400 --script res://tools/screenshots.gd -- phone /tmp/shots
## First argument is a file prefix ("phone" lays out as a phone), second is the folder.
## History, streak and coming-back screens use made-up practice data.

var app: Control
var out := "/tmp"
var prefix := "shot"
var n := 0


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() >= 1:
		prefix = args[0]
	if args.size() >= 2:
		out = args[1]
	_run.call_deferred()


func shot(shot_name: String) -> void:
	for i in range(4):
		await process_frame
	await create_timer(0.25).timeout
	n += 1
	root.get_texture().get_image().save_png("%s/%s_%02d_%s.png" % [out, prefix, n, shot_name])


func wait(s: float) -> void:
	await create_timer(s).timeout


func find(node_name: String) -> Node:
	return app.screen.find_child(node_name, true, false)


func press(node_name: String) -> void:
	var b := find(node_name) as BaseButton
	if b != null:
		b.pressed.emit()


func round_node() -> Node:
	return find("Round")


## Plays a Words or Lessons round to the end, shooting up to max_shots states.
## Answers alternate right and wrong so both banners show.
func play_quiz(tag: String, max_shots: int) -> void:
	var shots := 0
	var right := true
	for step in range(60):
		var r: Node = round_node()
		if r == null:
			return
		if find("GotIt") != null:
			if shots < max_shots:
				await shot(tag + "_card"); shots += 1
			press("GotIt")
			await wait(0.1)
			continue
		if r.showing_card:
			if shots < max_shots:
				await shot(tag + "_reading_card"); shots += 1
			r.next_button.pressed.emit()
			await wait(0.1)
			continue
		if find("Option1") != null and not (find("Option1") as Button).disabled:
			if shots < max_shots:
				await shot(tag + "_question"); shots += 1
			var q: Dictionary = r.current()
			var pick: String = q.answer
			if not right:
				pick = q.options.filter(func(o): return o != q.answer)[0]
			r.choose(pick)
			await wait(0.1)
			if find("Sure") != null:
				if shots < max_shots:
					await shot(tag + "_sure_or_guessing"); shots += 1
				press("Sure")
				await wait(0.1)
			if shots < max_shots:
				await shot(tag + ("_right" if right else "_not_quite")); shots += 1
			right = not right
			r.next_button.pressed.emit()
			await wait(0.1)
			continue
		return


func _run() -> void:
	var save := "user://shots_save.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
	app = load("res://scenes/main.tscn").instantiate()
	app.save_path = save
	app.force_mobile = prefix.begins_with("phone")
	# A day whose workout is Sequence, Find it, Word of the day and a lesson,
	# so the shots below can play each one. The history further down moves
	# back to Dec 29.
	app.today_override = Day.from_date(2026, 12, 5)
	root.add_child(app)
	await shot("first_launch_areas")
	press("Want_maps")
	press("Want_words")
	await shot("first_launch_areas_picked")
	press("Next")
	await shot("first_launch_length")
	press("Minutes5")
	press("Next")
	await shot("home_first_day")
	# Sequence, inside the daily workout.
	app.show_workout()
	await shot("intro_sequence")
	press("Start")
	await wait(0.7)
	await shot("sequence_watching")
	await wait(3.6)
	await shot("sequence_your_turn")
	var r: Node = round_node()
	for i in range(r.length):
		r.tap(r.sequence[i])
	await shot("sequence_right")
	await wait(5.6)
	r.tap((r.sequence[0] + 1) % 9)
	await shot("sequence_not_quite")
	await wait(1.5)
	await shot("intro_find")
	press("Start")
	await shot("find_in_workout")
	# Home part way through: Sequence played, Find it next.
	app.show_menu()
	await shot("home_mid_workout")
	# Practice, About, and each game.
	app.show_practice()
	await shot("practice")
	for g in ["sequence", "find", "word", "lesson"]:
		app.show_info(g)
		await shot("about_" + g)
		app.close_info()
	app.start_practice("find")
	await shot("find_question")
	r = round_node()
	r.answer("")
	await shot("find_not_quite_sea")
	r.next_button.pressed.emit()
	await wait(0.1)
	r = round_node()
	r.answer(r.target)
	await shot("find_right")
	r.next_button.pressed.emit()
	await wait(0.1)
	r = round_node()
	var other: String = "FRA" if r.target != "FRA" else "DEU"
	r.answer(other)
	await shot("find_not_quite_country")
	for i in range(10):
		r = round_node()
		if r == null:
			break
		if r.next_button.visible:
			r.next_button.pressed.emit()
		else:
			r.answer(r.target)
		await wait(0.1)
	await shot("practice_results")
	app.start_practice("word")
	await play_quiz("word", 9)
	app.start_practice("lesson")
	await play_quiz("lesson", 14)
	await shot("lesson_practice_results")
	# The five games added in 0.4.20.
	app.start_practice("flag")
	await shot("flag_question")
	r = round_node()
	r.answer(r.country_of(r.target))
	await shot("flag_right")
	r.next_button.pressed.emit()
	await wait(0.1)
	r = round_node()
	r.answer("FRA" if r.country_of(r.target) != "FRA" else "DEU")
	await shot("flag_not_quite")
	app.start_practice("capital")
	await shot("capital_question")
	r = round_node()
	r.answer(r.country_of(r.target))
	await shot("capital_right")
	app.start_practice("recall")
	await shot("recall_study")
	r = round_node()
	r.auto_step(true)
	await wait(0.1)
	await shot("recall_tap")
	r.auto_step(true)
	r.auto_step(true)
	await shot("recall_partway")
	r.auto_step(false)
	await shot("recall_not_quite")
	app.start_practice("palace")
	await shot("palace_card")
	r = round_node()
	for i in range(4):
		r.next_button.pressed.emit()
		await wait(0.05)
	await shot("palace_question")
	r.choose(r.current().answer)
	await shot("palace_right")
	app.show_info("palace")
	await shot("about_palace")
	app.close_info()
	app.start_practice("math")
	await shot("math_question")
	r = round_node()
	r.choose(r.current().answer)
	await shot("math_right")
	# Made-up history for results, Progress and the streak.
	app.today_override = Day.from_date(2026, 12, 29)
	var t: int = app.today()
	app.store.data.results = []
	app.store.data.progress = {}
	app.store.data.done = [t - 9, t - 8, t - 7, t - 5, t - 4, t - 3, t - 2, t - 1, t]
	app.store.data.repaired = [t - 6]
	for i in range(0, 10):
		app.store.data.results.append({"day": t - i, "kind": "daily", "area": "memory", "game": "sequence", "score": 3 + i % 4, "max": 9})
		app.store.data.results.append({"day": t - i, "kind": "daily", "area": "maps", "game": "find", "score": 3 + i % 3, "max": 5})
		app.store.data.results.append({"day": t - i, "kind": "daily", "area": "words", "game": "word", "score": 2, "max": 3})
		app.store.data.results.append({"day": t - i, "kind": "daily", "area": "lessons", "game": "lesson", "score": 2, "max": 3})
	app.store.data.bests = {"sequence": 6, "find": 5}
	app.show_workout()
	await shot("workout_results")
	app.show_progress()
	await shot("progress")
	app.show_menu()
	await shot("home_with_streak")
	# Coming back after missing yesterday: welcome and the repair offer.
	app.store.data.done = [t - 9, t - 8, t - 7, t - 6, t - 5, t - 4, t - 3, t - 2]
	app.store.data.repaired = []
	app.store.data.results = app.store.data.results.filter(func(x): return int(x.day) != t)
	app.show_menu()
	await shot("return_after_missing_yesterday")
	# Coming back after a long gap.
	app.store.data.done = [t - 20, t - 19, t - 18]
	app.show_menu()
	await shot("return_after_long_gap")
	app.show_settings()
	await shot("settings")
	app.show_credits()
	await shot("credits")
	quit(0)
