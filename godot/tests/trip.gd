extends SceneTree

const Trip = preload("res://world/company_trip.gd")
const Gen = preload("res://world/generator.gd")
const Settings = preload("res://world/settings.gd")
const Region = preload("res://world/region.gd")
const Rules = preload("res://world/travel_rules.gd")
var failures := 0

func _initialize() -> void:
	run.call_deferred()

func check(ok: bool, message: String) -> void:
	if not ok:
		push_error(message)
		failures += 1

func run() -> void:
	_known_routes()
	_regions()
	print("Orders, affinities and route timing • %d failures" % failures)
	quit(int(failures > 0))

func _known_routes() -> void:
	# A one-cell-wide forest lane and a road around water, joined only at
	# the ends. The direct path takes 10 forest tiles. The road alternative
	# takes 13 road tiles plus two half tiles of forest at the endpoints.
	var w := Region.new(Settings.new())
	w.bounds = Rect2i(0, 0, 13, 5)
	for x in range(1, 12):
		for y in [1, 2, 3]:
			var p := Vector2i(x, y)
			if y == 2 and x != 1 and x != 11:
				continue
			w.terrain[w.index(p)] = Region.FOREST
			if y != 3:
				w.roads[p] = true
	w.towns = [{"pos": Vector2i(1, 3)}, {"pos": Vector2i(11, 3)}]
	for profile in [0, 1]:
		var trip := Trip.new(w, 6.0, Rules.new(), profile)
		var forest := 2.8 if profile == 0 else 1.25
		check(trip.order_ground(Vector2(2, 3)) and is_equal_approx(trip.remaining, forest * 6), "Short crossing")
		check(trip.order_town(1), "Town order")
		var expected := 6.0 * minf(10 * forest, 13 + forest)
		check(is_equal_approx(trip.remaining, expected), "Best known route for " + Trip.PROFILES[profile])
		trip.advance(1.75)
		var point := trip.point
		var remaining := trip.remaining
		check(not trip.order_ground(Vector2(4, 2)), "Reject sea")
		check(trip.moving and trip.bound_for == 1 and trip.remaining == remaining, "Preserve active trip")
		trip.moving = false
		trip.advance(100)
		check(trip.point == point and trip.elapsed == 1.75, "Pause mid-step")
		trip.moving = true
		trip.advance(1000)
		check(trip.inside == 1 and is_equal_approx(trip.elapsed, expected), "Arrive on time")
		check(not trip.order_ground(Vector2(4, 2)) and trip.inside == 1, "Invalid departure")
		check(trip.order_town(1) and not trip.moving and trip.inside == 1, "Reopen current town")
		check(trip.order_town(0) and trip.moving and trip.inside == -1, "Direct town departure")
		trip.advance(3.25)
		point = trip.point
		check(trip.order_ground(Vector2(10.2, 3.1)) and trip.point == point, "No redirection jump")
		trip.advance(1000)
		check(trip.inside == -1 and trip.point == Vector2(10.2, 3.1), "Abandon arrival intent")
		trip.order_town(0)
		trip.cancel_order()
		trip.advance(1000)
		check(trip.steps.is_empty() and trip.bound_for == -1 and trip.inside == -1, "Order canceled")
	# Ground orders through and next to a town must never enter it.
	var walk := Trip.new(w, 6.0, Rules.new(), 1)
	walk.order_ground(Vector2(11.2, 3))
	walk.advance(1000)
	check(walk.inside == -1 and walk.point == Vector2(11.2, 3), "Cross town without entering")

func _regions() -> void:
	var count := 0
	var maximum := 0
	for world_seed in [53, 199]:
		var options := Settings.new()
		options.world_seed = world_seed
		if world_seed == 199:
			options.mountains = 1.75
		var w := Gen.new().generate(options)
		for profile in Trip.PROFILES.size():
			var trip := Trip.new(w, 6.0, Rules.new(), profile)
			for id in range(1, w.towns.size()):
				var target := Vector2(w.towns[id].pos)
				var direct := trip.path.trace(trip.point, target)
				var start := Time.get_ticks_usec()
				check(trip.order_town(id), "Generated route")
				maximum = maxi(Time.get_ticks_usec() - start, maximum)
				var eta := trip.elapsed + trip.remaining
				check(trip.remaining <= direct + 0.001, "No slower than a legal straight crossing")
				trip.advance(100000)
				check(trip.inside == id and trip.point == target, "Enter selected town")
				check(roundi(trip.elapsed) == roundi(eta), "Displayed minute matches arrival")
				count += 1
	print("%d trips on seeds 53 and 199, slowest plan %.1f ms" % [count, maximum / 1000.0])
