extends Control

const Drill = preload("res://battle/drill.gd")
const Green = preload("res://battle/green.gd")
const Figures = preload("res://battle/miniatures.gd")
const Formation = Drill.Formation
const TEAMS := [Color("7bddff"), Color("ff9472")]
const INK := Color("102531")
const GOLD := Color("ffe087")
var green := Green.new()
var drill: Drill
var selected := 1
var sprites: Array[Texture2D]
var preview: Formation
var aim := Vector2.ZERO
var cursor := false
var markers := Control.new()

func _ready() -> void:
	clip_contents = true
	size_flags_vertical = SIZE_EXPAND_FILL
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(green)
	add_child(markers)
	markers.mouse_filter = MOUSE_FILTER_IGNORE
	markers.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	markers.draw.connect(_paint)
	resized.connect(markers.queue_redraw)

func configure(battle: Drill, foot: Texture2D, horse: Texture2D) -> void:
	drill = battle
	sprites = [foot if foot else Figures.make(false), horse if horse else Figures.make(true)]

func pick(p: Vector2) -> int:
	var nearest := -1
	var best := INF
	for id in 2:
		var reg := drill.units[id]
		var distance := p.distance_squared_to(reg.shape.center)
		if reg.shape.contains(p, 12) and distance < best:
			best = distance
			nearest = id
		for body in reg.bodies:
			var d := (p - body).length_squared()
			if d < 22 * 22 and d < best:
				best = d
				nearest = id
	return nearest

func _paint() -> void:
	var sorted: Array[Vector3] = []
	for id in 2:
		var reg := drill.units[id]
		var shade: Color = TEAMS[id]
		_outline(reg.shape, shade, id == selected, false)
		for p in reg.bodies:
			sorted.append(Vector3(p.x, p.y, id))
	sorted.sort_custom(func(a: Vector3, b: Vector3): return a.y < b.y)
	for body in sorted:
		var id := int(body.z)
		_figure(id, green.screen(Vector2(body.x, body.y)))
	for id in 2:
		var reg := drill.units[id]
		var shape := reg.shape
		var pin := green.screen(shape.center - Vector2(0, shape.extent(Vector2.DOWN))) - Vector2(0, 35)
		pin.x = clampf(pin.x, 55, size.x - 55)
		pin.y = maxf(15, pin.y)
		if not reg.engaged:
			_tag(pin, "FOOT" if id == 0 else "HORSE", TEAMS[id], id == selected)
		if drill.deploying or (reg.engaged and not drill.pending.has(id)):
			continue
		var order := reg.goal
		var attack := reg.attack
		if drill.pending.has(id):
			order = drill.pending[id][0]
			attack = drill.pending[id][1]
		if attack or shape.center.distance_to(order.center) > 2 or drill.pending.has(id):
			var dest := drill.units[1 - id].shape.center if attack else order.center
			var start := green.screen(shape.center)
			var end := green.screen(dest)
			markers.draw_dashed_line(start, end, INK, 4, 8)
			markers.draw_dashed_line(start, end, TEAMS[id], 2, 8)
			if attack:
				markers.draw_arc(end, 14, 0, TAU, 24, GOLD, 2, true)
			else:
				_outline(order, TEAMS[id], false, true)
	if preview:
		var valid := drill.valid(selected, preview)
		var color := GOLD if valid else Color("ff5740")
		_outline(preview, color, true, true)
		var label := "%d × %d" % [preview.files, preview.ranks()] if valid else "Blocked"
		var anchor := green.screen(preview.center) + Vector2(0, 34)
		_tag(anchor.clamp(Vector2(52,16), size - Vector2(52,16)), label, color, true)
	if cursor:
		var p := green.screen(aim)
		for color: Color in [INK, Color.WHITE]:
			var w := 4 if color == INK else 2
			markers.draw_arc(p, 9, 0, TAU, 24, color, w, true)
			for d: Vector2 in [Vector2.UP, Vector2.RIGHT, Vector2.DOWN, Vector2.LEFT]:
				markers.draw_line(p + d * 7, p + d * 15, color, w)

func _outline(shape: Formation, color: Color, active: bool, ghost: bool) -> void:
	var f := shape.facing * (shape.half_depth() + 5)
	var side := shape.facing.orthogonal() * (shape.half_width() + 5)
	var points := PackedVector2Array()
	for offset: Vector2 in [f + side, f - side, -f - side, -f + side, f + side]:
		points.append(green.screen(shape.center + offset))
	markers.draw_colored_polygon(points.slice(0, 4), Color(color, 0.21 if active else 0.09))
	markers.draw_polyline(points, INK, 4 if active else 2, true)
	markers.draw_polyline(points, GOLD if active and not ghost else color, 2 if active else 1, true)
	if not ghost and drill.units[0].engaged:
		return
	var front := green.screen(shape.center + f)
	var d := (f * Green.PITCH).normalized()
	var right := d.orthogonal()
	markers.draw_colored_polygon([front + d * 18, front - right * 10, front + right * 10], INK)
	markers.draw_colored_polygon([front + d * 14, front - right * 7, front + right * 7], color)
	if ghost:
		for offset in shape.slots:
			markers.draw_circle(green.screen(shape.center + offset), 3.2, color)

func _tag(p: Vector2, text: String, color: Color, active: bool) -> void:
	var rect := Rect2(p - Vector2(42, 13), Vector2(84, 26))
	markers.draw_rect(rect, INK)
	markers.draw_rect(rect, GOLD if active else color, false, 2)
	markers.draw_string(get_theme_default_font(), rect.position + Vector2(0, 19),
		text, HORIZONTAL_ALIGNMENT_CENTER, 84, 15, color)

func _figure(id: int, p: Vector2) -> void:
	var tex := sprites[id]
	var reg := drill.units[id]
	var zoom := green.zoom()
	var height := (29.0 if id else 20.0) * zoom
	var width := height * tex.get_width() / tex.get_height()
	var facing := reg.shape.facing
	var stride := sin(drill.ticks * 0.32 + p.y) * minf(1.5, reg.speed * 0.014)
	markers.draw_line(p - Vector2(width * 0.34, 0), p + Vector2(width * 0.34, 1), Color("192521",0.56), 5 * zoom)
	if facing.x < 0:
		width *= -1
	markers.draw_texture_rect(tex, Rect2(p - Vector2(absf(width) / 2, height + stride), Vector2(width, height)), false)
	if id == 0 and reg.braced():
		var hand := p - Vector2(0, 7 * zoom)
		var tip := hand + (facing * Green.PITCH).normalized() * 18 * zoom
		markers.draw_line(hand, tip, INK, 2.5 * zoom)
		markers.draw_line(hand, tip, GOLD, zoom)
