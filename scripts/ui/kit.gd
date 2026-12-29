class_name Kit
extends RefCounted
## Builds the plain grey-box controls every screen uses. One place for sizes, so
## the accessibility floors (DESIGN.md A8) hold everywhere: body text 28 units
## (16dp or more on a phone), buttons at least 88 tall (48dp touch targets).
## No visual style is applied: the look is Joseph's call after the fun gate.

const BODY := 28
const SMALL := 24
const TITLE := 44
const BUTTON_HEIGHT := 88
const GAP := 20


static func theme(scale: float = 1.0) -> Theme:
	var t := Theme.new()
	t.default_font_size = roundi(BODY * scale)
	t.set_font_size("font_size", "Button", roundi(BODY * scale))
	t.set_font_size("font_size", "CheckButton", roundi(BODY * scale))
	t.set_font_size("font_size", "Label", roundi(BODY * scale))
	t.set_constant("separation", "VBoxContainer", GAP)
	t.set_constant("separation", "HBoxContainer", GAP)
	return t


static func title(text: String) -> Label:
	var l := label(text)
	l.add_theme_font_size_override("font_size", TITLE)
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


static func small(text: String, node_name: String = "") -> Label:
	var l := label(text, node_name)
	l.add_theme_font_size_override("font_size", SMALL)
	return l


static func button(text: String, node_name: String, action: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.name = node_name
	b.custom_minimum_size = Vector2(0, BUTTON_HEIGHT)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	b.pressed.connect(action)
	return b


static func toggle(text: String, node_name: String, on: bool, action: Callable) -> CheckButton:
	var c := CheckButton.new()
	c.text = text
	c.name = node_name
	c.button_pressed = on
	c.custom_minimum_size = Vector2(0, BUTTON_HEIGHT)
	c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	c.toggled.connect(action)
	return c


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
