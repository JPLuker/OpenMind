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
	RenderingServer.set_default_clear_color(Kit.BG)
	var backdrop := ColorRect.new()
	backdrop.name = "Backdrop"
	backdrop.color = Kit.BG
	backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(backdrop)
	_frame = MarginContainer.new()
	_frame.name = "Frame"
	_frame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_frame)
	var corner := CanvasLayer.new()
	corner.layer = 10
	add_child(corner)
	_version_label = Kit.small("v" + version, "Version")
	_version_label.add_theme_color_override("font_color", Kit.MUTED)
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
	elif screen_name in ["round", "results"] and session != null:
		_leave_round()
	else:
		show_menu()


## Out of a round or its results: back to where it was started from.
func _leave_round() -> void:
	if session != null and session.kind == "practice":
		show_practice()
	else:
		show_daily()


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
	var d: Dictionary = store.data
	var now := today()
	var streak := Streak.current(d.done, d.repaired, now)
	var last := -1
	for x in d.done:
		last = maxi(last, int(x))
	column.add_child(_top_row("OpenMind", streak))
	# Coming back after a gap gets a welcome, never a lost-streak message
	# (RESEARCH.md S8).
	if streak == 0 and last >= 0 and last < now - 1:
		column.add_child(_hero(true))
	# The modes (Joseph, 2026-12-30: the daily challenge is one mode, not the
	# main menu). Each is a big card that fills the screen.
	var played := _played_today()
	var daily_line := "Four short games, one after another"
	if played >= 4:
		daily_line = "All four played today"
	elif played > 0:
		daily_line = "%d of 4 played today" % played
	if Streak.repairable_day(d.done, d.repaired, now) >= 0:
		daily_line += ". Yesterday can still be repaired"
	var modes := VBoxContainer.new()
	modes.name = "Modes"
	modes.size_flags_vertical = Control.SIZE_EXPAND_FILL
	modes.add_theme_constant_override("separation", 16)
	modes.add_child(_big_card("Daily", "calendar", "Daily challenge", daily_line, "RowNow", show_daily))
	modes.add_child(_big_card("Practice", "gamepad", "Free play", "Any game, as much as you like", "RowLater", show_practice))
	modes.add_child(_big_card("Progress", "dashboard", "Progress", "Your calendar and personal bests", "RowLater", show_progress))
	modes.add_child(_big_card("Settings", "cog", "Settings", "Sound, your answers and your save", "RowLater", show_settings))
	column.add_child(modes)
	_show("menu", parts[0])


## The daily challenge: today's four games, then Start, Carry on or Results.
func show_daily() -> void:
	var parts := Kit.page()
	var column: VBoxContainer = parts[1]
	var d: Dictionary = store.data
	var now := today()
	var streak := Streak.current(d.done, d.repaired, now)
	column.add_child(_top_row("Daily challenge", streak, true))
	var played := _played_today()
	var line := "Four short games, one after another"
	if played >= 4:
		line = "All four played. Free play is open any time."
	elif played > 0:
		line = "%d of 4 played" % played
	column.add_child(Kit.small(line, "HeroLine"))
	# Only on a tall screen: on a short window the list would push the buttons off.
	if get_viewport().get_visible_rect().size.y >= 1100:
		column.add_child(_today_list())
	else:
		column.add_child(Kit.spacer())
	var label := "Start today's workout"
	if d.done.has(now):
		label = "Today's results"
	elif d.progress.get("kind", "") == "daily" and int(d.progress.get("day", -1)) == now:
		label = "Carry on with today's workout"
	column.add_child(Kit.primary(label, "Workout", show_workout))
	if Streak.repairable_day(d.done, d.repaired, now) >= 0:
		column.add_child(Kit.button("Repair yesterday's streak", "Repair", start_repair, "sun"))
	_show("daily", parts[0])


## A screen's top row: back (on inner screens), the title, and the streak tag.
func _top_row(title_text: String, streak: int, with_back: bool = false) -> HBoxContainer:
	var top := HBoxContainer.new()
	top.name = "TopRow"
	top.add_theme_constant_override("separation", 12)
	if with_back:
		var back := Kit.button("←", "TopBack", show_menu, "quiet")
		back.custom_minimum_size = Vector2(88, 88)
		back.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		back.add_theme_font_size_override("font_size", 40)
		back.tooltip_text = "Back"
		top.add_child(back)
	var heading := Kit.title(title_text, "AppTitle")
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	heading.autowrap_mode = TextServer.AUTOWRAP_OFF
	heading.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	top.add_child(heading)
	if streak > 0:
		var tag := chip("%d-day streak" % streak, "StreakLine")
		tag.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		top.add_child(tag)
	return top


## A big card button: picture on the left, a name, and a line under it.
func _big_card(node_name: String, picture: String, title_text: String, line: String, variation: String, action: Callable) -> Button:
	var row := Button.new()
	row.name = node_name
	row.tooltip_text = title_text
	row.theme_type_variation = variation
	row.custom_minimum_size.y = 150
	row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	row.pressed.connect(action)
	var inside := MarginContainer.new()
	inside.name = "Inside"
	inside.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	inside.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for side in ["left", "right"]:
		inside.add_theme_constant_override("margin_" + side, 28)
	var hbox := HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 24)
	hbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	inside.add_child(hbox)
	var pic := Kit.icon(picture, 92)
	pic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hbox.add_child(pic)
	var words := VBoxContainer.new()
	words.alignment = BoxContainer.ALIGNMENT_CENTER
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	words.add_theme_constant_override("separation", 2)
	words.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hbox.add_child(words)
	var name_label := Kit.label(title_text, "Name")
	name_label.theme_type_variation = "Strong"
	name_label.add_theme_font_size_override("font_size", 34)
	name_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	words.add_child(name_label)
	var state := Kit.label(line, "State")
	state.theme_type_variation = "Muted"
	state.mouse_filter = Control.MOUSE_FILTER_IGNORE
	state.add_theme_font_size_override("font_size", Kit.SMALL + 2)
	words.add_child(state)
	row.add_child(inside)
	return row


## The blue header: today's workout, or a welcome after a gap.
func _hero(returning: bool) -> PanelContainer:
	var p := PanelContainer.new()
	p.theme_type_variation = "Hero"
	p.name = "Hero"
	var inner := VBoxContainer.new()
	inner.add_theme_constant_override("separation", 4)
	p.add_child(inner)
	var played := _played_today()
	var heading := Kit.label("Welcome back" if returning else "Today's workout", "WelcomeBack" if returning else "HeroTitle")
	heading.theme_type_variation = "OnColor"
	heading.add_theme_font_size_override("font_size", 38)
	inner.add_child(heading)
	var line := "Today's four games are ready" if returning else "Four short games, one after another"
	if played >= 4:
		line = "All four played. Practice is open any time."
	elif played > 0:
		line = "%d of 4 played" % played
	var sub := Kit.label(line, "HeroLine")
	sub.theme_type_variation = "OnColor"
	sub.add_theme_font_size_override("font_size", Kit.SMALL + 2)
	inner.add_child(sub)
	return p


func _played_today() -> int:
	if store.data.done.has(today()):
		return 4
	return WorkoutSession.daily(store, today()).index


## Today's four games as big rows: picture, name, and where you are. A played
## game shows ✓ and plays again as practice; the next one is blue.
func _today_list() -> VBoxContainer:
	var list := VBoxContainer.new()
	list.name = "TodayList"
	list.size_flags_vertical = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 16)
	var plan := WorkoutSession.daily(store, today()).plan
	var played := _played_today()
	for i in range(plan.size()):
		var step: Dictionary = plan[i]
		var picture: String = Kit.GAME_ART.get(step.game, "light-bulb")
		var row: Button
		if i < played:
			row = _big_card("Today%d" % (i + 1), picture, Names.game(step.game), "✓ Played. Tap to play again", "RowDone", start_practice.bind(step.game))
			var state := row.find_child("State", true, false) as Label
			state.theme_type_variation = "GoodText"
			(row.find_child("Name", true, false) as Label).add_theme_color_override("font_color", Kit.GOOD_TEXT)
		elif i == played:
			row = _big_card("Today%d" % (i + 1), picture, Names.game(step.game), "Up next", "RowNow", show_workout)
			(row.find_child("State", true, false) as Label).theme_type_variation = "Tag"
		else:
			row = _big_card("Today%d" % (i + 1), picture, Names.game(step.game), "%d of %d" % [i + 1, plan.size()], "RowLater", show_workout)
		list.add_child(row)
	return list


## A rounded yellow tag, centered: the streak, a step count.
func chip(text: String, node_name: String) -> PanelContainer:
	var p := PanelContainer.new()
	p.theme_type_variation = "Chip"
	p.name = node_name + "Chip"
	p.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var l := Kit.strong(text, node_name)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_OFF
	p.add_child(l)
	return p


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
## A round fills the screen under a slim top bar: Stop, how far through the
## workout you are, and About.
func play() -> void:
	if session.is_done():
		var heading: String = {"daily": "Workout done", "repair": "Streak repaired", "practice": "Free play"}[session.kind]
		_show_results(heading, session.results, session.kind)
		return
	var step := session.current()
	var parts := Kit.page()
	var column: VBoxContainer = parts[1]
	column.add_theme_constant_override("separation", 16)
	var top := HBoxContainer.new()
	top.name = "TopBar"
	top.add_theme_constant_override("separation", 8)
	var stop := Kit.button("✕", "Stop", _leave_round, "quiet")
	stop.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	stop.custom_minimum_size = Vector2(88, 88)
	stop.add_theme_font_size_override("font_size", 44)
	stop.tooltip_text = "Stop"
	if "accessibility_name" in stop:
		stop.set("accessibility_name", "Stop")
	top.add_child(stop)
	var middle := VBoxContainer.new()
	middle.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	middle.alignment = BoxContainer.ALIGNMENT_CENTER
	middle.add_theme_constant_override("separation", 8)
	var where := Names.area(step.area)
	if session.plan.size() > 1:
		where = "%d of %d · %s" % [session.index + 1, session.plan.size(), where]
	# The bar fills question by question, across the whole workout.
	var bar := ProgressBar.new()
	bar.name = "WorkoutBar"
	bar.max_value = session.plan.size()
	bar.value = session.index + 0.06
	bar.show_percentage = false
	bar.custom_minimum_size = Vector2(0, 26)
	middle.add_child(bar)
	var header := Kit.small(where, "RoundHeader")
	header.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	middle.add_child(header)
	top.add_child(middle)
	var info := Kit.button("About", "Info", show_info.bind(step.game), "quiet")
	info.size_flags_horizontal = Control.SIZE_SHRINK_END
	info.custom_minimum_size.x = 110
	top.add_child(info)
	column.add_child(top)
	# The answer bar runs edge to edge, past the page's margins.
	parts[0].clip_contents = false
	var round_node := Catalog.make_round(step.game)
	column.add_child(round_node)
	var at := session.index
	round_node.progressed.connect(func(state: Dictionary):
		session.save_partial(state)
		bar.value = at + maxf(0.06, round_node.fraction()))
	round_node.finished.connect(_on_round_finished)
	_show("round", parts[0])
	var ctx := session.context()
	ctx.instant = instant_rounds
	ctx.touch = is_mobile()
	round_node.begin(ctx)


func _on_round_finished(result: Dictionary) -> void:
	session.finish_round(result)
	play.call_deferred()


func _results_for(day: int, kind: String) -> Array:
	return store.data.results.filter(func(r): return int(r.day) == day and r.get("kind", "daily") == kind)


func _show_results(heading: String, results: Array, kind: String) -> void:
	var parts := Kit.page()
	var column: VBoxContainer = parts[1]
	column.add_child(Kit.gap(8))
	if kind != "practice":
		column.add_child(Kit.art(["flag-alt"], "ResultsArt", 200))
	column.add_child(Kit.title(heading, "ResultsTitle"))
	if kind != "practice":
		var streak := Streak.current(store.data.done, store.data.repaired, today())
		column.add_child(chip("Streak: %d day%s" % [streak, "" if streak == 1 else "s"], "Streak"))
	column.add_child(Kit.gap(8))
	var number := 0
	for r in results:
		number += 1
		var c := Kit.card("ResultCard%d" % number)
		var row := HBoxContainer.new()
		var words := VBoxContainer.new()
		words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		words.add_theme_constant_override("separation", 2)
		words.add_child(Kit.strong(Names.area(r.area), "Result%d" % number))
		var recent := WorkoutSession.recent_percent(store.data.results, r.area, int(r.day))
		if recent >= 0.0 and kind != "practice":
			words.add_child(Kit.small("Recent average: %d%%" % roundi(recent * 100.0), "Recent%d" % number))
		row.add_child(words)
		var score := Kit.label("%d of %d" % [int(r.score), int(r.max)], "Score%d" % number)
		score.theme_type_variation = "Title"
		score.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		score.autowrap_mode = TextServer.AUTOWRAP_OFF
		score.size_flags_horizontal = Control.SIZE_SHRINK_END
		row.add_child(score)
		c[1].add_child(row)
		column.add_child(c[0])
	if Streak.repairable_day(store.data.done, store.data.repaired, today()) >= 0:
		column.add_child(Kit.button("Repair yesterday's streak", "Repair", start_repair, "sun"))
	column.add_child(Kit.spacer())
	if kind == "practice":
		column.add_child(Kit.button("Play again", "Again", start_practice.bind(results[-1].game if not results.is_empty() else "")))
		column.add_child(Kit.primary("Back", "Back", show_practice))
	else:
		# Play as much as you like (Joseph, 2026-12-29; RESEARCH.md H2), but the
		# calm way out is the main button.
		column.add_child(Kit.button("Free play", "Practice", show_practice))
		column.add_child(Kit.primary("Back", "Back", show_daily))
	_show("results", parts[0])


func show_practice() -> void:
	var parts := Kit.page()
	var column: VBoxContainer = parts[1]
	column.add_child(Kit.title("Free play"))
	var areas := Catalog.by_area()
	for area in Profile.area_order(store.data.profile, DailyPlan.AREA_ORDER):
		if not areas.has(area):
			continue
		var heading := Kit.small(Names.area(area), "Area_" + area)
		column.add_child(heading)
		var games: Array = areas[area]
		games.sort()
		for game in games:
			var row := HBoxContainer.new()
			row.name = "Row_" + game
			row.add_theme_constant_override("separation", 12)
			var play_button := Kit.button(Names.game(game), "Play_" + game, start_practice.bind(game))
			play_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			row.add_child(play_button)
			var info := Kit.button("About", "Info_" + game, show_info.bind(game), "quiet")
			info.custom_minimum_size.x = 120
			info.size_flags_horizontal = Control.SIZE_SHRINK_END
			row.add_child(info)
			column.add_child(row)
	column.add_child(Kit.spacer())
	column.add_child(Kit.primary("Back", "Back", show_menu))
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
	# Top bar: back, how far through, and skip.
	var top := HBoxContainer.new()
	top.name = "StepBar"
	top.add_theme_constant_override("separation", 12)
	if step > 0:
		var back := Kit.button("←", "StepBack", show_first_launch.bind(step - 1), "quiet")
		back.custom_minimum_size = Vector2(88, 88)
		back.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		back.add_theme_font_size_override("font_size", 40)
		back.tooltip_text = "Back"
		top.add_child(back)
	var bar := ProgressBar.new()
	bar.name = "StepProgress"
	bar.max_value = 2
	bar.value = step + 1
	bar.show_percentage = false
	bar.custom_minimum_size = Vector2(0, 26)
	bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	top.add_child(bar)
	var skip_text := "Skip all" if step == 0 else "Skip"
	var skip_name := "SkipAll" if step == 0 else "Skip"
	var skip_to: Callable = _finish_first_launch.bind(true) if step == 0 else _finish_first_launch.bind(false)
	var skip := Kit.button(skip_text, skip_name, skip_to, "quiet")
	skip.custom_minimum_size = Vector2(120, 88)
	top.add_child(skip)
	column.add_child(top)
	if step == 0:
		column.add_child(Kit.art(["puzzle", "globe", "book", "light-bulb"], "WelcomeArt", 180))
	var questions := ["What do you want from OpenMind?", "How long a workout?"]
	var ask := Kit.title(questions[step], "StepQuestion")
	ask.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	column.add_child(ask)
	match step:
		0:
			column.add_child(Kit.small("Pick any. Every workout still has all four.", "StepHint"))
			for area in DailyPlan.AREA_ORDER:
				var b := _option_row(WANT_LABELS[area], "Want_" + area)
				var mark := func():
					var on: bool = _answers.areas.has(area)
					b.set_pressed_no_signal(on)
					b.text = ("✓  " if on else "") + WANT_LABELS[area]
				mark.call()
				b.pressed.connect(func():
					if _answers.areas.has(area):
						_answers.areas.erase(area)
					else:
						_answers.areas.append(area)
					mark.call())
				column.add_child(b)
		1:
			var rows: Array[Button] = []
			for m in Profile.MINUTES:
				var b := _option_row("About %d minutes" % m, "Minutes%d" % m)
				rows.append(b)
				b.set_meta("value", m)
				b.pressed.connect(func():
					_answers.minutes = m
					_mark_rows(rows, m))
				column.add_child(b)
			_mark_rows(rows, int(_answers.minutes))
	column.add_child(Kit.spacer())
	var go: Callable = show_first_launch.bind(step + 1) if step < 1 else _finish_first_launch.bind(false)
	column.add_child(Kit.primary("Continue" if step < 1 else "Start", "Next", go))
	_show("first launch", parts[0])


## A big answer row for the first-launch questions: text on the left.
func _option_row(text: String, node_name: String) -> Button:
	var b := Kit.button(text, node_name, func(): pass)
	b.toggle_mode = true
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.custom_minimum_size.y = 104
	return b


## One pick out of a list: the picked row shows a check and turns blue.
func _mark_rows(rows: Array[Button], value: int) -> void:
	for b in rows:
		var on: bool = int(b.get_meta("value")) == value
		b.set_pressed_no_signal(on)
		b.text = ("✓  " if on else "") + b.text.trim_prefix("✓  ")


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
	_info.theme_type_variation = "Sheet"
	var parts := Kit.page()
	var column: VBoxContainer = parts[1]
	column.add_child(Kit.title(Names.game(game)))
	var what := Kit.card("HelpsCard")
	what[1].add_child(Kit.label(entry.get("helps", ""), "Helps"))
	column.add_child(what[0])
	column.add_child(Kit.small("Sources", "SourcesHeading"))
	var n := 0
	for source in entry.get("sources", []):
		n += 1
		column.add_child(Kit.small(source, "Source%d" % n))
	var url: String = data.get("sources_url", "")
	if url.begins_with("https://github.com/"):
		column.add_child(Kit.button("All sources (opens GitHub)", "AllSources", func(): OS.shell_open(url)))
	column.add_child(Kit.spacer())
	column.add_child(Kit.primary("Close", "Close", close_info))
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
	var current := Streak.current(d.done, d.repaired, now)
	var best := Streak.best(d.done, d.repaired)
	var stats := HBoxContainer.new()
	stats.name = "Stats"
	stats.add_theme_constant_override("separation", 12)
	for pair in [["Streak", current], ["Best", best], ["Days", d.done.size()]]:
		var c := Kit.card("Stat_" + pair[0])
		var number := Kit.title(str(pair[1]), "Value")
		number.autowrap_mode = TextServer.AUTOWRAP_OFF
		c[1].add_child(number)
		var caption := Kit.small(pair[0])
		caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		caption.autowrap_mode = TextServer.AUTOWRAP_OFF
		c[1].add_child(caption)
		stats.add_child(c[0])
	column.add_child(stats)
	var month := Kit.card("MonthCard")
	_add_calendar(month[1], progress_month if progress_month >= 0 else now)
	column.add_child(month[0])
	column.add_child(Kit.small("Last 30 days: right answers", "TrendHeading"))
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
		bar.custom_minimum_size = Vector2(0, 22)
		row.add_child(bar)
		column.add_child(row)
	if not d.bests.is_empty():
		column.add_child(Kit.small("Personal bests", "BestsHeading"))
		var bests := Kit.card("BestsCard")
		column.add_child(bests[0])
		var games: Array = d.bests.keys()
		games.sort()
		for game in games:
			bests[1].add_child(Kit.label("%s: %d" % [Names.game(game), int(d.bests[game])], "Best_" + game))
	column.add_child(Kit.spacer())
	column.add_child(Kit.primary("Back", "Back", func():
		progress_month = -1
		show_menu()))
	_show("progress", parts[0])


## A month of the training log: trained days marked with a check, repaired
## days with a ring, so the record of the work is never lost (RESEARCH.md S5).
func _add_calendar(column: VBoxContainer, any_day: int) -> void:
	var m := Stats.month_of(any_day)
	var heading := Kit.strong("%s %d" % [Stats.month_name(m.month), m.year], "MonthName")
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
		l.custom_minimum_size = Vector2(76, 0)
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
		l.custom_minimum_size = Vector2(76, 44)
		if done.has(day) or repaired.has(day):
			l.theme_type_variation = "GoodText" if done.has(day) else "Strong"
			l.add_theme_font_size_override("font_size", Kit.SMALL)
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
	column.add_child(Kit.primary("Back", "Back", show_menu))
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
	column.add_child(Kit.primary("Back", "Back", show_settings))
	_show("build tests", parts[0])


func report_problem() -> void:
	OS.shell_open(BuildTests.issue_url(REPO_ISSUES, version, OS.get_name()))


func show_credits() -> void:
	var parts := Kit.page()
	var column: VBoxContainer = parts[1]
	column.add_child(Kit.title("Credits"))
	for line in Credits.lines():
		column.add_child(Kit.small(line))
	# The license text comes hard-wrapped at 80 characters; let it flow.
	var license := Engine.get_license_text().replace("\n\n", "\u2029").replace("\n", " ").replace("\u2029", "\n\n")
	column.add_child(Kit.small(license, "EngineLicense"))
	column.add_child(Kit.spacer())
	column.add_child(Kit.primary("Back", "Back", show_settings))
	_show("credits", parts[0])
