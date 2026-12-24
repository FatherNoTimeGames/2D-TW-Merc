extends RefCounted

const Region = preload("res://world/region.gd")
const Biomes = preload("res://world/biomes.gd")
const Settings = preload("res://world/settings.gd")
const CARDINALS := [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]
const ROOTS := ["Amber", "Vale", "Red", "Skell", "Ash", "Bell", "Rook", "Deep", "Heath", "Grey", "Mist", "High", "Stone", "Rime", "Hawk", "Wolf", "Bright", "Fox"]
const ENDS := ["wick", "watch", "stead", "cross", "haven", "hold", "ford", "mere", "gate", "fall", "moor"]

var rng := RandomNumberGenerator.new()
var region: Region
var size: Vector2i
var land: Array[Vector2i] = []

func generate(options: Settings) -> Region:
	if not options.problem().is_empty():
		return null
	rng.seed = options.world_seed
	region = Region.new(options)
	size = region.bounds.size
	land.clear()
	_shape_land()
	_draw_rivers()
	if not _settle():
		return null
	# Keep town names and sites stable as surface settings change.
	Biomes.new().shape(region, land)
	_connect()
	return region

func _noise(frequency: float) -> FastNoiseLite:
	var field := FastNoiseLite.new()
	field.seed = rng.randi_range(0, 2147483647)
	field.frequency = frequency
	field.fractal_octaves = 4
	return field

func _shape_land() -> void:
	var coast := _noise(5.0 / size.x)
	var relief := _noise(6.0 / size.x)
	var woods := _noise(0.083)
	# Interpolate between the original Low, Medium and High presets.
	var level := region.settings.mountains
	var rock_limit := lerpf(0.56, 0.44, level) if level < 1 else lerpf(0.44, 0.33, level - 1)
	var tree_limit := 0.10 - 0.13 * (region.settings.forest - 1.0)
	var center := Vector2(size) * 0.5
	var high := Vector2i.ZERO
	var peak := -1.0
	for y in range(2, size.y - 2):
		for x in range(2, size.x - 2):
			var p := Vector2i(x, y)
			var d := ((Vector2(p) - center) / center).length()
			var sea_level := 0.86 - d + coast.get_noise_2d(x, y) * 0.48
			if sea_level <= 0:
				continue
			var h := relief.get_noise_2d(x, y) + minf(sea_level * 0.5, 0.25)
			var i := region.index(p)
			region.height[i] = h
			region.terrain[i] = Region.PLAIN
			if h > rock_limit:
				region.terrain[i] = Region.MOUNTAIN
			elif woods.get_noise_2d(x, y) > tree_limit:
				region.terrain[i] = Region.FOREST
			if h > peak and d < 0.55:
				peak = h
				high = p

	# Keep the contiguous mainland. Boats are outside this test.
	var seen := {high: true}
	land.append(high)
	var cursor := 0
	while cursor < land.size():
		var p := land[cursor]
		cursor += 1
		for step in CARDINALS:
			var neighbor: Vector2i = p + step
			if not seen.has(neighbor) and region.ground(neighbor) != Region.SEA:
				land.append(neighbor)
				seen[neighbor] = true
	for y in size.y:
		for x in size.x:
			if not seen.has(Vector2i(x, y)):
				region.terrain[y * size.x + x] = Region.SEA

func _draw_rivers() -> void:
	# Route mountain runoff through low ground to different coasts.
	var flow := region.grid()
	var shores: Array[Vector2i] = []
	for p in land:
		var h := region.height[region.index(p)]
		flow.set_point_weight_scale(p, 1.0 + 18.0 * maxf(0.0, h))
		for step in CARDINALS:
			if region.ground(p + step) == Region.SEA:
				shores.append(p)
				break
	var sources: Array[Vector2i] = []
	for n in 2 + region.settings.size_id:
		var source := land[0]
		var best := -INF
		for p in land:
			var score := region.height[region.index(p)] - 0.012 * p.distance_to(size / 2)
			for previous in sources:
				score -= maxf(0.0, 1.0 - previous.distance_to(p) / 24.0)
			if score > best:
				best = score
				source = p
		sources.append(source)
		var mouth := shores[0]
		best = INF
		for p in shores:
			var score := p.distance_to(source) + rng.randf() * 5.0
			for river in region.rivers:
				score += maxf(0.0, 28.0 - p.distance_to(river.back()))
			if score < best:
				best = score
				mouth = p
		var course: Array = []
		for p in flow.get_id_path(source, mouth):
			course.append(p)
			if region.ground(p) == Region.RIVER:
				break
			region.terrain[region.index(p)] = Region.RIVER
		region.rivers.append(course)

func _settle() -> bool:
	var spots: Array[Vector2i] = []
	for p in land:
		if region.ground(p) != Region.PLAIN:
			continue
		var inland := true
		for step in CARDINALS:
			if region.ground(p + step * 2) == Region.SEA:
				inland = false
		if inland:
			spots.append(p)
	var names := ROOTS.duplicate()
	var opts := region.settings
	for i in maxi(8 + opts.size_id * 2, opts.realms * 2):
		var best := -INF
		var site := Vector2i.ZERO
		var owner := 0
		for p in spots:
			var nearest := INF
			var closest := 0
			for j in region.towns.size():
				var distance := p.distance_to(region.towns[j].pos)
				if j < opts.realms and distance < nearest:
					closest = j
				nearest = minf(nearest, distance)
			if nearest < 8.0:
				continue
			var score := nearest if i else -p.distance_to(size / 2)
			score += rng.randf() * 5.0
			if score > best:
				best = score
				site = p
				owner = closest
		if best == -INF:
			return false
		var capital := i < opts.realms
		var people: String = opts.eligible[rng.randi_range(0, opts.eligible.size() - 1)] if capital else region.towns[owner].people
		var title: String = names.pop_at(rng.randi_range(0, names.size() - 1)) + ENDS[rng.randi_range(0, ENDS.size() - 1)]
		region.towns.append({"pos": site, "title": title, "realm": i if capital else owner, "capital": capital, "people": people})
	return true

# Construction difficulty is separate from travel time on a finished road.
const BUILD_COST := {
	Region.PLAIN: 1.0, Region.FOREST: 3.8, Region.MOUNTAIN: 8.0, Region.RIVER: 9.0,
	Region.HILL: 1.9, Region.PASS: 1.2, Region.MARSH: 5.5, Region.SWAMP: 7.5,
	Region.DESERT: 1.5, Region.BADLANDS: 4.5
}

func _connect() -> void:
	var roads := region.grid()
	var trails := region.grid()
	for p in land:
		var slope := 0.0
		for step in CARDINALS:
			var q: Vector2i = p + step
			if region.ground(q) != Region.SEA:
				slope = maxf(slope, absf(region.height[region.index(p)] - region.height[region.index(q)]))
		var cost: float = BUILD_COST[region.ground(p)]
		if region.ground(p) == Region.PASS:
			slope *= 0.25
		roads.set_point_weight_scale(p, cost + slope * 7.0)
		trails.set_point_weight_scale(p, 1.0 + rng.randf() * 0.45 + cost * 0.035)

	# Prim's tree connects all towns, then trails cut across the longer bends.
	var linked := [0]
	var towns := region.towns
	while linked.size() < towns.size():
		var shortest := INF
		var a := 0
		var b := 0
		for i in linked:
			for j in towns.size():
				if linked.has(j):
					continue
				var d: float = towns[i].pos.distance_to(towns[j].pos)
				if d < shortest:
					shortest = d
					a = i
					b = j
		var path := roads.get_id_path(towns[a].pos, towns[b].pos)
		for p in path:
			region.roads[p] = true
			roads.set_point_weight_scale(p, 1.0)
		region.paths.append(path)
		linked.append(b)
	for i in towns.size():
		var a: Vector2i = towns[i].pos
		var best := INF
		var b := a
		for town in towns:
			var distance := a.distance_to(town.pos)
			if distance > 0.0 and distance < best and (distance > 19.0 or rng.randf() < 0.5):
				best = distance
				b = town.pos
		if b == a:
			continue
		var path := trails.get_id_path(a, b)
		var added := 0
		for p in path:
			if not region.roads.has(p) and not region.trails.has(p):
				added += 1
		if added >= 4:
			region.lanes.append(path)
			for p in path:
				if not region.roads.has(p):
					region.trails[p] = true
