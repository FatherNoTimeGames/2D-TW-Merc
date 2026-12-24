extends SceneTree

const Generator = preload("res://world/generator.gd")
const Settings = preload("res://world/settings.gd")
const Landforms = preload("res://view/landforms.gd")
const Region = preload("res://world/region.gd")
const Landscape = preload("res://view/landscape.gd")
const Waterways = preload("res://ui/waterways.gd")

var failures := 0
var courses := 0

func check(ok: bool, message: String) -> void:
	if not ok:
		push_error(message)
		failures += 1

func _initialize() -> void:
	var generator := Generator.new()
	_reference(generator.generate(Settings.new()))
	for s in 18:
		var settings := Settings.new()
		settings.world_seed = 97 + 503 * s
		settings.size_id = s % 3
		settings.mountains = (s / 3) % 3
		var world := generator.generate(settings)
		for level in [1, 2]:
			_check_surface(world, level)
	print("Validated %d river courses at both detail levels • %d failures" % [courses / 2, failures])
	quit(int(failures > 0))

func _check_surface(w: Region, detail: int) -> void:
	var sculpt := Landforms.new()
	var heights := sculpt.build(w, detail)
	var tag := "seed %d, detail %d" % [w.settings.world_seed, detail]
	var stride := sculpt.dims.x
	for i in heights.size():
		if heights[i] < 0.0 or heights[i] > Landforms.MAX_HEIGHT + 0.00001:
			check(false, "Height outside projection bounds on " + tag)
			break
		if i >= stride and (heights[i] - heights[i - stride]) * detail > Landforms.MAX_SLOPE + 0.00001:
			check(false, "Fold on " + tag)
			break
	for i in w.terrain.size():
		if w.terrain[i] == Region.PASS:
			var p := Vector2i(i % w.bounds.size.x, i / w.bounds.size.x)
			check(heights[(p.y * stride + p.x) * detail] <= 0.821, "Uncut pass on " + tag)
	if detail == 2:
		for road in w.paths:
			for j in range(1, road.size()):
				var mid: Vector2i = road[j - 1] + road[j]
				check(heights[mid.y * stride + mid.x] <= 0.821, "Raised road midpoint on " + tag)
	for course in w.rivers:
		courses += 1
		var last := INF
		for j in course.size():
			var cell: Vector2i = course[j]
			var step: Vector2i = cell - course[j - 1] if j else Vector2i.ZERO
			for part in range(detail - 1 if j else 0, -1, -1):
				var sample := cell * detail - step * part
				var h := heights[sample.y * stride + sample.x]
				check(h <= last + 0.00001, "Uphill channel on " + tag)
				last = h

func _reference(w: Region) -> void:
	var before := w.terrain.duplicate()
	var map := Landscape.new(w)
	var spring := Vector2i(55, 43)
	check(w.terrain == before and w.rivers[0][0] == spring, "Seed 53 travel geography")
	check(map.relief == Landforms.new().build(w, 2), "Seed replay")
	var west := map.elevation(Vector2(38, 44))
	var basin := map.elevation(spring)
	check(west > basin + 1.0, "Distinct summit and basin")
	var water := Waterways.new()
	var ink: Array[Color] = [Color.DARK_GREEN, Color.TEAL, Color.BLUE]
	var blank := Image.create_empty(map.albedo.get_width(), map.albedo.get_height(), false, Image.FORMAT_RGBA8)
	water.paint(w, blank, ink, map.elevation)
	check(water.falls.size() == 3, "Seed 53 falls at sharp drops")
	var flat := Waterways.new()
	flat.paint(w, blank, ink, func(_p): return 0.4)
	check(flat.falls.is_empty(), "No falls in level water")
	var center := spring * Region.TILE + Vector2i(4, 4)
	check(blank.get_pixelv(center) == Color.BLUE and blank.get_pixelv(center + Vector2i(-6, -6)).a == 0, "Round pool")
	for lane in w.lanes:
		if lane.has(spring):
			var shifted := water.trail_points(lane)
			check(shifted[lane.find(spring)].distance_to(center) > 6.0, "Trail clears spring")
			return
	check(false, "Missing seed 53 headwater trail")
