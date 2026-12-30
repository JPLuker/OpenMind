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
	var d: Dictionary = store.data
	var now := today()
	var streak := Streak.current(d.done, d.repaired, now)
	var last := -1
	for x in d.done:
		last = maxi(last, int(x))
	var tall := get_viewport().get_visible_rect().size.y >= 1100
	column.add_child(_top_row("OpenMind", streak))
	# Coming back after a gap gets a welcome, never a lost-streak message
	# (RESEARCH.md S8).
	var returning := streak == 0 and last >= 0 and last < now - 1
	# The modes (Joseph, 2026-12-30: the daily challenge is one mode, not the
	# main menu; tapping it goes straight into today's games).
	column.add_child(_daily_block(returning, tall))
	if Streak.repairable_day(d.done, d.repaired, now) >= 0:
		column.add_child(Kit.button("Repair yesterday's streak", "Repair", start_repair, "sun"))
	var tiles := HBoxContainer.new()
	tiles.name = "Modes"
	tiles.add_theme_constant_override("separation", 20)
	tiles.add_child(Kit.tilt(_mode_tile("Practice", "gamepad", "Free play", "Any game, as much as you like", Kit.PURPLE, tall), -2.0))
	tiles.add_child(Kit.tilt(_mode_tile("Progress", "dashboard", "Progress", "Calendar and personal bests", Kit.TEAL, tall), 2.0))
	column.add_child(tiles)
	column.add_child(_big_card("Settings", "cog", "Settings", "Sound, your answers and your save", "RowLater", show_settings, 112))
	_show("menu", parts[0])


## The daily challenge: a big blue block with circles spilling over its edges,
## today's four games, and where you are. The whole block is the button.
func _daily_block(returning: bool, tall: bool) -> Button:
	var d: Dictionary = store.data
	var now := today()
	var played := _played_today()
	var plan := WorkoutSession.daily(store, now).plan
	var b := Button.new()
	b.name = "Daily"
	b.tooltip_text = "Daily challenge"
	b.theme_type_variation = "Plain"
	for state in ["normal", "hover", "pressed", "hover_pressed", "disabled"]:
		b.add_theme_stylebox_override(state, StyleBoxEmpty.new())
	b.custom_minimum_size.y = 540 if tall else 260
	b.size_flags_vertical = Control.SIZE_EXPAND_FILL if tall else Control.SIZE_FILL
	b.clip_contents = true
	b.pressed.connect(show_workout)
	var fill := Kit.GOOD if played >= 4 else Kit.PRIMARY
	var bg := Panel.new()
	bg.add_theme_stylebox_override("panel", Kit.box(fill, fill.darkened(0.3), 10, 0, 44))
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(bg)
	# Two soft circles, cut off by the block's edge.
	for blob in [[Vector2(1, 0), Vector2(-230, -130), 360, fill.lightened(0.08) if played < 4 else fill.darkened(0.1)], [Vector2(0, 1), Vector2(-100, -190), 270, fill.darkened(0.12)]]:
		var c := Panel.new()
		c.add_theme_stylebox_override("panel", Kit.box(blob[3], Color.TRANSPARENT, 0, 0, blob[2] / 2))
		c.anchor_left = blob[0].x
		c.anchor_right = blob[0].x
		c.anchor_top = blob[0].y
		c.anchor_bottom = blob[0].y
		c.offset_left = blob[1].x
		c.offset_top = blob[1].y
		c.offset_right = blob[1].x + blob[2]
		c.offset_bottom = blob[1].y + blob[2]
		c.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(c)
	var m := MarginContainer.new()
	m.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	m.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for side in ["left", "top", "right", "bottom"]:
		m.add_theme_constant_override("margin_" + side, 38)
	b.add_child(m)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	m.add_child(v)
	var kicker := Kit.label("WELCOME BACK" if returning else "DAILY CHALLENGE", "Kicker")
	kicker.theme_type_variation = "OnColor"
	kicker.add_theme_font_size_override("font_size", Kit.SMALL)
	v.add_child(kicker)
	var title := "Today's four games"
	if played >= 4:
		title = "All four played"
	var heading := Kit.label(title, "WelcomeBack" if returning else "DailyTitle")
	heading.theme_type_variation = "OnColor"
	heading.add_theme_font_size_override("font_size", 54 if tall else 40)
	v.add_child(heading)
	var line := "Four short games, one after another"
	if played >= 4:
		line = "Tap to see today's results"
	elif played > 0 or (d.progress.get("kind", "") == "daily" and int(d.progress.get("day", -1)) == now):
		line = "Carry on: %d of 4 played" % played
	var state := Kit.label(line, "State")
	state.theme_type_variation = "OnColor"
	state.add_theme_font_size_override("font_size", Kit.BODY - 2)
	v.add_child(state)
	# How far through today's four: one bar in four parts.
	var steps := HBoxContainer.new()
	steps.name = "DailySteps"
	steps.mouse_filter = Control.MOUSE_FILTER_IGNORE
	steps.add_theme_constant_override("separation", 10)
	for i in range(plan.size()):
		var seg := Panel.new()
		seg.custom_minimum_size = Vector2(0, 16)
		seg.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		seg.mouse_filter = Control.MOUSE_FILTER_IGNORE
		seg.add_theme_stylebox_override("panel", Kit.box(Color(1, 1, 1, 1.0 if i < played else 0.3), Color.TRANSPARENT, 0, 0, 8))
		steps.add_child(seg)
	v.add_child(Kit.gap(6))
	v.add_child(steps)
	if tall:
		# What's new today, since the four games are the same each day.
		v.add_child(Kit.gap(14))
		v.add_child(_today_preview(plan, played))
		v.add_child(Kit.spacer())
		v.add_child(_week_row(fill))
	v.add_child(Kit.spacer())
	var cta := PanelContainer.new()
	cta.name = "DailyGo"
	cta.size_flags_horizontal = Control.SIZE_SHRINK_END
	cta.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cta.add_theme_stylebox_override("panel", Kit.box(Color.WHITE, fill.lightened(0.55), 8, 0, 40))
	var go_text := "Start  →"
	if played >= 4:
		go_text = "See results"
	elif line.begins_with("Carry on"):
		go_text = "Carry on  →"
	var go := Kit.label(go_text, "DailyGoText")
	go.autowrap_mode = TextServer.AUTOWRAP_OFF
	go.theme_type_variation = "Strong"
	go.add_theme_color_override("font_color", fill.darkened(0.1))
	go.add_theme_font_size_override("font_size", 34)
	cta.add_child(go)
	v.add_child(cta)
	return b


## Today's word and today's lesson on white cards. The lesson shows only
## before it's played, because the next one is picked once it's done.
const LESSONS_ROUND := preload("res://scripts/rounds/lessons_round.gd")


func _today_preview(plan: Array, played: int) -> Control:
	var row := HBoxContainer.new()
	row.name = "Today"
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_constant_override("separation", 14)
	var word := Content.word_for_day(today())
	if not word.is_empty():
		row.add_child(_preview_card("TodayWord", "Today's word", str(word.word)))
	for i in range(plan.size()):
		if plan[i].game == "lesson" and i >= played:
			var reviews: Dictionary = store.data.review
			var l: Dictionary = LESSONS_ROUND.next_lesson(reviews.get(plan[i].area, {}))
			if not l.is_empty():
				var title: String = l.title + ("" if l.get("approved", false) else " [Draft]")
				row.add_child(_preview_card("TodayLesson", "Today's lesson", title))
	return row


func _preview_card(node_name: String, caption: String, text: String) -> PanelContainer:
	var p := PanelContainer.new()
	p.name = node_name
	p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style := Kit.box(Color.WHITE, Color.TRANSPARENT, 0, 0, 26)
	style.content_margin_left = 20
	style.content_margin_right = 20
	style.content_margin_top = 14
	style.content_margin_bottom = 16
	p.add_theme_stylebox_override("panel", style)
	var v := VBoxContainer.new()
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_theme_constant_override("separation", 2)
	p.add_child(v)
	var c := Kit.small(caption, "Caption")
	v.add_child(c)
	var t := Kit.label(text, "Text")
	t.theme_type_variation = "Strong"
	t.add_theme_font_size_override("font_size", 34 if node_name == "TodayWord" else Kit.BODY)
	v.add_child(t)
	return p


## This week, Sunday to Saturday, on the daily block: a tick on each day
## trained, a circle on a repaired day, a yellow ring round today.
func _week_row(fill: Color) -> Control:
	var now := today()
	var weekday := Day.weekday(now)
	var done := {}
	for x in store.data.done:
		done[int(x)] = true
	var repaired := {}
	for x in store.data.repaired:
		repaired[int(x)] = true
	var box := VBoxContainer.new()
	box.name = "Week"
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_theme_constant_override("separation", 10)
	var heading := Kit.label("This week", "WeekHeading")
	heading.theme_type_variation = "OnColor"
	heading.add_theme_font_size_override("font_size", Kit.SMALL)
	box.add_child(heading)
	var row := HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_constant_override("separation", 6)
	box.add_child(row)
	var letters := ["S", "M", "T", "W", "T", "F", "S"]
	for i in range(7):
		var day := now - weekday + i
		var col := VBoxContainer.new()
		col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		col.mouse_filter = Control.MOUSE_FILTER_IGNORE
		col.add_theme_constant_override("separation", 6)
		var letter := Kit.label(letters[i], "Weekday")
		letter.theme_type_variation = "OnColor"
		letter.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		letter.autowrap_mode = TextServer.AUTOWRAP_OFF
		letter.add_theme_font_size_override("font_size", Kit.SMALL)
		col.add_child(letter)
		var trained := done.has(day)
		var mended := repaired.has(day)
		var circle := PanelContainer.new()
		circle.custom_minimum_size = Vector2(68, 68)
		circle.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		circle.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var face := Color.WHITE if trained or mended else Color(1, 1, 1, 0.22)
		var ring := 5 if day == now else 0
		circle.add_theme_stylebox_override("panel", Kit.box(face, Kit.SUN, ring, ring, 34))
		var mark := Kit.label("✓" if trained else ("○" if mended else ""), "DayMark")
		mark.theme_type_variation = "Strong"
		mark.add_theme_color_override("font_color", fill.darkened(0.1))
		mark.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		mark.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		mark.autowrap_mode = TextServer.AUTOWRAP_OFF
		circle.add_child(mark)
		col.add_child(circle)
		row.add_child(col)
	return box


## A colour tile for a mode: a picture on a white circle, the name, a line.
func _mode_tile(node_name: String, picture: String, title_text: String, line: String, colour: Color, tall: bool) -> Button:
	var b := Button.new()
	b.name = node_name
	b.tooltip_text = title_text
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.custom_minimum_size.y = 300 if tall else 150
	for state in ["normal", "hover", "disabled"]:
		b.add_theme_stylebox_override(state, Kit.box(colour, colour.darkened(0.3), 10, 0, 40))
	var pressed := Kit.box(colour, colour.darkened(0.3), 3, 0, 40)
	b.add_theme_stylebox_override("pressed", pressed)
	b.add_theme_stylebox_override("hover_pressed", pressed)
	b.pressed.connect({"Practice": show_practice, "Progress": show_progress}[node_name])
	var m := MarginContainer.new()
	m.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	m.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for side in ["left", "top", "right"]:
		m.add_theme_constant_override("margin_" + side, 26)
	m.add_theme_constant_override("margin_bottom", 30)
	b.add_child(m)
	var v := VBoxContainer.new()
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_theme_constant_override("separation", 4)
	m.add_child(v)
	if tall:
		var circle := PanelContainer.new()
		circle.custom_minimum_size = Vector2(120, 120)
		circle.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		circle.mouse_filter = Control.MOUSE_FILTER_IGNORE
		circle.add_theme_stylebox_override("panel", Kit.box(Color.WHITE, Color.TRANSPARENT, 0, 0, 60))
		var cc := CenterContainer.new()
		cc.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cc.add_child(Kit.icon(picture, 78))
		circle.add_child(cc)
		v.add_child(circle)
	v.add_child(Kit.spacer())
	var t := Kit.label(title_text, "Name")
	t.theme_type_variation = "OnColor"
	t.add_theme_font_size_override("font_size", 40)
	v.add_child(t)
	var l := Kit.label(line, "State")
	l.theme_type_variation = "OnColor"
	l.add_theme_font_size_override("font_size", Kit.SMALL)
	v.add_child(l)
	return b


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
func _big_card(node_name: String, picture: String, title_text: String, line: String, variation: String, action: Callable, height: int = 150) -> Button:
	var row := Button.new()
	row.name = node_name
	row.tooltip_text = title_text
	row.theme_type_variation = variation
	row.custom_minimum_size.y = height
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


func _played_today() -> int:
	if store.data.done.has(today()):
		return 4
	return WorkoutSession.daily(store, today()).index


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
	_intro_for = -1
	if store.data.done.has(today()):
		_show_results("Today's results", _results_for(today(), "daily"), "daily")
		return
	session = WorkoutSession.daily(store, today())
	play()


func start_repair() -> void:
	_intro_for = -1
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
	# Before each game of a workout: a calm screen in the game's colour that
	# says which game is next and what to do (a short pause between games,
	# Uncommon Sense Teaching ch. 3). Not when picking up mid-round.
	if session.kind != "practice" and not instant_rounds and _intro_for != session.index and session.partial.is_empty():
		_show_intro(step)
		return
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
	var bar_fill := Kit.box(Kit.game_color(step.game), Color.TRANSPARENT, 0, 0, 13)
	bar_fill.content_margin_top = 0
	bar_fill.content_margin_bottom = 0
	bar.add_theme_stylebox_override("fill", bar_fill)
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


var _intro_for := -1


## "Game 2 of 4": the game's picture in a big white circle on its colour.
func _show_intro(step: Dictionary) -> void:
	var game: String = step.game
	var colour := Kit.game_color(game)
	var ink := Kit.on_game(game)
	var root_c := Control.new()
	root_c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var bg := ColorRect.new()
	bg.color = colour
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# The colour reaches past the frame's margins to the screen's edges.
	bg.offset_left = -200
	bg.offset_top = -200
	bg.offset_right = 200
	bg.offset_bottom = 200
	root_c.add_child(bg)
	var v := VBoxContainer.new()
	v.name = "Column"
	v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	v.add_theme_constant_override("separation", 18)
	root_c.add_child(v)
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 18)
	var stop := Kit.button("✕", "Stop", _leave_round, "quiet")
	stop.custom_minimum_size = Vector2(88, 88)
	stop.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	stop.add_theme_font_size_override("font_size", 44)
	for state in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		stop.add_theme_color_override(state, ink)
	stop.tooltip_text = "Stop"
	top.add_child(stop)
	var segs := HBoxContainer.new()
	segs.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	segs.add_theme_constant_override("separation", 10)
	for i in range(session.plan.size()):
		var a := 1.0 if i < session.index else (0.7 if i == session.index else 0.28)
		var seg := Panel.new()
		seg.custom_minimum_size = Vector2(0, 18)
		seg.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		seg.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		seg.add_theme_stylebox_override("panel", Kit.box(Color(ink, a), Color.TRANSPARENT, 0, 0, 9))
		segs.add_child(seg)
	top.add_child(segs)
	v.add_child(top)
	v.add_child(Kit.spacer())
	var tall := get_viewport().get_visible_rect().size.y >= 1100
	var side := 340 if tall else 170
	var stage := CenterContainer.new()
	var ripple := PanelContainer.new()
	ripple.custom_minimum_size = Vector2(side + 150, side + 150)
	ripple.add_theme_stylebox_override("panel", Kit.box(Color(1, 1, 1, 0.13), Color.TRANSPARENT, 0, 0, (side + 150) / 2))
	var inner := CenterContainer.new()
	ripple.add_child(inner)
	var circle := PanelContainer.new()
	circle.custom_minimum_size = Vector2(side, side)
	circle.add_theme_stylebox_override("panel", Kit.box(Color.WHITE, Color.TRANSPARENT, 0, 0, side / 2))
	var cc := CenterContainer.new()
	cc.add_child(Kit.icon(Kit.GAME_ART.get(game, "light-bulb"), int(side * 0.66)))
	circle.add_child(cc)
	inner.add_child(circle)
	stage.add_child(ripple)
	v.add_child(stage)
	var count := Kit.label(("GAME %d OF %d" % [session.index + 1, session.plan.size()]) if session.plan.size() > 1 else "", "IntroCount")
	count.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	count.theme_type_variation = "Strong"
	count.add_theme_color_override("font_color", ink)
	v.add_child(count)
	var name_label := Kit.label(Names.game(game), "IntroName")
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_label.theme_type_variation = "Huge"
	name_label.add_theme_color_override("font_color", ink)
	v.add_child(name_label)
	var how := Kit.label(str(INTRO_LINES.get(game, "")), "IntroLine")
	how.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	how.add_theme_color_override("font_color", ink)
	v.add_child(how)
	v.add_child(Kit.spacer())
	var go := Kit.button("Start", "Start", func():
		_intro_for = session.index
		play())
	go.add_theme_color_override("font_color", colour.darkened(0.15) if game != "lesson" else Kit.INK)
	go.add_theme_color_override("font_hover_color", colour.darkened(0.15) if game != "lesson" else Kit.INK)
	go.add_theme_color_override("font_focus_color", colour.darkened(0.15) if game != "lesson" else Kit.INK)
	go.custom_minimum_size.y = 112
	go.add_theme_font_size_override("font_size", 40)
	v.add_child(go)
	_show("intro", root_c)


const INTRO_LINES := {
	"sequence": "Watch the tiles light up, then tap them in the same order.",
	"find": "Find each country on the map. Pinch to zoom.",
	"word": "Meet today's word, then answer a few questions.",
	"lesson": "Take a guess, read a few short cards, then two questions.",
}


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
		var game := str(r.get("game", ""))
		var ink := Kit.on_game(game)
		var c := Kit.colour_card(Kit.game_color(game), "ResultCard%d" % number)
		var row: HBoxContainer = c[1]
		row.add_child(Kit.icon_circle(Kit.GAME_ART.get(game, "light-bulb"), 84))
		var words := VBoxContainer.new()
		words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		words.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		words.add_theme_constant_override("separation", 2)
		words.add_child(Kit.coloured(Names.area(r.area), "Result%d" % number, ink))
		var recent := WorkoutSession.recent_percent(store.data.results, r.area, int(r.day))
		if recent >= 0.0 and kind != "practice":
			var avg := Kit.coloured("Recent average: %d%%" % roundi(recent * 100.0), "Recent%d" % number, ink, "Small")
			words.add_child(avg)
		row.add_child(words)
		var score := Kit.coloured("%d of %d" % [int(r.score), int(r.max)], "Score%d" % number, ink, "Title")
		score.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		score.autowrap_mode = TextServer.AUTOWRAP_OFF
		score.size_flags_horizontal = Control.SIZE_SHRINK_END
		score.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(score)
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
		column.add_child(Kit.primary("Back to menu", "Back", show_menu))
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
			row.add_child(_practice_tile(game))
			var info := Kit.button("About", "Info_" + game, show_info.bind(game), "quiet")
			info.custom_minimum_size.x = 120
			info.size_flags_horizontal = Control.SIZE_SHRINK_END
			row.add_child(info)
			column.add_child(row)
	column.add_child(Kit.spacer())
	column.add_child(Kit.primary("Back", "Back", show_menu))
	_show("practice", parts[0])


## A game in its colour on the Free play list: its picture and its name.
func _practice_tile(game: String) -> Button:
	var colour := Kit.game_color(game)
	var b := Button.new()
	b.name = "Play_" + game
	b.tooltip_text = Names.game(game)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.custom_minimum_size.y = 128
	for state in ["normal", "hover", "disabled", "focus"]:
		b.add_theme_stylebox_override(state, Kit.box(colour, colour.darkened(0.3), 8, 0, Kit.RADIUS))
	var pressed := Kit.box(colour, colour.darkened(0.3), 3, 0, Kit.RADIUS)
	b.add_theme_stylebox_override("pressed", pressed)
	b.add_theme_stylebox_override("hover_pressed", pressed)
	b.pressed.connect(start_practice.bind(game))
	var m := MarginContainer.new()
	m.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	m.mouse_filter = Control.MOUSE_FILTER_IGNORE
	m.add_theme_constant_override("margin_left", 18)
	m.add_theme_constant_override("margin_right", 18)
	m.add_theme_constant_override("margin_bottom", 8)
	b.add_child(m)
	var h := HBoxContainer.new()
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_theme_constant_override("separation", 18)
	m.add_child(h)
	h.add_child(Kit.icon_circle(Kit.GAME_ART.get(game, "light-bulb"), 84))
	var t := Kit.coloured(Names.game(game), "Name", Kit.on_game(game))
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	t.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	t.add_theme_font_size_override("font_size", 34)
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_child(t)
	return b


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
	for pair in [["Streak", current, Kit.SUN, Kit.INK], ["Best", best, Kit.PURPLE, Color.WHITE], ["Days", d.done.size(), Kit.TEAL, Color.WHITE]]:
		var c := Kit.colour_card(pair[2], "Stat_" + pair[0])
		var inside := VBoxContainer.new()
		inside.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		inside.add_theme_constant_override("separation", 0)
		c[1].add_child(inside)
		var number := Kit.coloured(str(pair[1]), "Value", pair[3], "Title")
		number.autowrap_mode = TextServer.AUTOWRAP_OFF
		number.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		number.add_theme_font_size_override("font_size", 56)
		inside.add_child(number)
		var caption := Kit.coloured(pair[0], "Caption", pair[3], "Small")
		caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		caption.autowrap_mode = TextServer.AUTOWRAP_OFF
		inside.add_child(caption)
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
		var area_game: String = Catalog.by_area().get(area, [""])[0]
		var bar_fill := Kit.box(Kit.game_color(area_game), Color.TRANSPARENT, 0, 0, 11)
		bar_fill.content_margin_top = 0
		bar_fill.content_margin_bottom = 0
		bar.add_theme_stylebox_override("fill", bar_fill)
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
