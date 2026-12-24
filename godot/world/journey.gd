extends RefCounted

const Clock = preload("res://world/campaign_clock.gd")
const Region = preload("res://world/region.gd")
const Path = preload("res://world/terrain_path.gd")
const Rules = preload("res://world/travel_rules.gd")
const EXPERTISE := [
	[Region.PLAIN], [Region.FOREST], [Region.MOUNTAIN, Region.HILL, Region.PASS],
	[Region.MARSH, Region.SWAMP], [Region.DESERT, Region.BADLANDS]
]
const PROFILES := ["Lowland", "Woodland", "Highland", "Wetland", "Dryland"]

var rules: Rules
var region: Region
var graph: AStarGrid2D
var profile := 0
var path: Path
var clock := Clock.new()
var elapsed: float:
	get: return clock.elapsed
var remaining := 0.0
var moving := false
var cell: Vector2i:
	get: return Path.cell_at(point)
var point: Vector2
var steps: Array[Path.Leg] = []
var straight := false
var leg_start: Vector2
var spent := 0.0

func _init(world: Region, pace: float, tuning: Rules = Rules.new()) -> void:
	rules = tuning
	region = world
	point = region.towns[0].pos
	graph = region.grid()
	path = Path.new(graph, pace)
	set_profile(0)

func factor(p: Vector2i) -> float:
	if region.roads.has(p):
		return 1.0
	var ground := region.ground(p)
	var familiar: bool = ground in EXPERTISE[profile]
	if region.trails.has(p):
		return rules.familiar_trail if familiar else rules.ordinary_trail
	if familiar:
		return rules.familiar
	return [INF, rules.plains, rules.forest, rules.mountain, rules.ford, rules.hills,
		rules.mountain_pass, rules.marsh, rules.swamp, rules.desert, rules.badlands][ground]

func set_profile(value: int) -> void:
	profile = value
	for y in region.bounds.size.y:
		for x in region.bounds.size.x:
			var p := Vector2i(x, y)
			if region.ground(p) != Region.SEA:
				graph.set_point_weight_scale(p, factor(p))
	if not steps.is_empty():
		plan(destination(), straight)

func position() -> Vector2:
	return point

func destination() -> Vector2:
	return point if steps.is_empty() else steps.back().end

func plan(target: Vector2, direct := false) -> bool:
	if region.ground(Path.cell_at(target)) == Region.SEA:
		return false
	var route := path.route(point, target, direct)
	if route.is_empty() and point != target:
		return false
	moving = false
	straight = direct
	steps = route
	spent = 0.0
	leg_start = point
	remaining = 0.0
	for leg in steps:
		remaining += leg.minutes
	return true

func surfaces() -> String:
	var paved := 0.0
	var trail := 0.0
	var total := 0.0
	var prev := point
	for leg in steps:
		var distance := prev.distance_to(leg.end)
		if region.roads.has(leg.cell):
			paved += distance
		elif region.trails.has(leg.cell):
			trail += distance
		total += distance
		prev = leg.end
	if total == 0.0:
		return ""
	var road_pct := roundi(100 * paved / total)
	var trail_pct := roundi(100 * (paved + trail) / total) - road_pct
	return "%d%% road   /   %d%% trail   /   %d%% wild" % [road_pct, trail_pct, 100 - road_pct - trail_pct]

func advance(minutes: float) -> void:
	if not moving:
		return
	while minutes > 0.0 and not steps.is_empty():
		var leg: Path.Leg = steps.front()
		var left := leg.minutes - spent
		var delta := minf(left, minutes)
		clock.elapsed += delta
		remaining = maxf(0.0, remaining - delta)
		minutes -= delta
		if delta == left:
			point = leg.end
			leg_start = point
			steps.pop_front()
			spent = 0.0
		else:
			spent += delta
			point = leg_start.lerp(leg.end, spent / leg.minutes)
	if steps.is_empty():
		moving = false
		remaining = 0.0
