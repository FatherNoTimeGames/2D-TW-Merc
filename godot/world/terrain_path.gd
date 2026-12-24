extends RefCounted

# Cell centers are integers. The route can start and end anywhere in a cell.
# Split a line only to measure the time spent on each surface.
class Leg:
	var end: Vector2
	var cell: Vector2i
	var minutes: float

	func _init(point: Vector2, surface: Vector2i, time: float) -> void:
		end = point
		cell = surface
		minutes = time

var graph: AStarGrid2D
var pace: float

func _init(grid: AStarGrid2D, minutes_per_tile: float) -> void:
	graph = grid
	pace = minutes_per_tile

static func cell_at(p: Vector2) -> Vector2i:
	return Vector2i((p + Vector2(0.5, 0.5)).floor())

func _open(p: Vector2i) -> bool:
	return graph.is_in_boundsv(p) and not graph.is_point_solid(p)

# Walk the line in order of vertical and horizontal grid crossings. For a
# corner crossing both shoulders must be land, just as for the A* search.
func trace(a: Vector2, b: Vector2, record: Variant = null, budget := INF) -> float:
	var cell := cell_at(a)
	var goal := cell_at(b)
	if not _open(cell) or not _open(goal):
		return INF
	var delta := b - a
	var step := Vector2i(delta.sign())
	var length := delta.length()
	var t := 0.0
	var total := 0.0
	while true:
		var tx := (cell.x + step.x * 0.5 - a.x) / delta.x if cell.x != goal.x else INF
		var ty := (cell.y + step.y * 0.5 - a.y) / delta.y if cell.y != goal.y else INF
		var next := minf(1.0, minf(tx, ty))
		if next > t and length > 0.0:
			var duration := (next - t) * length * graph.get_point_weight_scale(cell) * pace
			total += duration
			# All travel factors are at least one. Stop timing a candidate
			# once even full speed for the rest of the line would lose.
			if total + (1.0 - next) * length * pace > budget:
				return INF
			if record != null:
				record.append(Leg.new(b if next == 1.0 else a.lerp(b, next), cell, duration))
		if cell == goal:
			break
		if tx == ty and (not _open(cell + Vector2i(step.x, 0)) or not _open(cell + Vector2i(0, step.y))):
			return INF
		if tx <= ty:
			cell.x += step.x
		if ty <= tx:
			cell.y += step.y
		if not _open(cell):
			return INF
		t = next
	return total

func route(a: Vector2, b: Vector2, straight: bool) -> Array[Leg]:
	var legs: Array[Leg] = []
	if straight or cell_at(a) == cell_at(b):
		if not is_finite(trace(a, b, legs)):
			legs.clear()
		return legs
	var cells := graph.get_id_path(cell_at(a), cell_at(b))
	if cells.is_empty():
		return legs
	# Use the terrain-weighted corridor as a fallback. Skip intermediate
	# centers whenever a free-angle crossing costs no more than the detour.
	var points := PackedVector2Array()
	for p in cells:
		points.append(Vector2(p))
	points[0] = a
	points[-1] = b
	var times := PackedFloat64Array([0.0])
	for i in range(1, points.size()):
		times.append(times[-1] + trace(points[i-1], points[i]))
	var anchor := 0
	while anchor < points.size() - 1:
		var j := points.size() - 1
		while j > anchor + 1:
			var cost := trace(points[anchor], points[j])
			if cost <= times[j] - times[anchor] + 0.00001:
				break
			j -= 1
		trace(points[anchor], points[j], legs)
		anchor = j
	return legs
