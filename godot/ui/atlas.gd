extends RefCounted

# Paint the terrain texture without upright props. Scenery uses separate cutouts.
const Region = preload("res://world/region.gd")
const TILE := Region.TILE
const OCEAN := Color("174660")
const MEADOW := ["9bb760", "adc068", "b4c36d", "bbc774", "bdc978", "c9cc80"]
const WOOD := ["528458", "61934e", "729b56"]
const RIDGE := ["beb79a", "b2ac98", "b3aaa1", "9f9d89"]
const INK := Color("1b262b")
const TREE := [
	"......d......",
	".....dad.....",
	".....dab.....",
	"....daabc....",
	"....aabccd...",
	"...dabcbbcd..",
	"....dabcc....",
	"...daabcbcd..",
	"..daabbcbccd.",
	"...dadbcdd...",
	"..daaabbbcd..",
	".dababcbbbcd.",
	".dabcbdcbccd.",
	"..dcdbbcdcd..",
	".daabbbbbbcd.",
	"dabbcbcbcbbcd",
	".ddcddcdccdd.",
	".....dtd.....",
	".....ddd....."]
const OAK := [
	".....ddd......",
	"...ddaabd.....",
	"..daaaabbdd...",
	".daabbaabbbd..",
	".dabcbbbbaabd.",
	"daabbcaaabbcd.",
	"daabbbaabbbccd",
	"dabbccbbcbcccd",
	".dbbccbccbbcd.",
	".dcbdbcbbcccd.",
	"..ddccbccddd..",
	"....dddtd.....",
	".....dtd......",
	".....dtd......",
	".....ddd......"]
const HOUSE := [
	".......dd...",
	"....dd.gd...",
	"...drrddrd..",
	"..drrrraard.",
	".drrrraaaard",
	"drrrraaaaadd",
	".ddddddddgd.",
	".dwwgwggggd.",
	".dwdgwgddgd.",
	".dwwgwgddgd.",
	".dddddddddd."]
const KEEP := [
	"...........ddddd.....",
	"..........dfffffddd..",
	"..........dwffffffd..",
	"..........dfffffdd...",
	"..........dddddd.....",
	"........ddddd........",
	"........drrrd........",
	".......drrrrrd.......",
	"......drrrrrrrd......",
	"......ddddddddd......",
	"..d.d.dwwgggggd.d.d..",
	"..dddddwwgdgggddddd..",
	"..dwwgdwwgdgggdwwgd..",
	"..dwdgdwwgggggdwdgd..",
	"..dwwgdddddddddwwgd..",
	"..dwwwwwwddgggggggd..",
	"..dwdgwwddddggggdgd..",
	".ddwwgwwddddggggggdd.",
	".ddddddddddddddddddd."]
const HERO := [
	"....ddd.......",
	"...dwwwd...d..",
	"..dwwgggd..d..",
	"..ddddddd.ddd.",
	"...dgggd..dwd.",
	"..drdddrd.dwd.",
	".drrfffrrddwd.",
	".drfffgggdffd.",
	"drrfwwwggddfd.",
	"drrffwgggd.d..",
	"drggfffggd....",
	".ddddddddd....",
	"..dggd.dgd....",
	".ddddd.dddd..."]

var image: Image
var rng := RandomNumberGenerator.new()

func _stamp(p: Vector2i, r: int, color: Color) -> void:
	image.fill_rect(Rect2i(p.x - r, p.y - r / 2, 2 * r + 1, r + 1), color)
	image.fill_rect(Rect2i(p.x - r / 2, p.y - r, r + 1, 2 * r + 1), color)
	var inner := roundi(0.77 * r)
	image.fill_rect(Rect2i(p.x - inner, p.y - inner, inner * 2 + 1, inner * 2 + 1), color)

func _sprite(at: Vector2i, rows: Array, colors: Dictionary) -> void:
	for y in rows.size():
		for x in rows[y].length():
			var key: String = rows[y][x]
			if key != ".":
				image.set_pixelv(at + Vector2i(x, y), colors[key])

func icon(flag := "") -> Image:
	var rows := HERO if flag == "" else KEEP
	image = Image.create_empty(rows[0].length(), rows.size(), false, Image.FORMAT_RGBA8)
	_sprite(Vector2i.ZERO, rows, {
		"d": INK, "w": Color("fff6cd"), "g": Color("b3a580"),
		"r": Color("b7472d"), "f": Color(flag) if flag != "" else Color("ffbd3a")})
	return image

func prop(kind: String) -> Image:
	var rows := HOUSE if kind == "house" else (TREE if kind == "fir" else OAK)
	image = Image.create_empty(rows[0].length(), rows.size(), false, Image.FORMAT_RGBA8)
	var colors := {"a": Color("b1cc53"), "b": Color("71a64c"), "c": Color("417840"), "d": Color("244d37"), "t": Color("915a35")}
	if kind == "fir":
		colors = {"a": Color("92c16d"), "b": Color("539565"), "c": Color("2c6952"), "d": Color("203e3b"), "t": Color("925635")}
	if kind == "house":
		colors = {"a": Color("974936"), "r": Color("eb8048"), "w": Color("fff2c2"), "g": Color("c6a779"), "d": INK}
	_sprite(Vector2i.ZERO, rows, colors)
	return image

func _pick(palette: Array) -> Color:
	return Color(palette[rng.randi_range(0, palette.size() - 1)])

func _water(size: Vector2i) -> void:
	image.fill(OCEAN)
	for i in size.x * size.y / 52:
		var p := Vector2i(rng.randi_range(0, size.x), rng.randi_range(0, size.y))
		var c := _pick(["1b4f67", "1c5269", "15435c"])
		image.fill_rect(Rect2i(p, Vector2i(rng.randi_range(3, 22), rng.randi_range(1, 4))), c)
		if i % 9 == 0:
			image.fill_rect(Rect2i(p, Vector2i(5, 1)), Color("367589"))

func _line(path: Array, radius: int, color: Color, dotted := false) -> void:
	for j in range(1, path.size()):
		var a: Vector2i = path[j-1] * TILE + Vector2i(4, 4)
		var b: Vector2i = path[j] * TILE + Vector2i(4, 4)
		for i in TILE + 1:
			if dotted and i % 4 != 0:
				continue
			var point := a + (b - a) * i / TILE
			image.fill_rect(Rect2i(point - Vector2i.ONE * radius, Vector2i.ONE * (radius * 2 + 1)), color)

func paint(region: Region, heights: PackedFloat32Array) -> Image:
	rng.seed = region.settings.world_seed + 28451
	var size := region.bounds.size * TILE
	image = Image.create_empty(size.x, size.y, false, Image.FORMAT_RGB8)
	_water(size)
	var land: Array[Vector2i] = []
	var coast: Array[Vector2i] = []
	for y in region.bounds.size.y:
		for x in region.bounds.size.x:
			var p := Vector2i(x, y)
			if region.ground(p) == Region.SEA:
				continue
			land.append(p)
			for step in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
				if region.ground(p + step) == Region.SEA:
					coast.append(p * TILE + Vector2i(4, 4))
					break
	for layer in [[20,"1b586d"], [15,"266d7a"], [11,"389193"], [9,"8ac6b1"], [8,"666447"], [7,"e3d494"]]:
		for center in coast:
			_stamp(center, layer[0] + rng.randi_range(-1, 1), Color(layer[1]))
	for p in land:
		var at := p * TILE + Vector2i(4, 4)
		var c := _pick(MEADOW)
		if region.ground(p) == Region.FOREST:
			c = _pick(WOOD)
		elif region.ground(p) == Region.MOUNTAIN:
			c = _pick(RIDGE)
			var altitude := heights[region.index(p)]
			if altitude > 2.5:
				c = c.lerp(Color("f4fbff"), smoothstep(2.5, 3.55, altitude))
		_stamp(at, 5, c)
		for i in 5:
			var offset := Vector2i(rng.randi_range(-4, 4), rng.randi_range(-4, 4))
			image.fill_rect(Rect2i(at + offset, Vector2i(2, 1)), c.darkened(0.10))
	# Small ground shadows under foliage and the settlement buildings.
	for p in land:
		if region.ground(p) == Region.FOREST and not region.trails.has(p):
			_stamp(p * TILE + Vector2i(7, 5), 4, Color("436647"))
			_stamp(p * TILE + Vector2i(5, 4), 2, Color("334c3c"))
	for town in region.towns:
		_stamp(town.pos * TILE + Vector2i(6, 4), 11, Color("ac965a"))
		_stamp(town.pos * TILE + Vector2i(6, 4), 9, Color("e7ce8a"))
		_stamp(town.pos * TILE + Vector2i(9, 6), 6, Color("896c4a"))
	for path in region.rivers:
		_line(path, 3, Color("456c56"))
		_line(path, 2, Color("68bcba"))
		_line(path, 1, Color("227c93"))
	for path in region.lanes:
		_line(path, 1, Color("6a5436"), true)
		_line(path, 0, Color("fff3ba"), true)
	for path in region.paths:
		_line(path, 2, Color("87623b"))
	for path in region.paths:
		_line(path, 1, Color("edd19a"))
		_line(path, 0, Color("fbe6ac"))
	return image
