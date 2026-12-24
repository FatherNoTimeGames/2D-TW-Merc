extends Control

# A static practice field. Keep terrain detail out of the per-frame model draw.
const Formation = preload("res://battle/formation.gd")
const PITCH := Vector2(1.0, 0.64)
const AREA := Formation.FIELD * PITCH

func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	resized.connect(queue_redraw)

func zoom() -> float:
	return minf((size.x - 38) / AREA.x, (size.y - 30) / AREA.y)

func origin() -> Vector2:
	return (size - AREA * zoom()) * 0.5

func screen(p: Vector2) -> Vector2:
	return origin() + p * PITCH * zoom()

func ground(p: Vector2) -> Vector2:
	return (p - origin()) / zoom() / PITCH

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("283c32"))
	draw_set_transform(origin(), 0, Vector2.ONE * zoom())
	var rng := RandomNumberGenerator.new()
	rng.seed = 172
	var field := Rect2(Vector2.ZERO, AREA)
	draw_rect(field.grow(12), Color("485937"))
	draw_rect(field, Color("798751"))
	# A mix of long brush marks and small tufts gives the flat ground a sense of scale.
	for i in 3600:
		var p := Vector2(rng.randf_range(-9, AREA.x), rng.randf_range(-9, AREA.y))
		var shade := Color("cbb35d", 0.085) if rng.randf() > 0.43 else Color("284936", 0.12)
		draw_rect(Rect2(p, Vector2(rng.randf_range(3, 42), rng.randf_range(1, 8))), shade)
		if i % 5 == 0:
			draw_line(p, p + Vector2(-2, -3), Color("313e21", 0.34), 1.3)
			draw_line(p, p + Vector2(1, -4), Color("ebe598", 0.44), 1.3)
	var chalk := Color("fff1bd", 0.28)
	for x in range(90, 1080, 90):
		draw_dashed_line(Vector2(x, 1), Vector2(x, AREA.y - 1), chalk, 1.0, 6.0)
	for y in [AREA.y / 2, AREA.y * 0.25, AREA.y * 0.75]:
		draw_dashed_line(Vector2(0, y), Vector2(AREA.x, y), chalk, 1.0, 6.0)
	draw_rect(field, Color("e6d899", 0.74), false, 1.5)
	for x in range(0, 1081, 45):
		for y in [0, AREA.y]:
			var p := Vector2(x, y)
			draw_line(p, p + Vector2(0, 6 if y == 0 else -6), Color("f8df90"), 2)
	draw_set_transform(screen(Formation.FIELD / 2), 0, PITCH * zoom())
	for r in [52, 60]:
		draw_arc(Vector2.ZERO, r, 0, TAU, 72, chalk, 2.0, true)
	for i in 8:
		var tip := Vector2.RIGHT.rotated(i * PI / 4)
		var edge := tip.orthogonal() * 7
		draw_colored_polygon([edge, tip * (78 if i % 2 == 0 else 38), -edge], chalk)
