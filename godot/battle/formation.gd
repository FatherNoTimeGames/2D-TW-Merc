extends RefCounted

# Coordinates are on the ground. Projection and sprite size belong to the view.
const FIELD := Vector2(1080, 800)
const MARGIN := 12.0
const MAX_SPREAD := 1.45
var mounted: bool
var count: int
var files: int
var spread: float
var facing: Vector2
var center: Vector2
var slots := PackedVector2Array()

func _init(horse: bool, point: Vector2, direction: Vector2, width: int, spacing := 1.0):
	mounted = horse
	count = 12 if horse else 48
	files = clampi(width, 1, count)
	facing = direction.normalized()
	spread = clampf(spacing, 1.0, MAX_SPREAD) if files == count else 1.0
	var side := facing.orthogonal() * -1.0
	for i in count:
		var row := floori(float(i) / files)
		var row_size := mini(files, count - row * files)
		var lateral := (i % files - (row_size - 1) * 0.5) * pitch() * spread
		var forward := ((ranks() - 1) * 0.5 - row) * interval()
		slots.append(side * lateral + facing * forward)
	center = clamp_center(point)

func pitch() -> float:
	return 23.0 if mounted else 14.0

func interval() -> float:
	return 26.0 if mounted else 16.0

func radius() -> float:
	return 10.0 if mounted else 6.4

func ranks() -> int:
	return ceili(float(count) / files)

func half_width() -> float:
	return (files - 1) * pitch() * spread * 0.5 + radius()

func half_depth() -> float:
	return (ranks() - 1) * interval() * 0.5 + radius()

func extent(axis: Vector2) -> float:
	return absf(facing.dot(axis)) * half_depth() + absf(facing.cross(axis)) * half_width()

func fits() -> bool:
	return extent(Vector2.RIGHT) <= FIELD.x * 0.5 - MARGIN and extent(Vector2.DOWN) <= FIELD.y * 0.5 - MARGIN

func clamp_center(point: Vector2) -> Vector2:
	var pad := Vector2(extent(Vector2.RIGHT), extent(Vector2.DOWN)) + Vector2.ONE * MARGIN
	return point.clamp(pad, FIELD - pad)

func contains(at: Vector2, extra := 0.0) -> bool:
	var d := at - center
	return absf(d.dot(facing)) <= half_depth() + extra and absf(d.cross(facing)) <= half_width() + extra

func overlaps(other, gap := 0.0) -> bool:
	for axis: Vector2 in [facing, facing.orthogonal(), other.facing, other.facing.orthogonal()]:
		if absf((center - other.center).dot(axis)) > extent(axis) + other.extent(axis) + gap:
			return false
	return true

func turn(angle: float) -> void:
	if is_zero_approx(angle):
		return
	facing = facing.rotated(angle).normalized()
	var rotation := Transform2D(angle, Vector2.ZERO)
	slots = rotation * slots
