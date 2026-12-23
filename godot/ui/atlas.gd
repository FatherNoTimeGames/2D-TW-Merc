extends RefCounted

# Paint at map resolution once. The camera only scales a cached texture.
const Region = preload("res://world/region.gd")
const TILE := Region.TILE
const OCEAN := Color("174660")
const MEADOW := ["9bb760", "adc068", "b4c36d", "bbc774", "bdc978", "c9cc80"]
const WOOD := ["528458", "61934e", "729b56"]
const RIDGE := ["8e9d6b", "9ea571", "acac7e"]
const INK := Color("1b262b")
const TREE := [
	"...d...",
	"..dad..",
	"..abc..",
	".dabcd.",
	"..bbc..",
	".dabbc.",
	".abbccd",
	"dabbccd",
	".ddddd.",
	"...d..."]
const PEAK := [
	".......d.......",
	"......dad......",
	".....daabd.....",
	".....daabb.....",
	"....daaabbd....",
	"...daacbabbd...",
	"...daccbbccd...",
	"..deacccccccd..",
	"..eecfcccfccd..",
	".deeffcccfcccd.",
	".eeefccffccccc.",
	"deefcffffcccccd",
	"eef.ff.fcc.ccc.",
	"ef..f...c...cc."]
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

func paint(region: Region) -> Image:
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
		_stamp(at, 5, c)
		for i in 5:
			var offset := Vector2i(rng.randi_range(-4, 4), rng.randi_range(-4, 4))
			image.fill_rect(Rect2i(at + offset, Vector2i(2, 1)), c.darkened(0.10))
	var pine := {"a": Color("8cbc53"), "b": Color("4c8b43"), "c": Color("29603e"), "d": Color("21493b")}
	var rock := {"a": Color("fff4ce"), "b": Color("bfcfbd"), "c": Color("586b69"),
		"d": Color("384b4b"), "e": Color("c2b78c"), "f": Color("8b8b76")}
	for p in land:
		var at := p * TILE + Vector2i(4, 4)
		match region.ground(p):
			Region.FOREST:
				_sprite(at + Vector2i(-6, -9), TREE, pine)
				_sprite(at + Vector2i(0, -6 + rng.randi_range(-2, 1)), TREE, pine)
			Region.MOUNTAIN:
				if (p.x + p.y) % 2 == 0 or rng.randf() < 0.19:
					_sprite(at + Vector2i(-7, -10 + rng.randi_range(-2, 0)), PEAK, rock)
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
