class_name Kit
extends RefCounted
## The look of OpenMind, in one place: colors, type, shapes and the controls
## every screen is built from. Joseph's direction (2026-12-30): "think
## Duolingo, no ai generated assets", then "Def the #1" for Bold shapes: warm
## paper, big rounded colour blocks, a colour for each game, chunky buttons
## with a pressable edge, clear green and red feedback, the Fredoka typeface
## and public domain pictures. Sizes keep the accessibility
## floors (DESIGN.md A8): body text 28 units or more, touch targets 88 or more
## (48dp on a phone), text contrast 4.5:1 or better (tools/check_contrast.py).

const BODY := 30
const SMALL := 24
const TITLE := 46
const HUGE := 68
const BUTTON_HEIGHT := 96
const GAP := 20
const RADIUS := 30
const EDGE := 8

const BG := Color("f7f1e3")
const SURFACE := Color("ffffff")
const LINE := Color("e5dcc6")
const INK := Color("22223b")
const MUTED := Color("55536a")
const PRIMARY := Color("2f54d6")
const PRIMARY_EDGE := Color("1f3a9e")
const PRIMARY_SOFT := Color("e6ebfb")
const GOOD := Color("15814d")
const GOOD_EDGE := Color("0e5c37")
const GOOD_SOFT := Color("e3f5ec")
const GOOD_TEXT := Color("135e3a")
const BAD := Color("c63d31")
const BAD_EDGE := Color("8f2a22")
const BAD_SOFT := Color("fce8e5")
const BAD_TEXT := Color("9a2b22")
const SUN := Color("ffd166")
const SUN_EDGE := Color("d9a520")
const SUN_SOFT := Color("fff1cc")
## A colour for each game (Bold shapes). Lessons' amber takes dark text; the
## others take white.
const GAME_COLOR := {"sequence": Color("6a4ad6"), "find": Color("0b6e6d"), "word": Color("c23b22"), "lesson": Color("f2a541")}
const AMBER := Color("f2a541")
const PURPLE := Color("6a4ad6")
const TEAL := Color("0b6e6d")
const CORAL := Color("c23b22")


## Each area has one colour, and its games share it.
const AREA_COLOR := {"memory": PURPLE, "maps": TEAL, "words": CORAL, "lessons": AMBER}


static func game_color(game: String) -> Color:
	if GAME_COLOR.has(game):
		return GAME_COLOR[game]
	return AREA_COLOR.get(Catalog.area_of(game), PRIMARY)


## Text that sits on a game's colour.
static func on_game(game: String) -> Color:
	return INK if game_color(game) == AMBER else Color.WHITE


const FONT_PATH := "res://assets/fonts/Fredoka.ttf"

static var _fonts: Dictionary = {}


## Fredoka (SIL OFL 1.1) at a given weight, with Godot's own font behind it for
## the few symbols it lacks (the check and cross marks). Fredoka runs from 300
## to 700, so the weights used across the app map onto it: 600 reads as 500, 800 and up
## as 700.
static func font(weight: int) -> Font:
	if _fonts.has(weight):
		return _fonts[weight]
	var base := load(FONT_PATH) as FontFile
	if base == null:
		return ThemeDB.fallback_font
	if base.fallbacks.is_empty() and ThemeDB.fallback_font != null:
		base.fallbacks = [ThemeDB.fallback_font]
	var v := FontVariation.new()
	v.base_font = base
	var mapped := weight - 100 if weight <= 600 else 700
	v.variation_opentype = {TextServerManager.get_primary_interface().name_to_tag("wght"): clampi(mapped, 300, 700)}
	_fonts[weight] = v
	return v


static func box(fill: Color, edge: Color = Color.TRANSPARENT, bottom: int = 0, side: int = 0, radius: int = RADIUS) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = fill
	s.set_corner_radius_all(radius)
	if edge.a > 0.0:
		s.border_color = edge
		s.border_width_left = side
		s.border_width_right = side
		s.border_width_top = side
		s.border_width_bottom = bottom
	s.content_margin_left = 24
	s.content_margin_right = 24
	s.content_margin_top = 14
	s.content_margin_bottom = 14
	s.anti_aliasing = true
	return s


## A button style family: resting on its thick bottom edge, pressed pushed
## down onto it, and a focus ring for keyboard and controller.
static func _button_type(t: Theme, type: String, fill: Color, edge: Color, text: Color, side: int) -> void:
	if type != "Button":
		t.set_type_variation(type, "Button")
	var pressed := box(fill, edge, 2, side)
	pressed.content_margin_top = 18
	pressed.content_margin_bottom = 10
	var focus := StyleBoxFlat.new()
	focus.draw_center = false
	focus.set_corner_radius_all(RADIUS + 4)
	focus.set_border_width_all(4)
	focus.border_color = INK
	focus.set_expand_margin_all(5)
	t.set_stylebox("normal", type, box(fill, edge, EDGE, side))
	t.set_stylebox("hover", type, box(fill.lerp(Color.WHITE, 0.06), edge, EDGE, side))
	t.set_stylebox("pressed", type, pressed)
	t.set_stylebox("hover_pressed", type, pressed)
	t.set_stylebox("disabled", type, box(fill, edge, EDGE, side))
	t.set_stylebox("focus", type, focus)
	for state in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color", "font_focus_color", "font_disabled_color"]:
		t.set_color(state, type, text)


static func theme(scale: float = 1.0) -> Theme:
	var t := Theme.new()
	t.default_font = font(600)
	t.default_font_size = roundi(BODY * scale)
	t.set_font_size("font_size", "Button", roundi(BODY * scale))
	t.set_font_size("font_size", "Label", roundi(BODY * scale))
	t.set_font("font", "Button", font(800))
	t.set_color("font_color", "Label", INK)
	t.set_constant("separation", "VBoxContainer", GAP)
	t.set_constant("separation", "HBoxContainer", GAP)
	t.set_constant("line_spacing", "Label", 4)
	# Buttons: white cards by default, one blue primary per screen. A toggled
	# button (a picked answer, a picked area) turns light blue.
	_button_type(t, "Button", SURFACE, LINE, INK, 2)
	t.set_stylebox("pressed", "Button", box(PRIMARY_SOFT, PRIMARY, EDGE, 3))
	t.set_stylebox("hover_pressed", "Button", box(PRIMARY_SOFT, PRIMARY, EDGE, 3))
	t.set_color("font_pressed_color", "Button", PRIMARY_EDGE)
	t.set_color("font_hover_pressed_color", "Button", PRIMARY_EDGE)
	_button_type(t, "PrimaryButton", PRIMARY, PRIMARY_EDGE, Color.WHITE, 0)
	_button_type(t, "GoodButton", GOOD, GOOD_EDGE, Color.WHITE, 0)
	_button_type(t, "BadButton", BAD, BAD_EDGE, Color.WHITE, 0)
	_button_type(t, "SunButton", SUN_SOFT, SUN_EDGE, INK, 2)
	# White buttons that sit on a coloured bar or block.
	_button_type(t, "WhiteGood", SURFACE, Color("bfe6cf"), GOOD, 0)
	_button_type(t, "WhiteBad", SURFACE, Color("f3c9c4"), BAD_TEXT, 0)
	_button_type(t, "WhitePill", SURFACE, Color("c9d4ff"), PRIMARY, 0)
	# Answer choices once you've answered: right in green, your wrong pick in red.
	_button_type(t, "ChoiceRight", GOOD_SOFT, GOOD, GOOD_TEXT, 3)
	_button_type(t, "ChoiceWrong", BAD_SOFT, BAD, BAD_TEXT, 3)
	# Memory tiles: plain, lit (yellow with a dot) and the one tapped wrong.
	_button_type(t, "Tile", SURFACE, LINE, INK, 2)
	_button_type(t, "TileLit", SUN, SUN_EDGE, INK, 2)
	_button_type(t, "TileWrong", BAD_SOFT, BAD, BAD_TEXT, 3)
	for tile in ["Tile", "TileLit", "TileWrong"]:
		t.set_font_size("font_size", tile, 72)
	# Today's path: big round steps, done in green, next in blue, later ones grey.
	# Today's list: one chunky row per game. Played in green, next in blue.
	_button_type(t, "RowNow", PRIMARY_SOFT, PRIMARY, INK, 4)
	_button_type(t, "RowDone", GOOD_SOFT, GOOD, GOOD_TEXT, 3)
	_button_type(t, "RowLater", SURFACE, LINE, INK, 2)
	for row in ["RowNow", "RowDone", "RowLater"]:
		t.set_font_size("font_size", row, roundi(34 * scale))
		t.set_constant("h_separation", row, 24)
		t.set_constant("icon_max_width", row, 96)
	# Quiet text buttons (Stop, About) for the round's top bar.
	t.set_type_variation("QuietButton", "Button")
	var quiet := box(Color.TRANSPARENT)
	quiet.content_margin_left = 12
	quiet.content_margin_right = 12
	for state in ["normal", "hover", "pressed", "hover_pressed", "disabled"]:
		t.set_stylebox(state, "QuietButton", quiet)
	t.set_stylebox("focus", "QuietButton", t.get_stylebox("focus", "Button"))
	for state in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color", "font_focus_color"]:
		t.set_color(state, "QuietButton", MUTED)
	t.set_font_size("font_size", "QuietButton", roundi((SMALL + 2) * scale))
	# Panels: cards, the answer banners and the streak chip.
	var card := box(SURFACE, LINE, EDGE, 2, 26)
	card.content_margin_left = 28
	card.content_margin_right = 28
	card.content_margin_top = 22
	card.content_margin_bottom = 22
	t.set_stylebox("panel", "PanelContainer", card)
	t.set_type_variation("Card", "PanelContainer")
	t.set_stylebox("panel", "Card", card)
	t.set_type_variation("GoodBanner", "PanelContainer")
	t.set_stylebox("panel", "GoodBanner", _banner(GOOD, GOOD_EDGE))
	t.set_type_variation("BadBanner", "PanelContainer")
	t.set_stylebox("panel", "BadBanner", _banner(BAD, BAD_EDGE))
	t.set_type_variation("AskBanner", "PanelContainer")
	t.set_stylebox("panel", "AskBanner", _banner(PRIMARY_SOFT, PRIMARY))
	t.set_type_variation("Chip", "PanelContainer")
	var chip := box(SUN_SOFT, SUN_EDGE, 4, 2, 40)
	chip.content_margin_left = 28
	chip.content_margin_right = 28
	chip.content_margin_top = 8
	chip.content_margin_bottom = 8
	t.set_stylebox("panel", "Chip", chip)
	t.set_type_variation("Plain", "PanelContainer")
	t.set_stylebox("panel", "Plain", StyleBoxEmpty.new())
	t.set_type_variation("MapFrame", "PanelContainer")
	var frame := box(Color("a8d2ef"), LINE, EDGE, 2, 26)
	frame.content_margin_left = 6
	frame.content_margin_right = 6
	frame.content_margin_top = 6
	frame.content_margin_bottom = 10
	t.set_stylebox("panel", "MapFrame", frame)
	# The coloured header on the home screen, like a chapter heading.
	t.set_type_variation("Hero", "PanelContainer")
	var hero := box(PRIMARY, PRIMARY_EDGE, EDGE, 0, 26)
	hero.content_margin_left = 28
	hero.content_margin_right = 28
	hero.content_margin_top = 20
	hero.content_margin_bottom = 20
	t.set_stylebox("panel", "Hero", hero)
	# Where Joseph's art will go: an empty frame with a label, never a drawing.
	t.set_type_variation("ArtSlot", "PanelContainer")
	var slot := box(Color("eef3fb"), Color("d7e1f3"), 4, 2, 26)
	t.set_stylebox("panel", "ArtSlot", slot)
	t.set_type_variation("Sheet", "PanelContainer")
	t.set_stylebox("panel", "Sheet", box(BG, Color.TRANSPARENT, 0, 0, 0))
	# Labels.
	t.set_type_variation("Muted", "Label")
	t.set_color("font_color", "Muted", MUTED)
	t.set_type_variation("Title", "Label")
	t.set_font("font", "Title", font(800))
	t.set_font_size("font_size", "Title", roundi(TITLE * scale))
	t.set_type_variation("Huge", "Label")
	t.set_font("font", "Huge", font(900))
	t.set_font_size("font_size", "Huge", roundi(HUGE * scale))
	t.set_type_variation("Strong", "Label")
	t.set_font("font", "Strong", font(800))
	t.set_type_variation("GoodText", "Label")
	t.set_font("font", "GoodText", font(800))
	t.set_color("font_color", "GoodText", GOOD_TEXT)
	t.set_type_variation("OnColor", "Label")
	t.set_font("font", "OnColor", font(800))
	t.set_color("font_color", "OnColor", Color.WHITE)
	t.set_type_variation("Tag", "Label")
	t.set_font("font", "Tag", font(900))
	t.set_font_size("font_size", "Tag", roundi(SMALL * scale))
	t.set_color("font_color", "Tag", PRIMARY_EDGE)
	t.set_type_variation("BadText", "Label")
	t.set_font("font", "BadText", font(800))
	t.set_color("font_color", "BadText", BAD_TEXT)
	# Progress bars: a chunky rounded track.
	var track := box(LINE, Color.TRANSPARENT, 0, 0, 12)
	track.content_margin_top = 0
	track.content_margin_bottom = 0
	var fill := box(PRIMARY, Color.TRANSPARENT, 0, 0, 12)
	fill.content_margin_top = 0
	fill.content_margin_bottom = 0
	t.set_stylebox("background", "ProgressBar", track)
	t.set_stylebox("fill", "ProgressBar", fill)
	# Scrolling: a thin grabber, no track.
	var grab := box(LINE, Color.TRANSPARENT, 0, 0, 6)
	grab.content_margin_left = 3
	grab.content_margin_right = 3
	grab.content_margin_top = 0
	grab.content_margin_bottom = 0
	for state in ["grabber", "grabber_highlight", "grabber_pressed"]:
		t.set_stylebox(state, "VScrollBar", grab)
	t.set_stylebox("scroll", "VScrollBar", StyleBoxEmpty.new())
	return t


## The answer bar: square, and drawn out past the column to both edges and
## the bottom of the screen, so it reads as one full-width bar.
static func _banner(fill: Color, edge: Color) -> StyleBoxFlat:
	var s := box(fill, edge, 0, 0, 0)
	s.border_width_top = 4
	s.content_margin_left = 4
	s.content_margin_right = 4
	s.content_margin_top = 24
	s.content_margin_bottom = 8
	s.expand_margin_left = 2000
	s.expand_margin_right = 2000
	s.expand_margin_bottom = 400
	return s


static func title(text: String, node_name: String = "") -> Label:
	var l := label(text, node_name)
	l.theme_type_variation = "Title"
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return l


static func huge(text: String, node_name: String = "") -> Label:
	var l := label(text, node_name)
	l.theme_type_variation = "Huge"
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return l


static func label(text: String, node_name: String = "") -> Label:
	var l := Label.new()
	l.text = text
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if node_name != "":
		l.name = node_name
	return l


static func strong(text: String, node_name: String = "") -> Label:
	var l := label(text, node_name)
	l.theme_type_variation = "Strong"
	return l


static func small(text: String, node_name: String = "") -> Label:
	var l := label(text, node_name)
	l.theme_type_variation = "Muted"
	l.add_theme_font_size_override("font_size", SMALL)
	return l


## A chunky button. kind: "" (white), "primary" (the one blue action on a
## screen), "good", "bad", "sun" or "quiet".
static func button(text: String, node_name: String, action: Callable, kind: String = "") -> Button:
	var b := Button.new()
	b.text = text
	b.name = node_name
	b.custom_minimum_size = Vector2(0, BUTTON_HEIGHT)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	b.theme_type_variation = {"primary": "PrimaryButton", "good": "GoodButton", "bad": "BadButton", "sun": "SunButton", "quiet": "QuietButton"}.get(kind, "")
	b.pressed.connect(action)
	return b


static func primary(text: String, node_name: String, action: Callable) -> Button:
	return button(text, node_name, action, "primary")


## A setting row: its name on the left, On or Off on the right, so the state
## is a word as well as a color.
static func toggle(text: String, node_name: String, on: bool, action: Callable) -> Button:
	var b := Button.new()
	b.name = node_name
	b.text = text
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.custom_minimum_size = Vector2(0, BUTTON_HEIGHT)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var state := Label.new()
	state.name = "State"
	state.autowrap_mode = TextServer.AUTOWRAP_OFF
	state.set_anchors_and_offsets_preset(Control.PRESET_RIGHT_WIDE)
	state.offset_left = -140
	state.offset_right = -28
	state.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	state.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	state.mouse_filter = Control.MOUSE_FILTER_IGNORE
	state.add_theme_font_override("font", font(800))
	b.add_child(state)
	var show := func(now: bool):
		state.text = "On" if now else "Off"
		state.add_theme_color_override("font_color", PRIMARY_EDGE if now else MUTED)
	show.call(on)
	b.set_meta("on", on)
	b.pressed.connect(func():
		var now: bool = not b.get_meta("on")
		b.set_meta("on", now)
		show.call(now)
		action.call(now))
	return b


## A white card with a column inside. Returns [card, column].
static func card(node_name: String = "") -> Array:
	var p := PanelContainer.new()
	p.theme_type_variation = "Card"
	p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if node_name != "":
		p.name = node_name
	var inner := VBoxContainer.new()
	inner.add_theme_constant_override("separation", 10)
	p.add_child(inner)
	return [p, inner]


## A full-screen column that scrolls when it doesn't fit.
static func page() -> Array:
	var scroll := ScrollContainer.new()
	scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var holder := MarginContainer.new()
	holder.name = "Holder"
	holder.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	holder.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.add_child(holder)
	var column := VBoxContainer.new()
	column.name = "Column"
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	column.size_flags_vertical = Control.SIZE_EXPAND_FILL
	holder.add_child(column)
	return [scroll, column]


static func spacer() -> Control:
	var c := Control.new()
	c.size_flags_vertical = Control.SIZE_EXPAND_FILL
	return c


static func gap(height: float) -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(0, height)
	return c


## Pictures: public domain (CC0) icons from small-n-flat by paomedia, made by
## hand in 2014 (assets/art/small-n-flat, CREDITS in data/credits.json).
const ART_DIR := "res://assets/art/small-n-flat/"
const GAME_ART := {"sequence": "puzzle", "find": "globe", "word": "book", "lesson": "light-bulb", "flag": "flag", "capital": "institution", "recall": "notepad", "palace": "house", "math": "calculator"}


static func picture(file: String) -> Texture2D:
	return load(ART_DIR + file + ".svg") as Texture2D


## One picture, scaled to fit a square of `side` and centred.
static func icon(file: String, side: int, node_name: String = "") -> TextureRect:
	var r := TextureRect.new()
	r.texture = picture(file)
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	r.custom_minimum_size = Vector2(side, side)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if node_name != "":
		r.name = node_name
	return r


## A soft panel holding one or more pictures in a row.
static func art(files: Array, node_name: String, height: int = 200) -> PanelContainer:
	var p := PanelContainer.new()
	p.theme_type_variation = "ArtSlot"
	p.name = node_name
	p.custom_minimum_size.y = height
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 24)
	p.add_child(row)
	var side := height - 60 if files.size() == 1 else mini(height - 70, 110)
	for f in files:
		row.add_child(icon(f, side))
	return p


## A small coloured tag above a question, naming the game.
static func tag(text: String, node_name: String = "") -> Label:
	var l := label(text.to_upper(), node_name)
	l.theme_type_variation = "Tag"
	return l


## Turns a control a few degrees around its middle, like a card laid on a
## table. Containers reset a child's rotation, so the turned control sits in a
## plain holder that takes its size.
static func tilt(c: Control, degrees: float) -> Control:
	var holder := Control.new()
	holder.name = str(c.name) + "Tilt"
	holder.size_flags_horizontal = c.size_flags_horizontal
	holder.size_flags_vertical = c.size_flags_vertical
	holder.add_child(c)
	c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var fit := func():
		holder.custom_minimum_size = c.get_combined_minimum_size()
	c.minimum_size_changed.connect(fit)
	fit.call()
	c.resized.connect(func():
		c.pivot_offset = c.size / 2.0
		c.rotation_degrees = degrees)
	return holder


## A picture on a white circle, as on the game tiles.
static func icon_circle(file: String, side: int) -> PanelContainer:
	var circle := PanelContainer.new()
	circle.custom_minimum_size = Vector2(side, side)
	circle.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	circle.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	circle.mouse_filter = Control.MOUSE_FILTER_IGNORE
	circle.add_theme_stylebox_override("panel", box(Color.WHITE, Color.TRANSPARENT, 0, 0, side / 2))
	var cc := CenterContainer.new()
	cc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cc.add_child(icon(file, int(side * 0.64)))
	circle.add_child(cc)
	return circle


## A card filled with a colour, with a darker edge underneath. Returns the
## panel and the row inside it.
static func colour_card(colour: Color, node_name: String = "") -> Array:
	var p := PanelContainer.new()
	p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var style := box(colour, colour.darkened(0.3), 8, 0, RADIUS)
	style.content_margin_left = 22
	style.content_margin_right = 26
	style.content_margin_top = 18
	style.content_margin_bottom = 22
	p.add_theme_stylebox_override("panel", style)
	if node_name != "":
		p.name = node_name
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 18)
	p.add_child(row)
	return [p, row]


## A label in a set colour.
static func coloured(text: String, node_name: String, colour: Color, variation: String = "Strong") -> Label:
	var l := label(text, node_name)
	if variation == "Small":
		l.add_theme_font_size_override("font_size", SMALL)
	else:
		l.theme_type_variation = variation
	l.add_theme_color_override("font_color", colour)
	return l
