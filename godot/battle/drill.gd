extends RefCounted

const Formation = preload("res://battle/formation.gd")
const Regiment = preload("res://battle/regiment.gd")
const Rules = preload("res://battle/rules.gd")
const STEP := 1.0 / 60
const RATES := [0.25, 1.0, 2.0]
var rules: Rules
var units: Array[Regiment]
var setup: Array[Formation]
var pending := {}
var deploying := true
var paused := true
var rate := 1
var ticks := 0
var remainder := 0.0
var impact := ""
var hits := 0

func _init(settings := Rules.new()):
	rules = settings
	setup = [Formation.new(false, Vector2(295, 400), Vector2.RIGHT, 12),
		Formation.new(true, Vector2(785, 400), Vector2.LEFT, 6)]
	reset()

func reset() -> void:
	units = [Regiment.new(setup[0], rules), Regiment.new(setup[1], rules)]
	deploying = true
	paused = true
	rate = 1
	ticks = 0
	hits = 0
	remainder = 0
	impact = ""
	pending.clear()

func toggle() -> void:
	deploying = false
	paused = not paused

func line(id: int, a: Vector2, b: Vector2) -> Formation:
	var shape := units[id].shape
	var span := b - a
	var width := clampi(roundi(span.length() / shape.pitch()), 1, shape.count)
	var spacing := span.length() / (shape.count * shape.pitch())
	var facing := span.orthogonal().normalized() if span.length() > 0 else shape.facing
	return Formation.new(shape.mounted, (a + b) / 2, facing, width, spacing)

func destination(id: int, at: Vector2) -> Formation:
	var shape := units[id].shape
	var direction := shape.facing
	if not deploying and at.distance_to(shape.center) > 1:
		direction = shape.center.direction_to(at)
	return Formation.new(shape.mounted, at, direction, shape.files, shape.spread)

func valid(id: int, shape: Formation) -> bool:
	return shape.fits() and (not deploying or not shape.overlaps(setup[1 - id], 2))

func place(id: int, shape: Formation, attack := false) -> bool:
	if not valid(id, shape) or (deploying and attack):
		return false
	if deploying:
		setup[id] = shape
		units[id] = Regiment.new(shape, rules)
	else:
		pending[id] = [shape, attack]
	return true

func halt(id: int) -> void:
	var shape := units[id].shape
	place(id, destination(id, shape.center))

func advance(seconds: float) -> void:
	if paused:
		return
	remainder += seconds * RATES[rate]
	while remainder + 0.00000001 >= STEP:
		remainder -= STEP
		_tick()

func _tick() -> void:
	for id in pending:
		units[id].order(pending[id][0], pending[id][1], units[1 - id].shape.center)
	pending.clear()
	ticks += 1
	var foot := units[0]
	var horse := units[1]
	var foot_at := foot.shape.center
	foot.march(STEP, horse.shape.center)
	horse.march(STEP, foot_at)
	var contact := _separate(foot, horse)
	if not foot.engaged:
		if contact and foot.shape.overlaps(horse.shape, 6):
			_impact(foot, horse)
		return
	if horse.driving and horse.motion.dot(horse.travel) < 0.01:
		# No space beyond the line at the edge of the field.
		horse.driving = false
		horse.blocked = true
		horse.speed = 0
		horse.motion = Vector2.ZERO
	if not foot.shape.overlaps(horse.shape, 9):
		foot.release()
		horse.release()

func _impact(foot: Regiment, horse: Regiment) -> void:
	hits += 1
	var approach := horse.motion - foot.motion
	var direction := approach.normalized()
	if direction == Vector2.ZERO:
		direction = horse.shape.center.direction_to(foot.shape.center)
	var closing := approach.length()
	var frontal := -foot.shape.facing.dot(direction) > 0.65
	var brace := foot.braced() and frontal
	# Effective files across the path resist a flank hit. A frontal hit meets ranks.
	var depth := lerpf(foot.shape.files, foot.shape.ranks(), absf(foot.shape.facing.dot(direction)))
	var resistance := depth * (rules.brace_strength if brace else 1.0)
	var force := rules.cavalry_mass * closing / 165.0 if horse.motion.dot(direction) > 0 else 0.0
	var ratio := force / maxf(1.0, resistance)
	var through := ratio > 1.0
	for unit in units:
		unit.settled = 0
		unit.engaged = true
		unit.blocked = true
		unit.speed = 0
	foot.recoil = direction * minf(115, ratio * 110)
	for i in foot.bodies.size():
		if horse.shape.contains(foot.bodies[i], 25):
			foot.impulses[i] = direction * minf(200, ratio * 155)
	if through:
		horse.driving = true
		horse.motion *= clampf(1.0 - 0.56 / ratio, 0.4, 0.94)
		horse.speed = horse.motion.length()
	else:
		horse.motion = Vector2.ZERO
		# Let the front ranks yield together while keeping their contact.
		horse.recoil = foot.recoil
	var result := "Breakthrough" if through else ("Held" if ratio < 0.75 else "Pushed back")
	impact = "%s  ·  %s  ·  speed %d" % [result, "braced" if brace else "open", roundi(closing)]

# Rebuild a small spatial grid each tick. Models only test neighbours within
# one cell. The grid also separates displaced soldiers within the same unit.
const CELL := 22
const STRIDE := 54
const NEIGHBOURS := [-STRIDE - 1, -STRIDE, -STRIDE + 1, -1, 0, 1, STRIDE - 1, STRIDE, STRIDE + 1]
var links := PackedInt32Array()
var buckets := {}
var points := PackedVector2Array()

func _separate(foot: Regiment, horse: Regiment) -> bool:
	buckets.clear()
	points.clear()
	points.append_array(foot.bodies)
	points.append_array(horse.bodies)
	links.resize(points.size())
	var split := foot.bodies.size()
	var contact := false
	var separated := not horse.engaged and not foot.shape.overlaps(horse.shape, 6)
	for i in points.size():
		var p := points[i]
		var key := floori(p.y / CELL) * STRIDE + floori(p.x / CELL)
		var radius := foot.shape.radius() if i < split else horse.shape.radius()
		for offset in NEIGHBOURS:
			var j: int = buckets.get(key + offset, -1)
			while j >= 0:
				var gap := radius + (foot.shape.radius() if j < split else horse.shape.radius())
				var diff := p - points[j]
				var squared := diff.length_squared()
				if squared < gap * gap:
					var distance := sqrt(squared)
					var axis := diff / distance if distance > 0.001 else Vector2.RIGHT
					var correction := axis * (gap - distance)
					var share := 0.5
					if j < split and i >= split:
						contact = true
						share = 1.0 / (1.0 + rules.cavalry_mass)
						if separated:
							# A straggler can slip clear of the departing formation.
							correction *= 0.07
						if horse.driving:
							# A broken rank can be overrun. Deflect sideways rather
							# than ploughing the same footman across the whole field.
							var side := horse.shape.facing.orthogonal()
							correction = side * signf(diff.dot(side)) * (gap - distance) * 0.42
					elif not horse.engaged:
						# Allow files to cross during a wheel or a change of frontage.
						correction *= 0.22
					p += correction * share
					points[j] = (points[j] - correction * (1 - share)).clamp(Regiment.EDGE, Formation.FIELD - Regiment.EDGE)
				j = links[j]
		points[i] = p.clamp(Regiment.EDGE, Formation.FIELD - Regiment.EDGE)
		links[i] = buckets.get(key, -1)
		buckets[key] = i
	foot.bodies = points.slice(0, split)
	horse.bodies = points.slice(split)
	return contact
