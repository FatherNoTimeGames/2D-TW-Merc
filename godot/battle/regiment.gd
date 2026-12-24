extends RefCounted

const Formation = preload("res://battle/formation.gd")
const Rules = preload("res://battle/rules.gd")
const EDGE := Vector2.ONE * 10
var rules: Rules
var shape: Formation
var goal: Formation
var bodies := PackedVector2Array()
var impulses := PackedVector2Array()
var attack := false
var engaged := false
var driving := false
var blocked := false
var settled := 0.0
var speed := 0.0
var motion := Vector2.ZERO
var recoil := Vector2.ZERO
var error := 0.0
var travel := Vector2.ZERO

func _init(start: Formation, settings: Rules):
	rules = settings
	goal = start
	shape = Formation.new(start.mounted, start.center, start.facing, start.files, start.spread)
	for offset in shape.slots:
		bodies.append(start.center + offset)
		impulses.append(Vector2.ZERO)

func braced() -> bool:
	return not shape.mounted and settled >= rules.brace_delay

func state() -> String:
	if driving:
		return "Breaking through"
	if engaged:
		return "Engaged"
	if attack:
		return "Attacking"
	if speed > 0.1 or shape.center.distance_to(goal.center) > 1.0:
		return "Moving"
	if error > 2.0 or absf(shape.facing.angle_to(goal.facing)) > 0.01:
		return "Reforming"
	if shape.mounted:
		return "Ready"
	return "Braced" if braced() else "Settling"

func order(destination: Formation, target_enemy: bool, enemy_at: Vector2) -> void:
	attack = target_enemy
	goal = destination
	settled = 0.0
	# A fresh order away from contact can extract an engaged regiment.
	if engaged:
		var offset := goal.center - shape.center
		var away := offset.length() > 1 and offset.dot(enemy_at - shape.center) <= 0
		if not target_enemy and away:
			driving = false
			blocked = false
			speed = 0.0
		elif not driving or goal.center.is_equal_approx(shape.center):
			driving = false
			blocked = true
			speed = 0.0
		return
	if shape.files != goal.files or not is_equal_approx(shape.spread, goal.spread):
		resize()

func resize() -> void:
	# A new frontage can extend past an edge until the unit turns. Keep
	# the actual formation at its current center while the slots change.
	var origin := shape.center
	shape = Formation.new(shape.mounted, origin, shape.facing, goal.files, goal.spread)
	shape.center = origin
	speed = 0.0

func release() -> void:
	engaged = false
	driving = false
	blocked = false
	if goal.files != shape.files or not is_equal_approx(goal.spread, shape.spread):
		resize()

func march(dt: float, enemy_at: Vector2) -> void:
	var old := shape.center
	if driving:
		# A penetrating line keeps its heading until both bodies have cleared.
		shape.center += motion * dt
	elif not blocked:
		_steer(dt, enemy_at)
	var shift := recoil * dt
	recoil = recoil.move_toward(Vector2.ZERO, 240.0 * dt)
	var target := shape.clamp_center(shape.center + shift)
	var limit := rules.gallop_speed if shape.mounted else rules.march_speed
	shape.center = old.move_toward(target, maxf(speed, limit) * dt + shift.length())
	travel = shape.center - old
	if not driving:
		motion = ((travel - shift) / dt).limit_length(speed)
	_move_models(dt)

func _steer(dt: float, enemy_at: Vector2) -> void:
	var dest := enemy_at if attack else goal.center
	var delta := dest - shape.center
	var distance := delta.length()
	var arriving := not attack and distance < 0.8
	var desired := goal.facing if arriving else delta.normalized()
	var turn := deg_to_rad(rules.turn_degrees) * dt
	var angle := shape.facing.angle_to(desired)
	var mounted := shape.mounted
	# Foot regiments can translate while holding the facing set by a drag.
	if not mounted and not attack:
		angle = shape.facing.angle_to(goal.facing)
	shape.turn(clampf(angle, -turn, turn))
	if arriving:
		speed = 0
		shape.center = dest
		return
	var top := rules.gallop_speed if mounted else rules.march_speed
	var direction := delta.normalized()
	if mounted:
		# Slow for a wheel. Near a stationary destination turn in place to avoid orbiting it.
		var alignment := shape.facing.dot(direction)
		top *= clampf((alignment + 0.3) / 1.3, 0.32, 1.0)
		if distance < 65 and alignment < 0.85:
			top = 0
		direction = shape.facing
	if not attack:
		top = minf(top, sqrt(2.0 * rules.acceleration * 2.0 * distance))
	var rate := rules.acceleration if speed < top else rules.acceleration * 2.0
	speed = move_toward(speed, top, rate * dt)
	shape.center += direction * minf(distance, speed * dt)

func _move_models(dt: float) -> void:
	error = 0.0
	var recover := not engaged or not blocked
	var step := (rules.gallop_speed if shape.mounted else rules.march_speed) * dt
	for i in bodies.size():
		var p := bodies[i] + travel + impulses[i] * dt
		impulses[i] = impulses[i].move_toward(Vector2.ZERO, 420.0 * dt)
		var slot := shape.center + shape.slots[i]
		if recover:
			p = p.move_toward(slot, step)
		bodies[i] = p.clamp(EDGE, Formation.FIELD - EDGE)
		error = maxf(error, bodies[i].distance_squared_to(slot))
	error = sqrt(error)
	if engaged or attack or speed > 0.1 or error > 2.0 or shape.facing.dot(goal.facing) < 0.999:
		settled = 0.0
	else:
		settled += dt
