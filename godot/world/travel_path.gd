extends "res://world/terrain_path.gd"

# A* suggests a corridor. Find the quickest combination of straight legs
# along it, including a direct crossing and every intermediate road turn.
# All shortcuts are timed on the actual terrain, just like movement.
const EPS := 0.00001
var roads: Dictionary

func _init(grid: AStarGrid2D, minutes_per_tile: float, road_cells: Dictionary) -> void:
	super(grid, minutes_per_tile)
	roads = road_cells

func route(a: Vector2, b: Vector2, straight: bool) -> Array[Leg]:
	if straight or cell_at(a) == cell_at(b):
		return super(a, b, straight)
	var corridor := graph.get_id_path(cell_at(a), cell_at(b))
	var result: Array[Leg] = []
	if corridor.is_empty():
		return result
	var points := PackedVector2Array([a])
	for cell in corridor:
		var p := Vector2(cell)
		if p != a and p != b:
			points.append(p)
	points.append(b)

	var times := PackedFloat64Array([0.0])
	var paved := PackedFloat64Array([0.0])
	var previous := PackedInt32Array([-1])
	for end in range(1, points.size()):
		var best := INF
		var best_road := 0.0
		var via := -1
		for start in range(end - 1, -1, -1):
			# Even a full-speed road cannot beat this lower bound.
			if times[start] + points[start].distance_to(points[end]) * pace > best + EPS:
				continue
			var cost := times[start] + trace(points[start], points[end], null, best - times[start] + EPS)
			if not is_finite(cost) or cost > best + EPS:
				continue
			if cost < best - EPS:
				best = cost
				via = start
				best_road = -1.0
			elif absf(cost - best) <= EPS:
				if best_road < 0:
					best_road = paved[via] + _road_length(points[via], points[end])
				var road := paved[start] + _road_length(points[start], points[end])
				if road > best_road + EPS:
					best = cost
					best_road = road
					via = start
		if via == -1:
			return result
		if best_road < 0:
			best_road = paved[via] + _road_length(points[via], points[end])
		previous.append(via)
		times.append(best)
		paved.append(best_road)

	var chain := PackedInt32Array()
	var at := points.size() - 1
	while at > 0:
		chain.append(at)
		at = previous[at]
	chain.reverse()
	for end in chain:
		trace(points[previous[end]], points[end], result)
	return result

func _road_length(a: Vector2, b: Vector2) -> float:
	var parts: Array[Leg] = []
	trace(a, b, parts)
	var length := 0.0
	for leg in parts:
		if roads.has(leg.cell):
			length += leg.minutes / pace
	return length
