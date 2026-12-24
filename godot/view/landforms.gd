extends RefCounted

# Visual relief only. Use the same mountain footprint and river courses
# as the simulation, and consume none of the world's generation RNG.
const Region = preload("res://world/region.gd")
const MAX_HEIGHT := 5.5
const MAX_SLOPE := 0.92 # Below tan(45 degrees) to keep every ground point pickable.
enum Form { SUMMIT, SHELF, RIDGE }

var world: Region
var detail: int
var dims: Vector2i
var surface := PackedFloat32Array()
var noise := FastNoiseLite.new()
var rng := RandomNumberGenerator.new()

func build(region: Region, divisions: int) -> PackedFloat32Array:
	world = region
	detail = divisions
	dims = (region.bounds.size - Vector2i.ONE) * detail + Vector2i.ONE
	noise.seed = world.settings.world_seed
	noise.frequency = 0.54
	rng.seed = world.settings.world_seed + 313
	surface.resize(dims.x * dims.y)
	_base()
	_ranges()
	_erode()
	_foothills()
	_crossings()
	_carve()
	return surface

func _base() -> void:
	# Keep a rock basin around each spring, including on a long spine.
	var headwaters := {}
	for course in world.rivers:
		var source: Vector2i = course[0]
		for z in range(-3, 4):
			for x in range(-3, 4):
				var offset := Vector2i(x, z)
				headwaters[source + offset] = smoothstep(0.4, 3.5, offset.length())
	var base := PackedFloat32Array()
	base.resize(world.bounds.get_area())
	for z in world.bounds.size.y:
		for x in world.bounds.size.x:
			var p := Vector2i(x, z)
			var i := world.index(p)
			if world.ground(p) == Region.SEA:
				continue
			var h := world.height[i]
			base[i] = clampf(0.26 + h * 0.62, 0.10, 0.57)
			match world.ground(p):
				Region.MOUNTAIN:
					var belt := noise.get_noise_2dv(Vector2(p) * 0.09)
					var ridge := 1.08 + smoothstep(-0.47, 0.38, belt) * 1.0
					ridge += 0.40 * smoothstep(0.24, 0.64, h)
					ridge *= lerpf(0.50, 1.0, headwaters.get(p, 1.0))
					base[i] += maxf(clampf((h - 0.28) * 1.96, 0.28, 1.16), world.spine[i] * ridge)
				Region.PASS:
					base[i] = 0.63 + 0.18 * world.spine[i]
				Region.HILL:
					base[i] += clampf((h - 0.24) * 2.5, 0.14, 0.68)
				Region.SWAMP, Region.MARSH:
					base[i] = clampf(base[i], 0.15, 0.22)
				Region.DESERT:
					var wave := x * 0.9 + z * 1.46 + noise.get_noise_2d(x * 0.35, z * 0.35) * 2.0
					base[i] += 0.17 * pow(0.5 + 0.5 * sin(wave), 2.0)
				Region.BADLANDS:
					var ledge := h + noise.get_noise_2d(x * 0.4, z * 0.4) * 0.20
					base[i] += 0.17 + floorf(smoothstep(0.17, 0.44, ledge) * 3.0) * 0.27
				Region.RIVER:
					base[i] = maxf(0.15, base[i] + (h - 0.42) * 1.6)
	# Interpolate the broad land mass, then sculpt at full mesh resolution.
	for z in dims.y:
		for x in dims.x:
			var i := world.index(Vector2i(x / detail, z / detail))
			var right := x % detail
			var down := z % detail * world.bounds.size.x
			var h := (base[i] + base[i + right] + base[i + down] + base[i + down + right]) * 0.25
			if h > 0:
				var grain := noise.get_noise_2d(float(x) / detail, float(z) / detail)
				h *= 1.0 + grain * 0.19
			surface[x + z * dims.x] = h

func _ranges() -> void:
	# Place a few independent crests along each range. Adjacent summits
	# share foothills, but use different silhouettes and orientations.
	var lift := PackedFloat32Array()
	lift.resize(surface.size())
	for p in world.summits:
		var form := rng.randi_range(0, 2)
		var angle := rng.randf_range(-1.17, 1.17)
		var strength := smoothstep(0.32, 0.78, world.height[world.index(p)])
		var height := lerpf(0.85, 3.50, strength) * rng.randf_range(0.82, 1.12)
		if world.axes.has(p):
			angle = -world.axes[p] + angle * 0.28
			if form == Form.SUMMIT:
				angle += PI / 2
		# Keep the head of a mountain stream in a broad rock bowl.
		for river in world.rivers:
			if p.distance_to(river[0]) <= 2.5:
				form = Form.SHELF
				height *= 0.72
				break
		var radius := 6 * detail
		for z in range(maxi(0, p.y * detail - radius), mini(dims.y, p.y * detail + radius + 1)):
			for x in range(maxi(0, p.x * detail - radius), mini(dims.x, p.x * detail + radius + 1)):
				var i := z * dims.x + x
				if surface[i] <= 0.16:
					continue
				var at := Vector2(x, z) / detail
				var warp := noise.get_noise_2d(at.x * 0.50, at.y * 0.50)
				var grain := noise.get_noise_2d(at.y, at.x)
				var q := (at - Vector2(p)).rotated(angle) + Vector2(warp, grain) * 0.86
				var shape := _profile(form, q, grain)
				var footprint := smoothstep(0.35, 1.28, surface[i])
				lift[i] = maxf(lift[i], height * shape * footprint)
	for i in surface.size():
		surface[i] = minf(MAX_HEIGHT, surface[i] + lift[i])

func _crossings() -> void:
	# Keep the saddle floor open even where two summit profiles overlap.
	for i in world.terrain.size():
		var cell := Vector2i(i % world.bounds.size.x, i / world.bounds.size.x)
		if world.terrain[i] != Region.PASS and not world.roads.has(cell):
			continue
		var p := cell * detail
		var shoulder := 0.72 if world.roads.has(cell) else 0.25
		for z in range(-detail, detail + 1):
			for x in range(-detail, detail + 1):
				var j := (p.y + z) * dims.x + p.x + x
				# A diagonal midpoint must be level with the road too.
				var bank := maxf(0.0, Vector2(x, z).length() / detail - shoulder)
				surface[j] = minf(surface[j], 0.82 + bank * 1.05)

func _erode() -> void:
	# One downhill runoff pass. Funnel water down steepest neighbors,
	# then incise the converging channels. No per-frame simulation.
	var order: Array[int] = []
	var stride := dims.x
	var flow := PackedFloat32Array()
	flow.resize(surface.size())
	flow.fill(1.0 / (detail * detail))
	for i in range(stride + 1, surface.size() - stride - 1):
		if surface[i] > 0.57:
			order.append(i)
	order.sort_custom(func(a, b): return surface[a] > surface[b])
	var steps := [-1, 1, stride, -stride, -stride - 1, -stride + 1, stride - 1, stride + 1]
	for i in order:
		var drop := 0.0
		var to := i
		for j in steps.size():
			var n: int = i + steps[j]
			var slope := (surface[i] - surface[n]) * (1.0 if j < 4 else 0.7071)
			if slope > drop:
				drop = slope
				to = n
		if to != i:
			flow[to] += flow[i]
			var incision := minf(0.47, 0.22 * log(1.0 + flow[i]) * detail * drop)
			surface[i] -= minf(incision, drop * 0.72)

func _profile(form: int, q: Vector2, grain: float) -> float:
	match form:
		Form.SHELF:
			var d := (q / Vector2(4.8, 3.8)).length() + 0.12 * grain
			return (0.34 * (1.0 - smoothstep(0.67, 1.1, d))
				+ 0.29 * (1.0 - smoothstep(0.45, 0.57, d)) + grain * 0.08)
		Form.RIDGE:
			var spine := absf(q.y - sin(q.x * 1.1) * 0.54) / 2.25
			var saddle := 0.78 - 0.26 * cos(q.x * 1.62)
			return maxf(0, 1.0 - absf(q.x) / 5.9 - spine) * (saddle + grain * 0.22)
		_:
			var d := (absf(q.x) / 3.65 + absf(q.y) / 5.15)
			return maxf(0, 1.06 - d) * (1.0 + 0.29 * grain)

func _foothills() -> void:
	# Soften abrupt transitions from summit to plain without extending
	# land into open water. Space the limit in world units, not vertices.
	var side := 1.82 / detail
	var rise := MAX_SLOPE / detail
	for z in dims.y:
		for x in range(1, dims.x - 1):
			var i := z * dims.x + x
			if surface[i] > 0:
				surface[i] = maxf(surface[i], maxf(surface[i - 1], surface[i + 1]) - side)
	for i in range(surface.size() - dims.x - 1, -1, -1):
		if surface[i] > 0:
			surface[i] = maxf(surface[i], surface[i + dims.x] - rise)

func _carve() -> void:
	# Cut the headwater and channel through the uplifted ground. Blend
	# outward so that even a straight stretch sits in a small valley.
	var original := surface.duplicate()
	var downstream := {}
	for course in world.rivers:
		var previous := -1
		var level := MAX_HEIGHT
		for j in course.size():
			var p: Vector2i = course[j]
			var step: Vector2i = p - course[j - 1] if j else Vector2i.ZERO
			for sub in range(detail - 1 if j else 0, -1, -1):
				var sample := p * detail - step * sub
				var i := sample.y * dims.x + sample.x
				if previous >= 0:
					downstream[previous] = i
				previous = i
				var distance := j - float(sub) / detail
				if j == 0:
					level = clampf(original[i] * 0.74, 0.04, 2.45)
				elif distance > 1.0:
					level = minf(level * (1.0 - 0.105 / detail), maxf(0.055, original[i] * 0.72))
				if j == course.size() - 1 and sub == 0 and not downstream.has(i):
					level = minf(0.035, level)
				var cut := 0.98 if j == 0 else 0.41
				for dz in range(-detail, detail + 1):
					for dx in range(-detail, detail + 1):
						var k := i + dz * dims.x + dx
						var d := Vector2(dx, dz).length() / detail
						var bank := maxf(0, d - cut) * 1.28
						surface[k] = minf(surface[k], level + bank)
	# Relax both constraints together. A lower tributary may feed an
	# earlier channel, and lowering a bank can expose a steep back slope.
	var pending: Array[int] = []
	for i in surface.size():
		pending.append(i)
	var cursor := 0
	while cursor < pending.size():
		var i := pending[cursor]
		cursor += 1
		var south := i + dims.x
		if south < surface.size() and surface[south] > surface[i] + MAX_SLOPE / detail + 0.000001:
			surface[south] = surface[i] + MAX_SLOPE / detail
			pending.append(south)
		if downstream.has(i):
			var next: int = downstream[i]
			if surface[next] > surface[i]:
				surface[next] = surface[i]
				pending.append(next)
