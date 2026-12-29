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
	app.start_practice("maps_stub")
	await shot("07_round_stub")
	app.store.data.done = [app.today() - 2, app.today() - 1]
	app.show_progress()
	await shot("08_progress")
	app.show_menu()
	await shot("09_menu_streak")
	quit(0)
