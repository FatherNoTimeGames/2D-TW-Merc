extends "res://world/journey.gd"

# Town IDs reference this trip's generated region. Never infer a visit from
# the cell under the traveler. A road can pass through a town.
const TravelPath = preload("res://world/travel_path.gd")
const OUTSIDE := -1
var waiting := false
var inside := OUTSIDE
var bound_for := OUTSIDE

func _init(world: Region, pace: float, tuning: Rules, affinity: int) -> void:
	super(world, pace, tuning)
	path = TravelPath.new(graph, pace, region.roads)
	if affinity != profile:
		set_profile(affinity)
	# Start a little way out on the first road, clear of the keep and label.
	if not region.paths.is_empty() and region.paths[0].size() > 4:
		point = region.paths[0][4]

func order_town(id: int) -> bool:
	if id < 0 or id >= region.towns.size():
		return false
	if inside == id:
		return true
	return _order(region.towns[id].pos, id)

func order_ground(target: Vector2) -> bool:
	if target.is_equal_approx(point):
		return false
	return _order(target, OUTSIDE)

func _order(target: Vector2, town: int) -> bool:
	# Journey.plan only replaces its current path on success. A bad click
	# must also leave the current visit or pending arrival unchanged.
	if not plan(target):
		return false
	waiting = false
	inside = OUTSIDE
	bound_for = town
	moving = not steps.is_empty()
	if not moving:
		_arrive()
	return true

func halt() -> void:
	moving = false
	waiting = false

func start_wait() -> void:
	if steps.is_empty():
		waiting = true

func cancel_order() -> void:
	halt()
	steps.clear()
	bound_for = OUTSIDE
	remaining = 0.0
	spent = 0.0
	leg_start = point

func advance(minutes: float) -> void:
	if waiting:
		clock.elapsed += minutes
		return
	if not moving:
		return
	super(minutes)
	if steps.is_empty():
		_arrive()

func _arrive() -> void:
	inside = bound_for
	bound_for = OUTSIDE
