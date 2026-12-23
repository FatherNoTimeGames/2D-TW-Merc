extends RefCounted

const Region = preload("res://world/region.gd")
const Rules = preload("res://world/travel_rules.gd")
const EXPERTISE := [Region.PLAIN, Region.FOREST, Region.MOUNTAIN]
const PROFILES := ["Lowland", "Woodland", "Highland"]

var rules: Rules
var region: Region
var graph: AStarGrid2D
var profile := 0
var minutes_per_tile: float
var elapsed := 0.0
var remaining := 0.0
var moving := false
var cell: Vector2i
var steps: Array[Vector2i] = []
var fraction := 0.0

func _init(world: Region, pace: float, tuning: Rules = Rules.new()) -> void:
	rules = tuning
	region = world
	minutes_per_tile = pace
	cell = region.towns[0].pos
	graph = region.grid()
	set_profile(0)

func factor(p: Vector2i) -> float:
	if region.roads.has(p):
		return 1.0
	var ground := region.ground(p)
	var familiar: bool = ground == EXPERTISE[profile]
	if region.trails.has(p):
		return rules.familiar_trail if familiar else rules.ordinary_trail
	if familiar:
		return rules.familiar
	return [INF, rules.plains, rules.forest, rules.mountain, rules.ford][ground]

func set_profile(value: int) -> void:
	profile = value
	for y in region.bounds.size.y:
		for x in region.bounds.size.x:
			var p := Vector2i(x, y)
			if region.ground(p) != Region.SEA:
				graph.set_point_weight_scale(p, factor(p))
	if not steps.is_empty():
		plan(steps.back())

func position() -> Vector2:
	if steps.is_empty():
		return Vector2(cell)
	return Vector2(cell).lerp(Vector2(steps.front()), fraction)

func cost(a: Vector2i, b: Vector2i) -> float:
	return a.distance_to(b) * graph.get_point_weight_scale(b) * minutes_per_tile

func plan(target: Vector2i) -> bool:
	if region.ground(target) == Region.SEA:
		return false
	# Finish a partially traversed edge even when turning back. This preserves
	# the exact marker position when the player redirects or changes profile.
	var origin: Vector2i = steps.front() if fraction > 0.0 else cell
	var path := graph.get_id_path(origin, target)
	if path.is_empty():
		return false
	moving = false
	steps = path
	if fraction == 0.0:
		steps.pop_front()
	remaining = 0.0
	var previous := cell
	for i in steps.size():
		remaining += cost(previous, steps[i]) * (1.0 - fraction if i == 0 else 1.0)
		previous = steps[i]
	return true

func surfaces() -> String:
	if steps.is_empty():
		return ""
	var paved := 0.0
	var trail := 0.0
	var total := 0.0
	var prev := position()
	for p in steps:
		var distance := prev.distance_to(p)
		if region.roads.has(p):
			paved += distance
		elif region.trails.has(p):
			trail += distance
		total += distance
		prev = p
	var road_pct := roundi(100 * paved / total)
	var trail_pct := roundi(100 * (paved + trail) / total) - road_pct
	return "%d%% road   /   %d%% trail   /   %d%% wild" % [road_pct, trail_pct, 100 - road_pct - trail_pct]

func advance(minutes: float) -> void:
	if not moving:
		return
	while minutes > 0.0 and not steps.is_empty():
		var duration := cost(cell, steps.front())
		var left := duration * (1.0 - fraction)
		var spent := minf(left, minutes)
		elapsed += spent
		remaining = maxf(0.0, remaining - spent)
		minutes -= spent
		if spent == left:
			cell = steps.pop_front()
			fraction = 0.0
		else:
			fraction += spent / duration
	if steps.is_empty():
		moving = false
		remaining = 0.0
