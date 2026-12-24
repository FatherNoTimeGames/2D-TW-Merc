extends RefCounted

# Paint a continuous channel over the simulation's discrete river cells.
# Distances below are in texture pixels, independent of the display zoom.
const Region = preload("res://world/region.gd")
const TILE := Region.TILE
var image: Image
var colors: Array[Color]
var banks := {}
var springs := {}
var falls: Array[PackedVector2Array] = []
var glitter := PackedVector2Array()

func paint(region: Region, canvas: Image, palette: Array[Color], elevation: Callable) -> void:
	banks.clear()
	springs.clear()
	glitter.clear()
	falls.clear()
	image = canvas
	colors = palette
	var curves := []
	for course in region.rivers:
		curves.append(_course(region, course, elevation))
	# Paint all banks before any water, so tributaries merge cleanly.
	for layer in 3:
		for curve in curves:
			for sample in curve:
				_disk(Vector2i(sample.x, sample.y), sample.z - layer * 0.89, colors[layer])
			var source := Vector2(curve[0].x, curve[0].y)
			_disk(Vector2i(source), 6.0 - layer, colors[layer])
			_disk(Vector2i(source) + Vector2i(3, -2), 4.4 - layer, colors[layer])
			_disk(Vector2i(source) + Vector2i(-2, 1), 3.8 - layer, colors[layer])

	# Light catches the water at the lip of the pool and in the rapids.
	for point in glitter:
		image.fill_rect(Rect2i(Vector2i(point), Vector2i(2, 1)), colors[1].lightened(0.32))

	for cascade in falls:
		_waterfall(cascade)

func _waterfall(line: PackedVector2Array) -> void:
	# Opaque pixel streaks follow the generated drop. Keep the turbulence
	# at the foot in the same palette as the rest of the water.
	var foam := colors[1].lightened(0.81)
	var flow := colors[1].lightened(0.44)
	var side := Vector2i(line[0].direction_to(line[-1]).orthogonal().round())
	var pool := Vector2i(line[-1])
	_disk(pool, 3.8, colors[0])
	_disk(pool, 3.0, colors[1])
	for point in line:
		_disk(Vector2i(point), 1.6, flow)
	for i in line.size():
		var p := Vector2i(line[i])
		image.set_pixelv(p + side, foam if i % 6 < 4 else colors[1])
		if i % 5 < 3:
			image.set_pixelv(p - side, foam)
	_disk(pool, 2.0, foam)
	image.set_pixelv(pool + Vector2i(1, 1), flow)
	image.set_pixelv(pool + Vector2i(-2, -1), foam)
	image.set_pixelv(pool + Vector2i(2, 1), foam)

func _disk(center: Vector2i, radius: float, color: Color) -> void:
	if radius < 0.5:
		return
	for dy in range(-floori(radius), floori(radius) + 1):
		var span := floori(sqrt(radius * radius - dy * dy))
		image.fill_rect(Rect2i(center.x - span, center.y + dy, span * 2 + 1, 1), color)

func _pixel(cell: Vector2i) -> Vector2:
	return (Vector2(cell) + Vector2(0.5, 0.5)) * TILE

func _course(region: Region, cells: Array, elevation: Callable) -> PackedVector3Array:
	var knots := PackedVector2Array()
	springs[cells[0]] = true
	for p in cells:
		knots.append(_pixel(p))
	var end: Vector2i = cells.back()
	# A tributary already ends in water. Carry an outlet over the sand.
	if not banks.has(end):
		for step in [Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP]:
			if region.ground(end + step) == Region.SEA:
				knots.append(_pixel(end + step))
				break
	var curve := PackedVector3Array()
	var phase := float(region.settings.world_seed + cells[0].x) * 0.51
	glitter.append(knots[0] + Vector2(-2, -2))
	glitter.append(knots[0] + Vector2(1, -3))
	for j in knots.size() - 1:
		var a := knots[maxi(0, j - 1)]
		var b := knots[j]
		var c := knots[mini(j + 1, knots.size() - 1)]
		var d := knots[mini(j + 2, knots.size() - 1)]
		var tangent := a.direction_to(c)
		if not banks.has(cells[j]):
			banks[cells[j]] = Vector2(-tangent.y, tangent.x)
		var cascade := false
		if j + 1 < cells.size():
			var drop: float = elevation.call(Vector2(cells[j])) - elevation.call(Vector2(cells[j + 1]))
			cascade = drop > 0.52 * cells[j].distance_to(cells[j + 1])
		var fall := PackedVector2Array()
		for sub in range(TILE * 2 + 1):
			var t := float(sub) / (TILE * 2)
			var u := (j + t) / (knots.size() - 1)
			var at := b.cubic_interpolate(c, a, d, t)
			var wave := sin((j + t) * 1.87 + phase) * 1.75 + 0.38 * sin((j + t) * 3.55)
			at += Vector2(-tangent.y, tangent.x) * wave * smoothstep(0, 1.2, j + t) * (1.0 - smoothstep(0.85, 1.0, u))
			if (sub == 7 or sub == 12) and j % 3 == 1:
				glitter.append(at.round() - Vector2(1, 0))
			var width := 2.76 + 0.65 * u + 0.26 * cos(j + t + phase)
			if cascade:
				fall.append(at.round())
				width += 0.80
			curve.append(Vector3(roundf(at.x), roundf(at.y), width))
		if cascade:
			falls.append(fall)
	if curve.is_empty():
		curve.append(Vector3(knots[0].x, knots[0].y, 3))
	return curve

func trail_points(lane: Array) -> PackedVector2Array:
	# Route markings run along one bank. Single crossings remain fords.
	var path := PackedVector2Array()
	for i in lane.size():
		var cell: Vector2i = lane[i]
		var shift := Vector2.ZERO
		var prev: Vector2i = lane[maxi(i - 1, 0)]
		var next: Vector2i = lane[mini(i + 1, lane.size() - 1)]
		if springs.has(cell) and banks.has(cell):
			shift = banks[cell] * 9.5
		elif (springs.has(prev) and banks.has(prev)) or (springs.has(next) and banks.has(next)):
			shift = banks[prev if springs.has(prev) else next] * 7.5
		elif banks.has(cell) and (banks.has(prev) or banks.has(next)):
			shift = banks[cell] * (6.0 + 1.3 * sin(cell.x + cell.y * 2))
		path.append(_pixel(cell) + shift)
	return path
