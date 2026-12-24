extends Control

signal picked(point: Vector2)
signal selected
const Region = preload("res://world/region.gd")
const Journey = preload("res://world/journey.gd")
const Landscape = preload("res://view/landscape.gd")
const TerrainView = preload("res://view/terrain_view.gd")
const Pitch = preload("res://view/pitch.gd")
const GOLD := Color("ffcc5c")
const DARK := Color("14272c")
const CREAM := Color("fff2c6")

var region: Region
var journey: Journey
var active := false
var landscape: Landscape
var scene := TerrainView.new()
var pitch := Pitch.new()
var center: Vector2
var zoom := 1.0
var max_zoom := 5.0
var pointers := {}
var first: Vector2
var dragged := false
var follow := false
var preview := false

func _ready() -> void:
	clip_contents = true
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(scene)
	resized.connect(_clamp_camera)

func display(world: Region, map: Landscape, trip: Journey = null) -> void:
	region = world
	landscape = map
	journey = trip
	preview = trip == null
	scene.build(map, preview)
	active = not preview
	pointers.clear()
	fit()

func fit() -> void:
	zoom = 1.0
	follow = false
	center = _middle()
	queue_redraw()

func tilt(degrees: int) -> void:
	if not landscape:
		pitch.set_angle(degrees)
		return
	var anchor := pitch.pick(landscape, center)
	pitch.set_angle(degrees)
	center = pitch.project(landscape, anchor)
	if follow:
		locate()
	else:
		_clamp_camera()

func locate() -> void:
	follow = true
	center = pitch.project(landscape, journey.position())
	_clamp_camera()

func _middle() -> Vector2:
	return (Vector2(region.bounds.size) - Vector2.ONE) * Vector2(0.5, pitch.rise * 0.5)

func scale_per_tile() -> float:
	var ratio := size / (_middle() * 2 + Vector2(3, 5))
	return minf(ratio.x, ratio.y) * zoom

func screen(point: Vector2) -> Vector2:
	return size * 0.5 + (pitch.project(landscape, point) - center) * scale_per_tile()

func _clamp_camera() -> void:
	if region == null or size.x <= 0 or size.y <= 0:
		return
	var middle := _middle()
	var limit := (middle - size * 0.43 / scale_per_tile()).max(Vector2.ZERO)
	center = center.clamp(middle - limit, middle + limit)
	queue_redraw()

func magnify(ratio: float, anchor: Vector2) -> void:
	var offset := anchor - size * 0.5
	var before := offset / scale_per_tile()
	zoom = clampf(zoom * ratio, 1.0, max_zoom)
	center += before - offset / scale_per_tile()
	follow = false
	_clamp_camera()

func _tap(at: Vector2) -> void:
	# A town icon or name can cover several travel cells at overview zoom.
	# Keep the map under them addressable. Only the traveler selects itself.
	var radius := minf(15.0, scale_per_tile() * 0.45) if active else 22.0
	if at.distance_to(screen(journey.position())) <= radius:
		selected.emit()
		queue_redraw()
	elif active:
		picked.emit(pitch.pick(landscape, (at - size * 0.5) / scale_per_tile() + center))

func _contact(index: int, at: Vector2, pressed: bool, canceled: bool) -> void:
	if pressed:
		dragged = not pointers.is_empty()
		first = at
		pointers[index] = at
	elif pointers.has(index):
		pointers.erase(index)
		if not canceled and not dragged and first.distance_to(at) < 9.0:
			_tap(at)

func _slide(index: int, at: Vector2) -> void:
	if not pointers.has(index):
		return
	var previous: Vector2 = pointers[index]
	pointers[index] = at
	if not dragged and first.distance_to(at) < 9.0:
		return
	dragged = true
	follow = false
	if pointers.size() == 1:
		center -= (at - previous) / scale_per_tile()
	elif pointers.size() == 2:
		var other: Vector2 = pointers.values()[0] if pointers.keys()[1] == index else pointers.values()[1]
		var old_span := maxf(previous.distance_to(other), 1.0)
		center -= (at - previous) * 0.5 / scale_per_tile()
		magnify(at.distance_to(other) / old_span, at.lerp(other, 0.5))
	_clamp_camera()

func _gui_input(event: InputEvent) -> void:
	if preview or journey == null or event.device == InputEvent.DEVICE_ID_EMULATION:
		return
	if event is InputEventScreenTouch:
		_contact(event.index, event.position, event.pressed, event.canceled)
	elif event is InputEventScreenDrag:
		_slide(event.index, event.position)
	elif event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			_contact(-1, event.position, event.pressed, event.canceled)
		elif event.pressed and event.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
			magnify(1.25 if event.button_index == MOUSE_BUTTON_WHEEL_UP else 0.8, event.position)
	elif event is InputEventMouseMotion:
		_slide(-1, event.position)
	elif event is InputEventMagnifyGesture:
		magnify(event.factor, event.position)

func _tag_rect(town: Dictionary) -> Rect2:
	if preview:
		return Rect2()
	var w := get_theme_default_font().get_string_size(town.title, HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x + 16
	var at := screen(town.pos)
	var y := at.y + 9 if at.y < size.y - 34 else at.y - 32 - 2.7 * scale_per_tile()
	return Rect2(roundf(at.x - w * 0.5), roundf(y), ceilf(w), 22)

func _towns() -> void:
	var occupied: Array[Rect2] = []
	for town in region.towns:
		var pos := screen(town.pos).round()
		if not Rect2(Vector2.ZERO, size).grow(80).has_point(pos):
			continue
		draw_circle(pos, 4.5, DARK)
		draw_circle(pos, 2.5, Color(Region.FLAGS[town.realm]))
		var box := _tag_rect(town)
		if occupied.any(func(rect): return rect.intersects(box)):
			continue
		occupied.append(box.grow(2))
		draw_rect(box, DARK)
		draw_rect(Rect2(box.position, Vector2(4, box.size.y)), Color(Region.FLAGS[town.realm]))
		draw_string(get_theme_default_font(), box.position + Vector2(9, 16), town.title,
			HORIZONTAL_ALIGNMENT_LEFT, -1, 15, CREAM)

func _route() -> void:
	if journey.steps.is_empty():
		return
	var prev := journey.position()
	var points := PackedVector2Array([screen(prev)])
	for leg in journey.steps:
		# Follow the folds of the mesh between terrain cost boundaries.
		var samples := maxi(1, ceili(prev.distance_to(leg.end) * 5))
		for i in range(1, samples + 1):
			var next := screen(prev.lerp(leg.end, float(i) / samples))
			if next.distance_squared_to(points[-1]) > 0.0001:
				points.append(next)
		prev = leg.end
	if points.size() < 2:
		return
	draw_polyline(points, DARK, 6.0)
	draw_polyline(points, GOLD, 3.0)
	var target := points[-1]
	draw_arc(target, 10, 0, TAU, 32, DARK, 5)
	draw_arc(target, 10, 0, TAU, 32, GOLD, 2)
	draw_circle(target, 4, DARK)
	draw_circle(target, 2, CREAM)

func _render_scale() -> float:
	return 1.0

func _draw() -> void:
	if not landscape or size.x < 2 or size.y < 2:
		return
	var point := Vector2.ZERO if preview else journey.position()
	scene.frame(size, center, scale_per_tile(), point, pitch, _render_scale())
	draw_texture_rect(scene.get_texture(), Rect2(Vector2.ZERO, size), false)
	if not preview:
		_route()
		_towns()
		if not scene.traveler.visible:
			return
		var at := screen(point)
		draw_arc(at, 8, 0, TAU, 32, DARK, 5)
		draw_arc(at, 8, 0, TAU, 32, GOLD if active else CREAM, 2)
