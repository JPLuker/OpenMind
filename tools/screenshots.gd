extends SceneTree
## Captures every screen for review (DESIGN.md A10). Needs a display; xvfb works:
##   xvfb-run -a godot --path . --resolution 720x1280 --script res://tools/screenshots.gd -- phone /tmp/shots
## First argument is a file prefix ("phone" lays out as a phone), second is the folder.

var app: Control
var out := "/tmp"
var prefix := "shot"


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
	await create_timer(0.3).timeout
	root.get_texture().get_image().save_png("%s/%s_%s.png" % [out, prefix, shot_name])


func press(node_name: String) -> void:
	var b := app.screen.find_child(node_name, true, false) as BaseButton
	if b != null:
		b.pressed.emit()


func _run() -> void:
	var save := "user://shots_save.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
	app = load("res://scenes/main.tscn").instantiate()
	app.save_path = save
	app.force_mobile = prefix.begins_with("phone")
	app.today_override = Day.from_date(2026, 12, 29)
	root.add_child(app)
	await shot("00_first_launch")
	press("Want_maps")
	press("Want_words")
	await shot("00b_first_launch_picked")
	press("Next")
	await shot("00c_first_launch_minutes")
	press("Minutes5")
	await shot("00d_first_launch_level")
	press("Level1")
	await shot("01_menu")
	press("Settings")
	await shot("02_settings")
	press("BuildTests")
	await shot("03_build_tests")
	press("Back")
	press("Credits")
	await shot("04_credits")
	app.show_workout()
	await shot("05_round_sequence")
	app.show_practice()
	await shot("06_practice")
	app.start_practice("find")
	await shot("07_find")
	app.show_info("find")
	await shot("07c_info_find")
	app.close_info()
	var r: Node = app.screen.find_child("Round", true, false)
	r.answer("")
	await shot("07b_find_wrong")
	app.start_practice("word")
	await shot("10_word_card")
	app.screen.find_child("GotIt", true, false).pressed.emit()
	await shot("11_word_question")
	app.start_practice("lesson")
	await shot("12_lesson_guess")
	r = app.screen.find_child("Round", true, false)
	r.choose(r.current().answer)
	await shot("13_lesson_feedback")
	r.next_button.pressed.emit()
	await shot("14_lesson_card")
	var t: int = app.today()
	app.store.data.done = [t - 9, t - 8, t - 7, t - 5, t - 4, t - 3, t - 2, t - 1]
	app.store.data.repaired = [t - 6]
	for i in range(1, 10):
		app.store.data.results.append({"day": t - i, "kind": "daily", "area": "memory", "game": "sequence", "score": 3 + i % 4, "max": 9})
		app.store.data.results.append({"day": t - i, "kind": "daily", "area": "maps", "game": "find", "score": 3, "max": 5})
	app.store.data.bests = {"sequence": 6, "find": 5}
	app.show_progress()
	await shot("08_progress")
	app.show_menu()
	await shot("09_menu_streak")
	quit(0)
