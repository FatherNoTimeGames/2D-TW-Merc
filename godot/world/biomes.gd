extends RefCounted

# A world-space pass shared by route building, travel and the display mesh.
# No render resolution or global RNG enters these decisions.
const Region = preload("res://world/region.gd")
var w: Region
var villages := {}
var climate := FastNoiseLite.new()

func shape(world: Region, land: Array[Vector2i]) -> void:
	w = world
	villages.clear()
	climate.seed = w.settings.world_seed + 906
	climate.frequency = 2.6 / w.bounds.size.x
	climate.fractal_octaves = 3
	for town in w.towns:
		villages[town.pos] = true
	_ranges(land)
	_cover(land)

func _ranges(land: Array[Vector2i]) -> void:
	var peaks := land.filter(func(p): return w.ground(p) == Region.MOUNTAIN)
	peaks.sort_custom(func(a, b): return w.height[w.index(a)] > w.height[w.index(b)])
	var used := {}
	for p in peaks:
		if used.has(p):
			continue
		w.summits.append(p)
		for z in range(-5, 6):
			for x in range(-5, 6):
				if x * x + z * z <= 25:
					used[p + Vector2i(x, z)] = true
	# Join high points along short spurs. Limit branches so ranges have
	# a direction and don't fill whole valleys with a web of ridges.
	var links := {}
	var pairs := []
	for i in w.summits.size():
		var p := w.summits[i]
		for j in i:
			var q := w.summits[j]
			var d := p.distance_to(q)
			if d < 15.0:
				pairs.append([d, p, q])
	pairs.sort_custom(func(a, b): return a[0] < b[0])
	for pair in pairs:
		var a: Vector2i = pair[1]
		var b: Vector2i = pair[2]
		if links.get(a, 0) >= 2 or links.get(b, 0) >= 2:
			continue
		if _spur(a, b):
			for p in [a, b]:
				links[p] = links.get(p, 0) + 1
				if not w.axes.has(p):
					w.axes[p] = Vector2(b - a).angle()

func _spur(a: Vector2i, b: Vector2i) -> bool:
	var count := ceili(a.distance_to(b) * 2)
	var path: Array[Vector2i] = []
	var saddle := Vector2i.ZERO
	var lowest := INF
	var across := Vector2(b - a).normalized().orthogonal()
	for j in count + 1:
		var t := float(j) / count
		var at := Vector2(a).lerp(b, t)
		var bend := climate.get_noise_2dv(at * 3.0) * sin(PI * t) * 2.4
		var p := Vector2i((at + across * bend).round())
		if w.ground(p) in [Region.SEA, Region.RIVER, Region.PASS] or villages.has(p):
			return false
		if path.is_empty() or p != path.back():
			path.append(p)
		var score := w.height[w.index(p)] + absf(0.5 - t) * 0.35
		if t >= 0.32 and t <= 0.68 and score < lowest:
			lowest = score
			saddle = p
	if saddle == Vector2i.ZERO:
		return false
	for p in path:
		for y in range(-2, 3):
			for x in range(-2, 3):
				var q := p + Vector2i(x, y)
				if w.ground(q) in [Region.SEA, Region.RIVER, Region.PASS] or villages.has(q):
					continue
				var i := w.index(q)
				var lift := 1.0 - smoothstep(0.0, 2.75, p.distance_to(q))
				w.spine[i] = maxf(w.spine[i], lift)
				if lift > 0.47:
					w.terrain[i] = Region.MOUNTAIN
	# Leave high, short ridge links intact. Cut a transverse crossing on
	# the longer links only where there is already a significant dip.
	if count < 13 or lowest > 0.38:
		return true
	for j in range(-4, 5):
		var p := saddle + Vector2i((across * (j * 0.5)).round())
		if w.ground(p) == Region.MOUNTAIN and p not in w.summits:
			w.terrain[w.index(p)] = Region.PASS
	return true

func _cover(land: Array[Vector2i]) -> void:
	var runoff := PackedFloat32Array()
	runoff.resize(w.terrain.size())
	for river in w.rivers:
		for p in river:
			for y in range(-4, 5):
				for x in range(-4, 5):
					var q: Vector2i = p + Vector2i(x, y)
					if not w.bounds.has_point(q):
						continue
					var i := w.index(q)
					runoff[i] = maxf(runoff[i], 1.0 - smoothstep(1.0, 5.0, p.distance_to(q)))
	# Wind travels west to east. The lee of a high ridge is drier.
	var shade := PackedFloat32Array()
	shade.resize(w.terrain.size())
	for y in w.bounds.size.y:
		var shadow := 0.0
		for x in w.bounds.size.x:
			var p := Vector2i(x, y)
			if w.ground(p) == Region.SEA:
				shadow = 0.0
				continue
			var i := w.index(p)
			shadow = maxf(shadow - 0.055, maxf(w.height[i], w.spine[i]) - 0.25)
			shade[i] = shadow
	for p in land:
		var ground := w.ground(p)
		if ground not in [Region.PLAIN, Region.FOREST] or villages.has(p):
			continue
		var i := w.index(p)
		var h := w.height[i]
		var water := runoff[i]
		var rain := climate.get_noise_2dv(p) - shade[i] * 0.42 + water * 0.43
		var wet := w.settings.wetlands
		var dry := w.settings.drylands
		if wet > 0 and h < 0.18 and rain - h * 0.90 > 0.71 - wet * 0.34:
			w.terrain[i] = Region.SWAMP if ground == Region.FOREST else Region.MARSH
		elif dry > 0 and water < 0.65 and rain < -0.64 + dry * 0.33:
			w.terrain[i] = Region.BADLANDS if h > 0.19 or w.spine[i] > 0.1 else Region.DESERT
		elif ground == Region.PLAIN and (h > 0.285 or w.spine[i] > 0.1):
			w.terrain[i] = Region.HILL
