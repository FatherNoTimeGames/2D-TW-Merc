extends Control

signal picked(cell: Vector2i)
signal selected
const Region = preload("res://world/region.gd")
const Journey = preload("res://world/journey.gd")
const Atlas = preload("res://ui/atlas.gd")
const GOLD := Color("ffcc5c")
const DARK := Color("14272c")
const CREAM := Color("fff2c6")

var region: Region
var journey: Journey
var active := false
var paper: ImageTexture
var keeps: Array[ImageTexture] = []
var hero: ImageTexture
var center: Vector2
var zoom := 1.0
var pointers := {}
var first: Vector2
var dragged := false
var follow := false
var preview := false

func _ready() -> void:
	clip_contents = true
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var art := Atlas.new()
	hero = ImageTexture.create_from_image(art.icon())
	for flag in Region.FLAGS:
		keeps.append(ImageTexture.create_from_image(art.icon(flag)))
	resized.connect(_clamp_camera)

func display(world: Region, texture: ImageTexture, trip: Journey = null) -> void:
	region = world
	paper = texture
	journey = trip
	preview = trip == null
	active = not preview
	pointers.clear()
	fit()

func fit() -> void:
	zoom = 1.0
	follow = false
	center = (Vector2(region.bounds.size) - Vector2.ONE) * 0.5
	queue_redraw()

func locate() -> void:
	follow = true
	center = journey.position()
	_clamp_camera()

func scale_per_tile() -> float:
	var ratio := size / Vector2(region.bounds.size)
	return minf(ratio.x, ratio.y) * zoom

func screen(point: Vector2) -> Vector2:
	return size * 0.5 + (point - center) * scale_per_tile()

func _clamp_camera() -> void:
	if region == null or size.x <= 0 or size.y <= 0:
		return
	var middle := (Vector2(region.bounds.size) - Vector2.ONE) * 0.5
	var limit := (middle - size * 0.43 / scale_per_tile()).max(Vector2.ZERO)
	center = center.clamp(middle - limit, middle + limit)
	queue_redraw()

func magnify(ratio: float, anchor: Vector2) -> void:
	var offset := anchor - size * 0.5
	var before := offset / scale_per_tile()
	zoom = clampf(zoom * ratio, 1.0, 5.0)
	center += before - offset / scale_per_tile()
	follow = false
	_clamp_camera()

func _tap(at: Vector2) -> void:
	if at.distance_to(screen(journey.position())) < 22.0:
		selected.emit()
		queue_redraw()
		return
	if not active:
		return
	for town in region.towns:
		var pos := screen(town.pos)
		if at.distance_to(pos) < 22.0 or _tag_rect(town).has_point(at):
			picked.emit(town.pos)
			return
	picked.emit(Vector2i(((at - size * 0.5) / scale_per_tile() + center).round()))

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
	var y := at.y + 17 if at.y < size.y - 44 else at.y - 56
	return Rect2(roundf(at.x - w * 0.5), roundf(y), ceilf(w), 22)

func _towns() -> void:
	var occupied: Array[Rect2] = []
	for town in region.towns:
		var pos := screen(town.pos).round()
		if not Rect2(Vector2.ZERO, size).grow(80).has_point(pos):
			continue
		var extent := (36.0 if town.capital else 29.0) * (0.7 if preview else 1.0)
		draw_circle(pos, extent * 0.42, Color("14272cb0"))
		draw_arc(pos, extent * 0.44, 0, TAU, 32, Color(Region.FLAGS[town.realm]), 3)
		draw_texture_rect(keeps[town.realm], Rect2(pos - Vector2(extent * 0.5, extent * 0.64),
			Vector2(extent, extent * 0.91)), false)
		if preview:
			continue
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
	var points := PackedVector2Array([screen(journey.position())])
	for p in journey.steps:
		points.append(screen(p))
	draw_polyline(points, DARK, 6.0)
	draw_polyline(points, GOLD, 3.0)
	for i in range(2, points.size(), 3):
		draw_circle(points[i], 3.0, CREAM)
	var target := points[points.size()-1]
	draw_arc(target, 22, 0, TAU, 48, DARK, 6)
	draw_arc(target, 22, 0, TAU, 48, GOLD, 3)

func _draw() -> void:
	if not paper:
		return
	draw_rect(Rect2(Vector2.ZERO, size), Atlas.OCEAN)
	draw_texture_rect(paper, Rect2(screen(Vector2(-0.5, -0.5)), Vector2(region.bounds.size) * scale_per_tile()), false)
	if not preview:
		_route()
	_towns()
	if not preview:
		var at := screen(journey.position()).round()
		draw_circle(at, 21, DARK)
		draw_arc(at, 19, 0, TAU, 40, GOLD if active else CREAM, 3)
		draw_texture_rect(hero, Rect2(at - Vector2(14, 15), Vector2(28, 28)), false)
