extends RefCounted

# Each chart has its own pitch so the setup preview can stay at the default
# angle while the player inspects the same mesh from another angle.
const Landscape = preload("res://view/landscape.gd")
const MIN_ANGLE := 45
const MAX_ANGLE := 70
const DEFAULT := 52

var degrees: int
var basis: Basis
var rise: float
var depth: float

func _init() -> void:
	set_angle(DEFAULT)

func set_angle(value: int) -> void:
	degrees = clampi(value, MIN_ANGLE, MAX_ANGLE)
	var radians := deg_to_rad(degrees)
	basis = Basis(Vector3.RIGHT, -radians)
	rise = sin(radians)
	depth = cos(radians)

func project(map: Landscape, p: Vector2) -> Vector2:
	return Vector2(p.x, p.y * rise - map.elevation(p) * depth)

func pick(map: Landscape, projected: Vector2) -> Vector2:
	# Orthographic rays have fixed X. Relief is slope-limited so the ray
	# intersects the surface only once, even at the lowest camera setting.
	var low := projected.y / rise
	var high := low + Landscape.MAX_HEIGHT * depth / rise
	for i in 22:
		var mid := (low + high) * 0.5
		if project(map, Vector2(projected.x, mid)).y < projected.y:
			low = mid
		else:
			high = mid
	return Vector2(projected.x, (low + high) * 0.5)
