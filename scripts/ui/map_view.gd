class_name MapView
extends Control
## The world map, drawn from Natural Earth outlines (public-domain data, not art;
## tools/check_art.py lets this one script draw). Pan with a finger or the
## mouse, pinch or scroll to zoom, tap to answer. Tiny countries get a tap
## circle around their label point so they can be hit once zoomed in.

signal tapped(country_id: String)

const WIDTH := 1440.0
const LAT_TOP := 84.0
const LAT_BOTTOM := -58.0
const HEIGHT := WIDTH * (LAT_TOP - LAT_BOTTOM) / 360.0
const MAX_ZOOM := 64.0
const TAP_SLOP := 14.0
const TINY_PX := 26.0
const ASSIST_PX := 24.0
const DOT_PX := 7.0

const SEA := Color("a8d2ef")
const LAND := Color("f6efdc")
const KNOWN := Color("dbe9c6")
const BORDER := Color("8d97a3")
const TARGET := Color("15814d")
const WRONG := Color("c63d31")

## Parts of the world a round can start on, as longitude and latitude boxes
## (west, north, east, south). Region names are the ones in data/world.json.
const REGIONS := {
	"Americas": [-170.0, 72.0, -30.0, -56.0],
	"Europe": [-25.0, 71.0, 45.0, 34.0],
	"Africa": [-20.0, 38.0, 55.0, -36.0],
	"Asia": [25.0, 56.0, 150.0, -11.0],
	"Oceania": [110.0, 2.0, 180.0, -48.0],
}

static var _shapes: Array = []

var zoom := 1.0
var offset := Vector2.ZERO
var marks: Dictionary = {}   # id -> "target", "wrong" or "known"
var accepting := true
var _touches: Dictionary = {}
var _press_pos := Vector2.ZERO
var _dragged := false
var _pinch_start := 0.0
var _zoom_start := 1.0
## The part of the map that should stay in view when the box changes size.
var _view := Rect2()


static func project(lon: float, lat: float) -> Vector2:
	return Vector2((lon + 180.0) / 360.0 * WIDTH, (LAT_TOP - lat) / (LAT_TOP - LAT_BOTTOM) * HEIGHT)


## Shapes sorted smallest first, so a country inside another is hit first.
static func shapes() -> Array:
	if _shapes.is_empty():
		for c in Content.world().get("countries", []):
			var rings: Array[PackedVector2Array] = []
			var fills: Array[bool] = []
			var box := Rect2()
			var main_box := Rect2()
			var first := true
			for ring in c.rings:
				var pts := PackedVector2Array()
				for p in ring:
					var v := project(p[0], p[1])
					pts.append(v)
					if first:
						box = Rect2(v, Vector2.ZERO)
						first = false
					else:
						box = box.expand(v)
				if rings.is_empty():
					main_box = Rect2(pts[0], Vector2.ZERO)
					for v in pts:
						main_box = main_box.expand(v)
				rings.append(pts)
				fills.append(pts.size() >= 3 and not Geometry2D.triangulate_polygon(pts).is_empty())
			_shapes.append({"id": c.id, "name": c.name, "un": c.un, "area": float(c.area), "rings": rings, "fills": fills, "box": box, "main_box": main_box, "label": project(c.label[0], c.label[1])})
		_shapes.sort_custom(func(a, b): return a.area < b.area)
	return _shapes


static func shape(id: String) -> Dictionary:
	for s in shapes():
		if s.id == id:
			return s
	return {}


func _ready() -> void:
	clip_contents = true
	mouse_filter = Control.MOUSE_FILTER_STOP
	focus_mode = Control.FOCUS_NONE
	resized.connect(_keep_view)
	fit()


func scale_now() -> float:
	return (size.x / WIDTH) * zoom


## Whole world, centered.
func fit() -> void:
	show_rect(Rect2(0, 0, WIDTH, HEIGHT))


## Fits a part of the world (in map units) into the box, centered.
func show_rect(rect: Rect2) -> void:
	_view = rect
	_keep_view()


func _keep_view() -> void:
	if size.x <= 0 or size.y <= 0 or _view.size.x <= 0:
		return
	var base := size.x / WIDTH
	var want := minf(size.x / _view.size.x, size.y / _view.size.y)
	zoom = clampf(want / base, 1.0, MAX_ZOOM)
	offset = size / 2.0 - _view.get_center() * scale_now()
	_clamp_offset()
	queue_redraw()


## Starts on one part of the world, so small countries are big enough to tap.
func show_region(region: String) -> void:
	var b: Array = REGIONS.get(region, [])
	if b.is_empty():
		fit()
		return
	var top_left := project(b[0], b[1])
	show_rect(Rect2(top_left, project(b[2], b[3]) - top_left))


## Shows a box about `span` degrees wide (as tall as the map box allows)
## around a point, shifted up to a quarter of the box so the point is rarely
## right in the middle.
func show_around(lon: float, lat: float, span: float, r: SeededRandom) -> void:
	var aspect := size.y / size.x if size.x > 0 else 1.4
	var w := span / 360.0 * WIDTH
	var h := w * clampf(aspect, 0.6, 1.8)
	var centre := project(lon, lat)
	centre += Vector2((r.below(1000) / 1000.0 - 0.5) * 0.5 * w, (r.below(1000) / 1000.0 - 0.5) * 0.5 * h)
	show_rect(Rect2(centre - Vector2(w, h) / 2.0, Vector2(w, h)))


func _remember_view() -> void:
	if size.x > 0 and size.y > 0:
		_view = Rect2(to_map(Vector2.ZERO), size / scale_now())


func to_map(screen: Vector2) -> Vector2:
	return (screen - offset) / scale_now()


func to_screen(map_point: Vector2) -> Vector2:
	return map_point * scale_now() + offset


## Zooms in until the country is at least min_px across, centered on it.
func focus(id: String, min_px: float = 80.0) -> void:
	var s := shape(id)
	if s.is_empty() or size.x <= 0:
		return
	var extent := maxf(s.main_box.size.x, s.main_box.size.y)
	var base := size.x / WIDTH
	zoom = clampf(min_px / maxf(extent * base, 0.001), 1.0, MAX_ZOOM)
	offset = size / 2.0 - s.label * scale_now()
	_clamp_offset()
	_remember_view()
	queue_redraw()


## Which country a tap lands on. Inside an outline wins, except right on the
## dot of a country too small to see; a tap just off a coast or near a tiny
## country's dot picks the nearest label within ASSIST_PX.
func hit_test(screen_pos: Vector2) -> String:
	var p := to_map(screen_pos)
	var k := scale_now()
	var inside := ""
	for s in shapes():
		if not s.box.grow(0.5).has_point(p):
			continue
		for ring in s.rings:
			if Geometry2D.is_point_in_polygon(p, ring):
				inside = s.id
				break
		if inside != "":
			break
	var tiny := ""
	var tiny_d := INF
	var near := ""
	var near_d := INF
	for s in shapes():
		var d: float = (s.label - p).length() * k
		if d >= ASSIST_PX:
			continue
		if maxf(s.box.size.x, s.box.size.y) * k < TINY_PX and d < tiny_d:
			tiny = s.id
			tiny_d = d
		if d < near_d:
			near = s.id
			near_d = d
	if tiny != "" and (inside == "" or tiny_d < DOT_PX):
		return tiny
	if inside != "":
		return inside
	return near


func _zoom_at(screen_point: Vector2, factor: float) -> void:
	var before := to_map(screen_point)
	zoom = clampf(zoom * factor, 1.0, MAX_ZOOM)
	offset = screen_point - before * scale_now()
	_clamp_offset()
	_remember_view()
	queue_redraw()


func _clamp_offset() -> void:
	var k := scale_now()
	var w := WIDTH * k
	var h := HEIGHT * k
	offset.x = clampf(offset.x, minf(size.x - w, 0.0), maxf(0.0, size.x - w))
	offset.y = clampf(offset.y, minf(size.y - h, (size.y - h) / 2.0), maxf((size.y - h) / 2.0, 0.0))


func _pan(delta: Vector2) -> void:
	offset += delta
	_clamp_offset()
	_remember_view()
	queue_redraw()


func _tap(screen_pos: Vector2) -> void:
	if accepting:
		tapped.emit(hit_test(screen_pos))


func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		var t := event as InputEventScreenTouch
		if t.pressed:
			_touches[t.index] = t.position
			if _touches.size() == 1:
				_press_pos = t.position
				_dragged = false
			elif _touches.size() == 2:
				_pinch_start = _touch_distance()
				_zoom_start = zoom
				_dragged = true
		else:
			_touches.erase(t.index)
			if _touches.is_empty() and not _dragged:
				_tap(t.position)
		accept_event()
	elif event is InputEventScreenDrag:
		var d := event as InputEventScreenDrag
		var before: Vector2 = _touches.get(d.index, d.position)
		_touches[d.index] = d.position
		if _touches.size() >= 2:
			var mid := _touch_mid()
			if _pinch_start > 0.0:
				var target := clampf(_zoom_start * _touch_distance() / _pinch_start, 1.0, MAX_ZOOM)
				_zoom_at(mid, target / zoom)
			_pan((d.position - before) / 2.0)
		else:
			if (d.position - _press_pos).length() > TAP_SLOP:
				_dragged = true
			if _dragged:
				_pan(d.position - before)
		accept_event()
	elif event is InputEventMagnifyGesture:
		var m := event as InputEventMagnifyGesture
		_zoom_at(m.position, m.factor)
		accept_event()
	elif event is InputEventPanGesture:
		_pan(-(event as InputEventPanGesture).delta * 8.0)
		accept_event()
	elif event is InputEventMouseButton:
		var b := event as InputEventMouseButton
		if b.button_index == MOUSE_BUTTON_WHEEL_UP and b.pressed:
			_zoom_at(b.position, 1.25)
		elif b.button_index == MOUSE_BUTTON_WHEEL_DOWN and b.pressed:
			_zoom_at(b.position, 0.8)
		elif b.button_index == MOUSE_BUTTON_LEFT:
			if b.pressed:
				_press_pos = b.position
				_dragged = false
			elif not _dragged:
				_tap(b.position)
		accept_event()
	elif event is InputEventMouseMotion and (event as InputEventMouseMotion).button_mask & MOUSE_BUTTON_MASK_LEFT:
		var mm := event as InputEventMouseMotion
		if (mm.position - _press_pos).length() > TAP_SLOP:
			_dragged = true
		if _dragged:
			_pan(mm.relative)
		accept_event()


func _touch_distance() -> float:
	var pts := _touches.values()
	return (pts[0] - pts[1]).length() if pts.size() >= 2 else 0.0


func _touch_mid() -> Vector2:
	var pts := _touches.values()
	return (pts[0] + pts[1]) / 2.0 if pts.size() >= 2 else Vector2.ZERO


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), SEA)
	var k := scale_now()
	draw_set_transform(offset, 0.0, Vector2(k, k))
	var view := Rect2(to_map(Vector2.ZERO), size / k)
	for i in range(shapes().size() - 1, -1, -1):
		var s: Dictionary = shapes()[i]
		if not view.intersects(s.box.grow(1.0)):
			continue
		var mark: String = marks.get(s.id, "")
		var fill := LAND
		if mark == "target":
			fill = TARGET
		elif mark == "wrong":
			fill = WRONG
		elif mark == "known":
			fill = KNOWN
		for j in range(s.rings.size()):
			var ring: PackedVector2Array = s.rings[j]
			if s.fills[j]:
				draw_colored_polygon(ring, fill)
			var outline := ring.duplicate()
			outline.append(ring[0])
			draw_polyline(outline, BORDER if mark == "" or mark == "known" else Color.WHITE, -1.0 if mark == "" or mark == "known" else 3.0 / k)
	# Marked countries also get a ring around their label point, so a tiny one
	# can be seen at any zoom and color is never the only sign.
	for id in marks:
		if marks[id] == "target" or marks[id] == "wrong":
			var s := shape(id)
			if not s.is_empty():
				draw_arc(s.label, 16.0 / k, 0.0, TAU, 32, Color.WHITE, 5.0 / k)
				draw_arc(s.label, 16.0 / k, 0.0, TAU, 32, TARGET if marks[id] == "target" else WRONG, 2.5 / k)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
