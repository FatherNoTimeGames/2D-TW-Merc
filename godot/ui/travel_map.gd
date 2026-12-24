extends "res://ui/chart.gd"

signal town_chosen(id: int)
const Trip = preload("res://world/company_trip.gd")
const GROUND := -1
const HERO := -2
const TYPE_SIZE := 17
var trip: Trip
var labels: Dictionary[int, Rect2] = {}
var hover := GROUND
var terrain_pixel_budget := 3686400.0
var keep_mask := BitMap.new()
var hero_mask := BitMap.new()

func _ready() -> void:
	super()
	get_viewport().size_changed.connect(queue_redraw)
	max_zoom = 8.0
	scene.traveler_limit = 112.0
	mouse_exited.connect(func(): highlight(GROUND))

func begin(map: Landscape, company: Trip) -> void:
	trip = company
	display(trip.region, map, trip)
	labels.clear()
	hover = GROUND
	# Read each silhouette once. Higher resolution replacements keep the same
	# ground anchors, and transparent corners stay available for ground orders.
	_mask(keep_mask, scene.keeps[0].texture)
	_mask(hero_mask, scene.traveler.texture)
	sync_visit()

func _mask(mask: BitMap, texture: Texture2D) -> void:
	var image := texture.get_image()
	if image != null and not image.is_empty():
		mask.create_from_image_alpha(image, 0.1)

func _render_scale() -> float:
	# The UI uses logical units. The map viewport can use the display's pixels.
	var native_scale := get_viewport().get_stretch_transform().get_scale().x
	return minf(native_scale, sqrt(terrain_pixel_budget / (size.x * size.y)))

func sync_visit() -> void:
	scene.traveler.visible = trip.inside == Trip.OUTSIDE
	hover = GROUND
	queue_redraw()

func _sprite_box(foot: Vector2, texture: Texture2D, height: float) -> Rect2:
	var extent := texture.get_size() * (height / texture.get_height())
	return Rect2(foot - Vector2(extent.x * 0.5, height), extent)

func hero_box() -> Rect2:
	return _sprite_box(screen(trip.position()), scene.traveler.texture, scene.traveler_height(scale_per_tile()))

func keep_box(id: int) -> Rect2:
	var keep := scene.keeps[id]
	var height := keep.pixel_size * keep.texture.get_height() * scale_per_tile()
	return _sprite_box(screen(region.towns[id].pos), keep.texture, height)

func _hits(at: Vector2, box: Rect2, mask: BitMap) -> bool:
	if not box.has_point(at):
		return false
	if mask.get_size() == Vector2i.ZERO:
		return true
	var uv := (at - box.position) / box.size
	return mask.get_bitv(Vector2i(uv * Vector2(mask.get_size())).min(mask.get_size() - Vector2i.ONE))

func target_at(at: Vector2) -> int:
	# Only names that survived overlap suppression are clickable.
	for id in labels:
		if labels[id].has_point(at):
			return id
	if trip.inside == Trip.OUTSIDE:
		if at.distance_to(screen(trip.position())) <= 10 or _hits(at, hero_box(), hero_mask):
			return HERO
	for id in region.towns.size():
		if at.distance_to(screen(region.towns[id].pos)) <= 5 or _hits(at, keep_box(id), keep_mask):
			return id
	return GROUND

func highlight(target: int) -> void:
	if target != hover:
		hover = target
		queue_redraw()

func _tap(at: Vector2) -> void:
	if not Rect2(Vector2.ZERO, size).has_point(at):
		return
	var target := target_at(at)
	match target:
		HERO:
			selected.emit()
		GROUND:
			picked.emit(pitch.pick(landscape, (at - size * 0.5) / scale_per_tile() + center))
		_:
			town_chosen.emit(target)

func _gui_input(event: InputEvent) -> void:
	if not trip or event.device == InputEvent.DEVICE_ID_EMULATION:
		return
	if event is InputEventMouseMotion and pointers.is_empty():
		highlight(target_at(event.position))
	if event is InputEventScreenTouch and event.pressed:
		highlight(target_at(event.position))
	if event is InputEventMagnifyGesture or (event is InputEventMouseButton and event.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]):
		dragged = true
	if event is InputEventPanGesture:
		dragged = true
		follow = false
		center += event.delta * 20.0 / scale_per_tile()
		_clamp_camera()
	super(event)
	if dragged or (event is InputEventScreenTouch and not event.pressed):
		highlight(GROUND)

func _towns() -> void:
	labels.clear()
	var busy: Array[Rect2] = []
	if trip.inside == Trip.OUTSIDE:
		busy.append(hero_box().grow(5))
		if hover == HERO:
			draw_arc(screen(trip.position()), 13, 0, TAU, 32, CREAM, 2)
	for id in region.towns.size():
		busy.append(keep_box(id))
	var font := get_theme_default_font()
	var area := Rect2(Vector2.ZERO, size)
	for id in region.towns.size():
		var town: Dictionary = region.towns[id]
		var at := screen(town.pos).round()
		var flag := Color(Region.FLAGS[town.realm])
		var lit := id == hover or id == trip.inside or id == trip.bound_for
		if not area.grow(64).has_point(at):
			continue
		draw_circle(at, 5, DARK)
		draw_circle(at, 3, GOLD if lit else flag)
		var width := ceilf(font.get_string_size(town.title, HORIZONTAL_ALIGNMENT_LEFT, -1, TYPE_SIZE).x) + 23
		var x := clampf(at.x - width / 2, 3, size.x - width - 3)
		for y in [at.y + 10, keep_box(id).position.y - 35]:
			var box := Rect2(roundf(x), roundf(y), width, 28)
			if not area.encloses(box) or busy.any(func(rect): return rect.intersects(box)):
				continue
			labels[id] = box
			busy.append(box.grow(3))
			draw_rect(box, DARK)
			draw_rect(Rect2(box.position, Vector2(5, box.size.y)), flag)
			if lit:
				draw_rect(box, GOLD, false, 2)
			draw_string(font, box.position + Vector2(12, 20), town.title,
				HORIZONTAL_ALIGNMENT_LEFT, -1, TYPE_SIZE, GOLD if lit else CREAM)
			break
