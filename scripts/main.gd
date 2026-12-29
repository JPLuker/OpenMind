class_name Main
extends Control
## The app: owns the save, lays out the safe area, and swaps screens.
## Screens are built in code from Kit, so every control has a name tests can find.

const REPO_ISSUES := "https://github.com/JPLuker/OpenMind/issues/new"

var store: Store
var version := ""
var screen: Control
var screen_name := ""
## Tests set these before adding the node to the tree.
var save_path := "user://save.json"
var today_override := -1
var force_mobile := false
var instant_rounds := false

var _frame: MarginContainer
var _version_label: Label


func _ready() -> void:
	get_tree().quit_on_go_back = false
	version = read_version()
	store = Store.new(save_path)
	store.load_or_blank()
	theme = Kit.theme(float(store.data.settings.get("text_scale", 1.0)))
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_frame = MarginContainer.new()
	_frame.name = "Frame"
	_frame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_frame)
	var corner := CanvasLayer.new()
	corner.layer = 10
	add_child(corner)
	_version_label = Kit.small("v" + version, "Version")
	_version_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_version_label.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	_version_label.position = Vector2(-160, 8)
	_version_label.size = Vector2(150, 32)
	_version_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	corner.add_child(_version_label)
	get_viewport().size_changed.connect(_fit_safe_area)
	_fit_safe_area()
	if store.data.profile.get("set", false):
		show_menu()
	else:
		show_first_launch()


static func read_version() -> String:
	var text := FileAccess.get_file_as_string("res://VERSION").strip_edges()
	return text if text != "" else "0.0.0"


func today() -> int:
	return today_override if today_override >= 0 else Day.today_local()


func is_mobile() -> bool:
	return force_mobile or OS.has_feature("mobile")


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		go_back()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		go_back()
		get_viewport().set_input_as_handled()


## Android back and Esc: back to the menu, or out of the app from the menu.
func go_back() -> void:
	if close_info():
		return
	if screen_name == "menu":
		get_tree().quit()
	else:
		show_menu()


## Portrait lays out on a 720 x 1280 canvas, landscape on 1280 x 720, so text
## keeps the same size on a phone and a desktop window. Then keeps everything
## clear of notches, rounded corners and the gesture bar.
func _fit_safe_area() -> void:
	var window_node := get_window()
	var actual := Vector2(window_node.size)
	var wanted := Vector2i(720, 1280) if actual.y >= actual.x else Vector2i(1280, 720)
	if window_node.content_scale_size != wanted:
		window_node.content_scale_size = wanted
	var view := get_viewport_rect().size
	var margin := Vector4(24, 56, 24, 24)  # left, top, right, bottom
	var window := Vector2(DisplayServer.window_get_size())
	if OS.has_feature("mobile") and window.x > 0:
		var safe := DisplayServer.get_display_safe_area()
		var k := view.x / window.x
		margin.x = maxf(margin.x, safe.position.x * k + 16)
		margin.y = maxf(margin.y, safe.position.y * k + 16)
		margin.z = maxf(margin.z, (window.x - safe.end.x) * k + 16)
		margin.w = maxf(margin.w, (window.y - safe.end.y) * k + 16)
		margin.w = maxf(margin.w, view.y * 0.035)
	_frame.add_theme_constant_override("margin_left", int(margin.x))
	_frame.add_theme_constant_override("margin_top", int(margin.y))
	_frame.add_theme_constant_override("margin_right", int(margin.z))
	_frame.add_theme_constant_override("margin_bottom", int(margin.w))
	_fit_column()


func _show(node_name: String, root: Control) -> void:
	close_info()
	if screen != null:
		screen.queue_free()
	screen = root
	screen_name = node_name
	root.name = node_name.capitalize().replace(" ", "")
	_frame.add_child(root)
	_fit_column()
	var first := _first_button(root)
	if first != null and not is_mobile():
		first.grab_focus.call_deferred()


## On a wide screen the column stays readable width, centered (desktop layout).
func _fit_column() -> void:
	if screen == null or not screen is ScrollContainer or screen.get_child_count() == 0:
		return
	var column := screen.find_child("Column", true, false) as Control
	if column == null:
		return
	var view := get_viewport_rect().size
	if view.x > view.y:
		column.custom_minimum_size.x = minf(760.0, view.x - 48.0)
		column.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	else:
		column.custom_minimum_size.x = 0.0
		column.size_flags_horizontal = Control.SIZE_EXPAND_FILL


func _first_button(node: Node) -> Button:
	for child in node.get_children():
		if child is Button and (child as Button).visible:
			return child
		var found := _first_button(child)
		if found != null:
			return found
	return null


# ---- Screens ---------------------------------------------------------------

func show_menu() -> void:
	var parts := Kit.page()
	var column: VBoxContainer = parts[1]
	column.add_child(Kit.spacer())
	column.add_child(Kit.title("OpenMind"))
	var streak := Streak.current(store.data.done, store.data.repaired, today())
	if streak > 0:
		var line := Kit.label("Streak: %d day%s" % [streak, "" if streak == 1 else "s"], "StreakLine")
		line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		column.add_child(line)
	column.add_child(Kit.spacer())
	var label := "Today's workout"
	if store.data.done.has(today()):
		label = "Today's results"
	elif store.data.progress.get("kind", "") == "daily" and int(store.data.progress.get("day", -1)) == today():
		label = "Carry on with today's workout"
	column.add_child(Kit.button(label, "Workout", show_workout))
	if Streak.repairable_day(store.data.done, store.data.repaired, today()) >= 0:
		column.add_child(Kit.button("Repair yesterday's streak", "Repair", start_repair))
	column.add_child(Kit.button("Practice", "Practice", show_practice))
	column.add_child(Kit.button("Progress", "Progress", show_progress))
	column.add_child(Kit.button("Settings", "Settings", show_settings))
	_show("menu", parts[0])


# ---- Workout, repair and practice -------------------------------------------

var session: WorkoutSession


func show_workout() -> void:
	if store.data.done.has(today()):
		_show_results("Today's results", _results_for(today(), "daily"), "daily")
		return
	session = WorkoutSession.daily(store, today())
	play()


func start_repair() -> void:
	var missed := Streak.repairable_day(store.data.done, store.data.repaired, today())
	if missed < 0:
		show_menu()
		return
	session = WorkoutSession.repair(store, missed, today())
	play()


func start_practice(game: String) -> void:
	session = WorkoutSession.practice(store, game, today())
	play()


## Shows the current round of the session, or the results when it's over.
func play() -> void:
	if session.is_done():
		var heading: String = {"daily": "Today's workout", "repair": "Streak repaired", "practice": "Practice"}[session.kind]
		_show_results(heading, session.results, session.kind)
		return
	var step := session.current()
	var parts := Kit.page()
	var column: VBoxContainer = parts[1]
	var where := Names.area(step.area)
	if session.plan.size() > 1:
		where = "%d of %d · %s" % [session.index + 1, session.plan.size(), where]
	var header := Kit.small(where, "RoundHeader")
	header.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(header)
	var round_node := Catalog.make_round(step.game)
	column.add_child(round_node)
	round_node.progressed.connect(func(state: Dictionary): session.save_partial(state))
	round_node.finished.connect(_on_round_finished)
	column.add_child(Kit.button("About this game", "Info", show_info.bind(step.game)))
	column.add_child(Kit.button("Stop for now", "Stop", show_menu))
	_show("round", parts[0])
	var ctx := session.context()
	ctx.instant = instant_rounds
	round_node.begin(ctx)


func _on_round_finished(result: Dictionary) -> void:
	session.finish_round(result)
	play.call_deferred()


func _results_for(day: int, kind: String) -> Array:
	return store.data.results.filter(func(r): return int(r.day) == day and r.get("kind", "daily") == kind)


func _show_results(heading: String, results: Array, kind: String) -> void:
	var parts := Kit.page()
	var column: VBoxContainer = parts[1]
	column.add_child(Kit.title(heading))
	var number := 0
	for r in results:
		number += 1
		var line := "%s: %d of %d" % [Names.area(r.area), int(r.score), int(r.max)]
		var recent := WorkoutSession.recent_percent(store.data.results, r.area, int(r.day))
		if recent >= 0.0 and kind != "practice":
			line += ". Your recent average: %d%%" % roundi(recent * 100.0)
		column.add_child(Kit.label(line, "Result%d" % number))
	if kind != "practice":
		var streak := Streak.current(store.data.done, store.data.repaired, today())
		column.add_child(Kit.label("Streak: %d day%s" % [streak, "" if streak == 1 else "s"], "Streak"))
	if Streak.repairable_day(store.data.done, store.data.repaired, today()) >= 0:
		column.add_child(Kit.button("Repair yesterday's streak", "Repair", start_repair))
	column.add_child(Kit.spacer())
	if kind == "practice":
		column.add_child(Kit.button("Play again", "Again", start_practice.bind(results[-1].game if not results.is_empty() else "")))
		column.add_child(Kit.button("Back", "Back", show_practice))
	else:
		# Play as much as you like (Joseph, 2026-12-29; RESEARCH.md H2).
		column.add_child(Kit.button("Practice", "Practice", show_practice))
		column.add_child(Kit.button("Back to menu", "Back", show_menu))
	_show("results", parts[0])


func show_practice() -> void:
	var parts := Kit.page()
	var column: VBoxContainer = parts[1]
	column.add_child(Kit.title("Practice"))
	var areas := Catalog.by_area()
	for area in Profile.area_order(store.data.profile, DailyPlan.AREA_ORDER):
		if not areas.has(area):
			continue
		column.add_child(Kit.small(Names.area(area), "Area_" + area))
		var games: Array = areas[area]
		games.sort()
		for game in games:
			var row := HBoxContainer.new()
			row.name = "Row_" + game
			row.add_theme_constant_override("separation", 12)
			var play_button := Kit.button(Names.game(game), "Play_" + game, start_practice.bind(game))
			play_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			row.add_child(play_button)
			var info := Kit.button("About", "Info_" + game, show_info.bind(game))
			info.custom_minimum_size.x = 150
			row.add_child(info)
			column.add_child(row)
	column.add_child(Kit.spacer())
	column.add_child(Kit.button("Back", "Back", show_menu))
	_show("practice", parts[0])


# ---- First launch: "What do you want from OpenMind?" (ROADMAP.md 1b) --------

const WANT_LABELS := {
	"memory": "Memory and focus games",
	"maps": "The world's places",
	"words": "New words",
	"lessons": "Something new each day",
}

var _answers: Dictionary = {}


## Three optional questions, one per screen. Skipping keeps what's saved.
func show_first_launch(step: int = 0) -> void:
	if step == 0:
		_answers = store.data.profile.duplicate(true)
	var parts := Kit.page()
	var column: VBoxContainer = parts[1]
	column.add_child(Kit.spacer())
	match step:
		0:
			column.add_child(Kit.title("What do you want from OpenMind?"))
			for area in DailyPlan.AREA_ORDER:
				var b := Kit.button(WANT_LABELS[area], "Want_" + area, func(): pass)
				b.toggle_mode = true
				var mark := func():
					var on: bool = _answers.areas.has(area)
					b.set_pressed_no_signal(on)
					b.text = ("✓ " if on else "") + WANT_LABELS[area]
				mark.call()
				b.pressed.connect(func():
					if _answers.areas.has(area):
						_answers.areas.erase(area)
					else:
						_answers.areas.append(area)
					mark.call())
				column.add_child(b)
			column.add_child(Kit.spacer())
			column.add_child(Kit.button("Next", "Next", show_first_launch.bind(1)))
			column.add_child(Kit.button("Skip all", "SkipAll", _finish_first_launch.bind(true)))
		1:
			column.add_child(Kit.title("How long a workout?"))
			for m in Profile.MINUTES:
				var b := Kit.button("About %d minutes" % m, "Minutes%d" % m, func():
					_answers.minutes = m
					show_first_launch(2))
				b.toggle_mode = true
				b.set_pressed_no_signal(int(_answers.minutes) == m)
				column.add_child(b)
			column.add_child(Kit.spacer())
			column.add_child(Kit.button("Skip", "Skip", show_first_launch.bind(2)))
		2:
			column.add_child(Kit.title("How much do you know already?"))
			for i in range(Profile.LEVELS.size()):
				var b := Kit.button(Profile.LEVELS[i], "Level%d" % i, func():
					_answers.level = i
					_finish_first_launch(false))
				b.toggle_mode = true
				b.set_pressed_no_signal(int(_answers.level) == i)
				column.add_child(b)
			column.add_child(Kit.spacer())
			column.add_child(Kit.button("Skip", "Skip", _finish_first_launch.bind(false)))
	_show("first launch", parts[0])


func _finish_first_launch(skip_all: bool) -> void:
	if not skip_all:
		store.data.profile = _answers
	store.data.profile.set = true
	store.save()
	show_menu()


# ---- About this game ---------------------------------------------------------

var _info: Control


## What a game helps with, with its sources (Joseph, 2026-12-29). The text and
## sources live in data/info.json and must match docs/RESEARCH.md.
func show_info(game: String) -> void:
	close_info()
	var data := Content.load_json("info.json")
	var entry: Dictionary = data.get("games", {}).get(game, {})
	_info = PanelContainer.new()
	_info.name = "InfoOverlay"
	_info.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(0.16, 0.16, 0.16)
	_info.add_theme_stylebox_override("panel", bg)
	var parts := Kit.page()
	var column: VBoxContainer = parts[1]
	column.add_child(Kit.title(Names.game(game)))
	column.add_child(Kit.label(entry.get("helps", ""), "Helps"))
	column.add_child(Kit.small("Sources", "SourcesHeading"))
	var n := 0
	for source in entry.get("sources", []):
		n += 1
		column.add_child(Kit.small(source, "Source%d" % n))
	var url: String = data.get("sources_url", "")
	if url.begins_with("https://github.com/"):
		column.add_child(Kit.button("All sources (opens GitHub)", "AllSources", func(): OS.shell_open(url)))
	column.add_child(Kit.spacer())
	column.add_child(Kit.button("Close", "Close", close_info))
	var margin := MarginContainer.new()
	for side in ["left", "top", "right", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 24)
	margin.add_child(parts[0])
	_info.add_child(margin)
	_frame.add_child(_info)
	var column_node := parts[0].find_child("Column", true, false) as Control
	var view := get_viewport_rect().size
	if view.x > view.y and column_node != null:
		column_node.custom_minimum_size.x = minf(760.0, view.x - 96.0)
		column_node.size_flags_horizontal = Control.SIZE_SHRINK_CENTER


## Closes the info panel if it's open. Returns whether it was.
func close_info() -> bool:
	if _info == null or not is_instance_valid(_info):
		_info = null
		return false
	_info.queue_free()
	_info = null
	return true


var progress_month := -1


func show_progress() -> void:
	var parts := Kit.page()
	var column: VBoxContainer = parts[1]
	var d: Dictionary = store.data
	column.add_child(Kit.title("Progress"))
	var now := today()
	column.add_child(Kit.label("Streak: %d. Best: %d. Days trained: %d." % [Streak.current(d.done, d.repaired, now), Streak.best(d.done, d.repaired), d.done.size()], "Totals"))
	_add_calendar(column, progress_month if progress_month >= 0 else now)
	column.add_child(Kit.small("Last 30 days, share right", "TrendHeading"))
	for area in DailyPlan.AREA_ORDER:
		var t := Stats.area_trend(d.results, area, now)
		var row := VBoxContainer.new()
		row.name = "Trend_" + area
		var text := "%s: no rounds yet" % Names.area(area)
		if t.rounds > 0:
			text = "%s: %d%% over %d round%s" % [Names.area(area), roundi(t.percent * 100.0), t.rounds, "" if t.rounds == 1 else "s"]
		row.add_child(Kit.label(text, "TrendText"))
		var bar := ProgressBar.new()
		bar.name = "TrendBar"
		bar.max_value = 100
		bar.value = maxf(t.percent, 0.0) * 100.0
		bar.show_percentage = false
		bar.custom_minimum_size = Vector2(0, 20)
		row.add_child(bar)
		column.add_child(row)
	if not d.bests.is_empty():
		column.add_child(Kit.small("Personal bests", "BestsHeading"))
		var games: Array = d.bests.keys()
		games.sort()
		for game in games:
			column.add_child(Kit.label("%s: %d" % [Names.game(game), int(d.bests[game])], "Best_" + game))
	column.add_child(Kit.spacer())
	column.add_child(Kit.button("Back", "Back", func():
		progress_month = -1
		show_menu()))
	_show("progress", parts[0])


## A month of the training log: trained days marked with a check, repaired
## days with a ring, so the record of the work is never lost (RESEARCH.md S5).
func _add_calendar(column: VBoxContainer, any_day: int) -> void:
	var m := Stats.month_of(any_day)
	var heading := Kit.label("%s %d" % [Stats.month_name(m.month), m.year], "MonthName")
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(heading)
	var grid := GridContainer.new()
	grid.name = "Calendar"
	grid.columns = 7
	grid.add_theme_constant_override("h_separation", 4)
	grid.add_theme_constant_override("v_separation", 4)
	column.add_child(grid)
	for wd in ["S", "M", "T", "W", "T", "F", "S"]:
		var l := Kit.small(wd)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.autowrap_mode = TextServer.AUTOWRAP_OFF
		l.custom_minimum_size = Vector2(80, 0)
		grid.add_child(l)
	for i in range(m.first_weekday):
		grid.add_child(Control.new())
	var done := {}
	for x in store.data.done:
		done[int(x)] = true
	var repaired := {}
	for x in store.data.repaired:
		repaired[int(x)] = true
	for i in range(m.length):
		var day: int = m.first_day + i
		var mark := " ✓" if done.has(day) else (" ○" if repaired.has(day) else "")
		var l := Kit.small("%d%s" % [i + 1, mark], "Day%d" % (i + 1))
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.autowrap_mode = TextServer.AUTOWRAP_OFF
		l.custom_minimum_size = Vector2(80, 44)
		grid.add_child(l)
	column.add_child(Kit.small("✓ trained   ○ repaired", "Legend"))
	var nav := HBoxContainer.new()
	nav.name = "MonthNav"
	nav.add_child(Kit.button("Earlier", "Earlier", func():
		progress_month = m.first_day - 1
		show_progress()))
	if m.first_day + m.length <= today():
		nav.add_child(Kit.button("Later", "Later", func():
			progress_month = m.first_day + m.length
			show_progress()))
	column.add_child(nav)


func show_settings() -> void:
	var parts := Kit.page()
	var column: VBoxContainer = parts[1]
	var s: Dictionary = store.data.settings
	column.add_child(Kit.title("Settings"))
	column.add_child(Kit.toggle("Sound", "Sound", s.sound, func(on: bool): _set_setting("sound", on)))
	column.add_child(Kit.toggle("Vibration", "Vibration", s.haptics, func(on: bool): _set_setting("haptics", on)))
	column.add_child(Kit.button("Export save", "ExportSave", export_save))
	column.add_child(Kit.button("Import save", "ImportSave", import_save))
	column.add_child(Kit.button("What you want from OpenMind", "FirstLaunch", show_first_launch))
	column.add_child(Kit.button("This build's tests", "BuildTests", show_build_tests))
	column.add_child(Kit.button("Credits", "Credits", show_credits))
	column.add_child(Kit.small("", "Status"))
	column.add_child(Kit.spacer())
	column.add_child(Kit.button("Back", "Back", show_menu))
	_show("settings", parts[0])


func _set_setting(key: String, value) -> void:
	store.data.settings[key] = value
	store.save()


func _status(text: String) -> void:
	var status := screen.find_child("Status", true, false) as Label
	if status != null:
		status.text = text


func export_save() -> void:
	var file_name := "OpenMind-save-%s.json" % Day.to_iso(today())
	if DisplayServer.has_feature(DisplayServer.FEATURE_NATIVE_DIALOG_FILE):
		DisplayServer.file_dialog_show("Export save", "", file_name, false, DisplayServer.FILE_DIALOG_MODE_SAVE_FILE, PackedStringArray(["*.json"]), _export_to)
	else:
		_export_to(true, PackedStringArray([OS.get_user_data_dir().path_join(file_name)]), 0)


func _export_to(chosen: bool, paths: PackedStringArray, _filter: int) -> void:
	if not chosen or paths.is_empty():
		return
	var file := FileAccess.open(paths[0], FileAccess.WRITE)
	if file == null:
		_status("Couldn't save the file there.")
		return
	file.store_string(store.export_text())
	file.close()
	_status("Saved to " + paths[0].get_file())


func import_save() -> void:
	if DisplayServer.has_feature(DisplayServer.FEATURE_NATIVE_DIALOG_FILE):
		DisplayServer.file_dialog_show("Import save", "", "", false, DisplayServer.FILE_DIALOG_MODE_OPEN_FILE, PackedStringArray(["*.json"]), _import_from)
	else:
		_status("Put the save file in " + OS.get_user_data_dir() + " and pick it there.")


func _import_from(chosen: bool, paths: PackedStringArray, _filter: int) -> void:
	if not chosen or paths.is_empty():
		return
	if store.import_text(FileAccess.get_file_as_string(paths[0])):
		show_menu()
	else:
		_status("That file isn't an OpenMind save.")


func show_build_tests() -> void:
	var parts := Kit.page()
	var column: VBoxContainer = parts[1]
	column.add_child(Kit.title("v%s tests" % version))
	var list := BuildTests.load_list()
	var number := 1
	for item in list.get("checks", []):
		column.add_child(Kit.label("%d. %s" % [number, item]))
		number += 1
	column.add_child(Kit.button("Report a problem", "Report", report_problem))
	column.add_child(Kit.spacer())
	column.add_child(Kit.button("Back", "Back", show_settings))
	_show("build tests", parts[0])


func report_problem() -> void:
	OS.shell_open(BuildTests.issue_url(REPO_ISSUES, version, OS.get_name()))


func show_credits() -> void:
	var parts := Kit.page()
	var column: VBoxContainer = parts[1]
	column.add_child(Kit.title("Credits"))
	for line in Credits.lines():
		column.add_child(Kit.small(line))
	column.add_child(Kit.small(Engine.get_license_text(), "EngineLicense"))
	column.add_child(Kit.spacer())
	column.add_child(Kit.button("Back", "Back", show_settings))
	_show("credits", parts[0])
