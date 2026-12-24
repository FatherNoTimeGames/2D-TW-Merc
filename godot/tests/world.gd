extends SceneTree

const Gen = preload("res://world/generator.gd")
const Settings = preload("res://world/settings.gd")
const Journey = preload("res://world/journey.gd")
const Region = preload("res://world/region.gd")
const Pitch = preload("res://view/pitch.gd")
const Landscape = preload("res://view/landscape.gd")
var failures := 0
var shifts := 0

func check(ok: bool, label: String) -> void:
	if not ok:
		push_error(label)
		failures += 1

func _initialize() -> void:
	var gen := Gen.new()
	var options := Settings.new()
	var a := gen.generate(options)
	var b := gen.generate(options)
	check(a.towns == b.towns and a.terrain == b.terrain and a.paths == b.paths and a.lanes == b.lanes, "Seed replay")
	var landscape := Landscape.new(a)
	check(landscape.albedo.get_data() == Landscape.new(b).albedo.get_data(), "Pixel replay")
	_projection(landscape)
	_open_land()
	options = Settings.new()
	options.world_seed = 54
	check(gen.generate(options).terrain != a.terrain, "Other seed")
	options.eligible.clear()
	check(gen.generate(options) == null, "No peoples")
	options = Settings.new()
	options.realms = 7
	check(gen.generate(options) == null, "Invalid realm count")
	options = Settings.new()
	options.mountains = 2
	check(gen.generate(options).terrain.count(Region.MOUNTAIN) > a.terrain.count(Region.MOUNTAIN), "Mountain coverage")
	options = Settings.new()
	options.forest = 2
	check(gen.generate(options).terrain.count(Region.FOREST) > a.terrain.count(Region.FOREST), "Forest coverage")
	_reference_trip(a)
	_biomes(a)
	var count := 0
	for s in 108:
		options = Settings.new()
		options.world_seed = s * 997
		options.size_id = s % 3
		options.mountains = (s / 3) % 3
		options.forest = (s / 9) % 3
		options.wetlands = (s / 27 + s / 3) % 3
		options.drylands = (s / 27 + s / 9 + 1) % 3
		options.realms = 2 + (s % 5)
		options.eligible = ["Dwarf"]
		var world := gen.generate(options)
		check(world != null, "Generation %d" % s)
		if world:
			_validate(world)
			count += 1
	check(shifts > 0, "Terrain should affect routes")
	print("%d worlds, %d changed return routes, %d failures" % [count, shifts, failures])
	quit(int(failures > 0))

func _validate(w: Region) -> void:
	var tag := "seed %d" % w.settings.world_seed
	var trip := Journey.new(w, 6.0)
	var seats := 0
	var road_grid := w.grid()
	for y in w.bounds.size.y:
		for x in w.bounds.size.x:
			var p := Vector2i(x, y)
			if not w.roads.has(p):
				road_grid.set_point_solid(p)
	# Diagonal roads may have unpaved shoulders. Land clearance is tested below.
	road_grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ALWAYS
	for town in w.towns:
		check(town.people == "Dwarf", "Race exclusion " + tag)
		seats += int(town.capital)
		check(w.ground(town.pos) == Region.PLAIN, "Town site " + tag)
		check(not road_grid.get_id_path(trip.cell, town.pos).is_empty(), "Road access " + tag)
		check(trip.plan(town.pos), "Reachable " + tag)
		var expected := trip.remaining
		trip.moving = true
		var start := trip.elapsed
		trip.advance(expected + 1)
		check(not trip.moving and trip.cell == town.pos and is_equal_approx(trip.elapsed - start, expected), "Arrival " + tag)
	check(seats == w.settings.realms, "Realm count " + tag)
	check(not w.trails.is_empty() and not w.rivers.is_empty(), "Routes and rivers " + tag)
	for path in w.paths + w.lanes + w.rivers:
		var prev: Vector2i = path.front()
		for p in path:
			check(w.ground(p) != Region.SEA and p.distance_to(prev) <= 1.415, "Continuous " + tag)
			check(w.ground(Vector2i(p.x, prev.y)) != Region.SEA and w.ground(Vector2i(prev.x, p.y)) != Region.SEA, "No corner cutting " + tag)
			prev = p
	trip.plan(w.towns[0].pos)
	var baseline := trip.steps.map(func(leg): return leg.end)
	trip.set_profile(1)
	if trip.steps.map(func(leg): return leg.end) != baseline:
		shifts += 1

func _biomes(w: Region) -> void:
	var gen := Gen.new()
	var opts := Settings.new()
	opts.wetlands = -1
	check(gen.generate(opts) == null, "Reject negative coverage")
	opts.wetlands = 0
	opts.drylands = 0
	var off := gen.generate(opts)
	opts = Settings.new()
	opts.wetlands = 2
	opts.drylands = 2
	var high := gen.generate(opts)
	for ground in [Region.MARSH, Region.SWAMP, Region.DESERT, Region.BADLANDS]:
		check(not off.terrain.has(ground), "Disable " + Region.TERRAIN[ground])
		check(high.terrain.count(ground) > w.terrain.count(ground) and w.terrain.has(ground), "Scale " + Region.TERRAIN[ground])
	check(off.towns == w.towns and w.towns == high.towns, "Stable settlements")
	check(off.rivers == w.rivers and w.rivers == high.rivers, "Stable rivers")
	check(off.paths != high.paths, "Road survey responds to biome changes")
	var trip := Journey.new(w, 6.0)
	var wet := [Region.MARSH, Region.SWAMP]
	for p in w.roads:
		if w.ground(p) == Region.PASS:
			check(w.describe(p) == "Pass road", "Pass label")
	trip.plan(w.towns[3].pos)
	check(trip.steps.any(func(step): return w.ground(step.cell) == Region.PASS), "Hawkford saddle")
	trip.set_profile(4)
	trip.plan(w.towns[6].pos)
	var dry_time := trip.remaining
	trip.set_profile(3)
	check(trip.remaining < dry_time and trip.steps.any(func(step): return w.ground(step.cell) in wet and not w.roads.has(step.cell)), "Wetland shortcut to Valewick")
	var cross := Region.new(Settings.new())
	cross.terrain.fill(Region.PLAIN)
	cross.towns.append({"pos": Vector2i(1, 2)})
	var fields := [Region.HILL, Region.PASS, Region.MARSH, Region.SWAMP, Region.DESERT, Region.BADLANDS]
	for i in fields.size():
		cross.terrain[cross.index(Vector2i(i + 2, 2))] = fields[i]
	trip = Journey.new(cross, 6.0)
	for i in fields.size():
		var p := Vector2i(i + 2, 2)
		trip.set_profile(0)
		var ordinary := trip.factor(p)
		trip.set_profile(2 + i / 2)
		check(trip.factor(p) == trip.rules.familiar and ordinary > trip.factor(p), "Expertise on " + Region.TERRAIN[fields[i]])
		cross.trails[p] = true
		check(trip.factor(p) == trip.rules.familiar_trail, "Specialist trail")
		cross.roads[p] = true
		check(trip.factor(p) == 1.0, "Road precedence")

func _reference_trip(w: Region) -> void:
	var j := Journey.new(w, 6.0)
	var target: Vector2i = w.towns[4].pos
	check(w.towns[4].title == "Stonewatch", "Documented trip")
	j.plan(target)
	var first := j.steps.map(func(leg): return leg.end)
	check(roundi(j.remaining) == 300 and "74% road" in j.surfaces(), "Lowland")
	j.set_profile(1)
	check(first != j.steps.map(func(leg): return leg.end) and roundi(j.remaining) == 277 and "73% road" in j.surfaces(), "Woodland")
	for i in Journey.PROFILES.size():
		j.set_profile(i)
		for p in w.roads:
			check(j.factor(p) == 1.0, "Universal roads")
		for p in w.trails:
			check(is_finite(j.factor(p)), "Passable trail")
	j.advance(200)
	check(j.elapsed == 0, "Clock while paused")
	j.moving = true
	j.advance(17.5)
	var before := j.position()
	j.plan(w.towns[1].pos)
	check(j.position() == before and not j.moving, "No jump on reroute")
	j.set_profile(1)
	check(j.position() == before, "No jump changing expertise")
	check(not j.plan(Vector2i(-1, 5)) and not j.plan(Vector2i.ZERO), "Reject sea")
	var arrival := j.elapsed + j.remaining
	j.moving = true
	while j.moving:
		j.advance(0.7)
	check(is_equal_approx(arrival, j.elapsed), "Fractional time and no overshoot")

func _projection(map: Landscape) -> void:
	var peak := 0.0
	var count := 0
	var pitch := Pitch.new()
	var coarse := Landscape.new(map.world, Landscape.Art.new(), 1)
	var changed := false
	for angle in [Pitch.MIN_ANGLE, Pitch.DEFAULT, Pitch.MAX_ANGLE]:
		pitch.set_angle(angle)
		for z in map.dims.y - 1:
			for x in map.dims.x - 1:
				var p := Vector2(x + 0.37, z + 0.24)
				peak = maxf(peak, map.elevation(p))
				changed = changed or absf(map.elevation(p) - coarse.elevation(p)) > 0.01
				for offset in [Vector2.ZERO, Vector2(0.32, 0.41)]:
					var sample: Vector2 = p + offset
					var picked := pitch.pick(map, pitch.project(map, sample))
					check(picked.distance_to(sample) < 0.00015, "Terrain picking at %d degrees" % angle)
					count += 1
	check(peak > 2.0 and map.elevation(Vector2.ZERO) == 0, "Raised terrain and sea")
	var base_count := (map.dims.x-1) * (map.dims.y-1) * 6
	check(coarse.mesh.surface_get_array_len(0) == base_count, "Coarse fallback")
	check(changed and map.mesh.surface_get_array_len(0) == base_count * 4, "Finer relief")
	print(count, " subcell projection checks")

func _open_land() -> void:
	var w := Region.new(Settings.new())
	w.terrain.fill(Region.PLAIN)
	w.towns.append({"pos": Vector2i(2, 3)})
	var j := Journey.new(w, 6.0)
	var target := Vector2(9.25, 5.37)
	check(j.plan(target), "Unmarked ground")
	var time := j.remaining
	check(is_equal_approx(time, Vector2(2, 3).distance_to(target)*7.5), "Free-angle distance")
	j.moving = true
	j.advance(time/2)
	check(j.position().distance_to(Vector2(2, 3).lerp(target, 0.5)) < 0.0001, "No eight-way turns")
	var mid := j.position()
	var nearby := mid + Vector2(-0.12, 0.09)
	check(j.plan(nearby) and j.position() == mid and not j.moving, "Mid-step turn")
	j.moving = true
	j.advance(10)
	check(j.position() == nearby, "Stop within a cell")
	for x in range(3, 6):
		w.terrain[w.index(Vector2i(x, 3))] = Region.MOUNTAIN
	j = Journey.new(w, 6.0)
	var across := Vector2(6, 3)
	j.plan(across)
	var detour := j.remaining
	check(j.plan(across, true) and is_equal_approx(j.remaining, 79.5), "Exact mountain crossing")
	check(detour < j.remaining, "Terrain-aware detour")
	j.moving = true
	j.advance(3.75)
	check(j.position() == Vector2(2.5, 3), "First half tile")
	j.advance(12.0)
	check(j.position() == Vector2(3, 3), "Mountain slowdown")
	for x in range(2, 7):
		w.roads[Vector2i(x, 3)] = true
	j = Journey.new(w, 6.0)
	j.plan(across)
	check(is_equal_approx(j.remaining, 24.0), "Road ignores relief")
	w.terrain[w.index(Vector2i(3, 3))] = Region.SEA
	w.roads.clear()
	j = Journey.new(w, 6.0)
	check(not j.plan(across, true) and j.plan(across), "Sea detour")
	check(not j.plan(Vector2(3, 4), true), "No diagonal cut across water")
