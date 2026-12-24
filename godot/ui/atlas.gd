extends RefCounted

# Paint the terrain texture without upright props. Scenery uses separate cutouts.
const Region = preload("res://world/region.gd")
const TILE := Region.TILE
const Waterways = preload("res://ui/waterways.gd")
const Art = preload("res://view/map_art.gd")
const PERIOD := 64

var image: Image
var rng := RandomNumberGenerator.new()
var swatches: Image

func _ink(row: int, col: int) -> Color:
	return swatches.get_pixel(8 + col * 16, 8 + row * 16)

# Tile in world coordinates so the grain continues across adjacent cells.
func _repeat(tile: Image, size: Vector2i) -> Image:
	tile.resize(PERIOD, PERIOD, Image.INTERPOLATE_NEAREST)
	var sheet := Image.create_empty(size.x, size.y, false, Image.FORMAT_RGBA8)
	for y in range(0, size.y, PERIOD):
		for x in range(0, size.x, PERIOD):
			sheet.blit_rect(tile, Rect2i(0, 0, PERIOD, PERIOD), Vector2i(x, y))
	return sheet

func _ground(at: Vector2i, sheet: Image) -> void:
	for patch in [Rect2i(-5, -2, 11, 6), Rect2i(-2, -5, 6, 11), Rect2i(-4, -4, 9, 9)]:
		var dst: Vector2i = at + patch.position
		image.blit_rect(sheet, Rect2i(dst % PERIOD, patch.size), dst)

func _stamp(p: Vector2i, r: int, color: Color) -> void:
	image.fill_rect(Rect2i(p.x - r, p.y - r / 2, 2 * r + 1, r + 1), color)
	image.fill_rect(Rect2i(p.x - r / 2, p.y - r, r + 1, 2 * r + 1), color)
	var inner := roundi(0.77 * r)
	image.fill_rect(Rect2i(p.x - inner, p.y - inner, inner * 2 + 1, inner * 2 + 1), color)

func _line(path: Array, radius: int, color: Color) -> void:
	for j in range(1, path.size()):
		var a: Vector2i = path[j - 1] * TILE + Vector2i(4, 4)
		var b: Vector2i = path[j] * TILE + Vector2i(4, 4)
		for i in TILE + 1:
			var point := a + (b - a) * i / TILE
			image.fill_rect(Rect2i(point - Vector2i.ONE * radius, Vector2i.ONE * (radius * 2 + 1)), color)

func _mountain(p: Vector2i, elevation: Callable, tiles: Dictionary, weather: FastNoiseLite) -> void:
	# Sample the actual relief instead of whitening a whole square at once.
	var origin := p * TILE
	var climate := weather.get_noise_2dv(Vector2(origin) * 0.18)
	var geology := weather.get_noise_2dv(Vector2(origin) * 0.054)
	var stone := Color("e9eefc").lerp(Color("ffbe88"), smoothstep(-0.45, 0.38, geology))
	for y in TILE:
		for x in TILE:
			var pixel := origin + Vector2i(x, y)
			var point := (Vector2(pixel) + Vector2(0.5, 0.5)) / TILE - Vector2(0.5, 0.5)
			var h: float = elevation.call(point)
			var fleck := weather.get_noise_2dv(pixel)
			var uv := pixel % PERIOD
			var rock: Color = tiles.rock.get_pixelv(uv)
			var frost := h - 3.24 + climate * 0.8 + fleck * 0.78
			if frost > 0:
				var snow: Color = tiles.snow.get_pixelv(uv)
				rock = rock.lerp(snow, clampf(0.55 + frost, 0, 1))
			else:
				var band := fposmod(h * 1.64 + fleck * 0.18, 1.0)
				rock *= stone.lerp(Color("d3e9ff"), smoothstep(1.4, 3.6, h))
				if band < 0.16:
					rock = rock.darkened(0.10)
				if h + fleck * 0.55 < 1.02:
					rock = rock.lerp(tiles.grass.get_pixelv(uv), 0.40)
			image.set_pixelv(pixel, rock)

func _sandstone(p: Vector2i, elevation: Callable, weather: FastNoiseLite) -> void:
	for y in TILE:
		for x in TILE:
			var pixel := p * TILE + Vector2i(x, y)
			var at := (Vector2(pixel) + Vector2(0.5, 0.5)) / TILE - Vector2(0.5, 0.5)
			var height: float = elevation.call(at)
			var rock := image.get_pixelv(pixel)
			var layer := fposmod(height * 2.7 + 0.16 * weather.get_noise_2dv(pixel), 1.0)
			if layer > 0.77:
				rock = rock.lightened(0.16)
			elif layer < 0.16:
				rock = rock.darkened(0.14)
			image.set_pixelv(pixel, rock)

const COVER := ["ocean", "grass", "forest", "rock", "grass", "hill", "pass", "marsh", "marsh", "desert", "badlands"]

func _edges(region: Region, land: Array[Vector2i], weather: FastNoiseLite) -> void:
	# Distort only the boundary strip. Read from a snapshot so one side
	# cannot overwrite the other and order never changes the result.
	var old := image.duplicate() as Image
	for p in land:
		var cover: String = COVER[region.ground(p)]
		var origin := p * TILE
		for dir in [Vector2i.RIGHT, Vector2i.DOWN]:
			var other: int = region.ground(p + dir)
			if other == Region.SEA or COVER[other] == cover:
				continue
			var along := Vector2i(dir.y, dir.x)
			for j in TILE:
				var at: Vector2i = origin + along * j + dir * TILE
				var wiggle := weather.get_noise_2dv(Vector2(at) * 0.81)
				var offset := roundi(wiggle * 3.3)
				for n in range(-2, 2):
					var q: Vector2i = at + dir * n
					var a := old.get_pixelv(q + dir * offset)
					var b := old.get_pixelv(q + dir * (offset - 2 if n + offset >= 0 else offset + 2))
					var mix := clampf(0.54 - absf(n + offset + 0.5) * 0.24, 0, 0.5)
					image.set_pixelv(q, a.lerp(b, mix))

func _trail(points: PackedVector2Array, elevation: Callable) -> void:
	var spacing := 0.0
	for i in range(1, points.size()):
		var length := points[i - 1].distance_to(points[i])
		while spacing < length:
			var dot := Vector2i(points[i - 1].lerp(points[i], spacing / length).round())
			var p := Vector2(dot) / TILE - Vector2(0.5, 0.5)
			var drop: float = elevation.call(p - Vector2(0, 0.25)) - elevation.call(p + Vector2(0, 0.25))
			# Steep south-facing rock stretches the texture vertically.
			if drop > 0.14:
				image.fill_rect(Rect2i(dot - Vector2i.RIGHT, Vector2i(3, 1)), _ink(2, 0))
			else:
				image.fill_rect(Rect2i(dot - Vector2i.ONE, Vector2i(3, 3)), _ink(2, 0))
			image.set_pixelv(dot, _ink(2, 1))
			spacing += clampf(4.5 - drop * 3.0, 3.2, 5.5)
		spacing -= length

func paint(region: Region, elevation: Callable, art: Art) -> Image:
	rng.seed = region.settings.world_seed + 28451
	var size := region.bounds.size * TILE
	image = _repeat(art.pixels("ocean"), size)
	swatches = art.pixels("details")
	swatches.resize(112, 48, Image.INTERPOLATE_NEAREST)
	var ground := {}
	for key in ["grass", "forest", "rock", "snow", "badlands", "marsh", "desert"]:
		ground[key] = _repeat(art.pixels(key), Vector2i.ONE * PERIOD * 2)
	for key in ["pass", "hill"]:
		var tile := ground.grass.duplicate() as Image
		for y in PERIOD:
			for x in PERIOD:
				var grass := tile.get_pixel(x, y)
				var rock: Color = ground.rock.get_pixel(x, y)
				var tint := grass.lerp(rock, 0.43) if key == "pass" else grass * Color("cae8c2")
				tile.set_pixel(x, y, tint)
		ground[key] = _repeat(tile.get_region(Rect2i(0, 0, PERIOD, PERIOD)), Vector2i.ONE * PERIOD * 2)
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
	var radii := [20, 15, 11, 9, 8, 7]
	for i in radii.size():
		for center in coast:
			_stamp(center, radii[i] + rng.randi_range(-1, 1), _ink(0, i))
	for p in land:
		_ground(p * TILE + Vector2i(4, 4), ground[COVER[region.ground(p)]])
	var weather := FastNoiseLite.new()
	weather.seed = region.settings.world_seed + 200
	weather.frequency = 0.16
	for p in land:
		var stream := region.ground(p) == Region.RIVER
		if region.ground(p) == Region.MOUNTAIN or (stream and elevation.call(Vector2(p)) > 0.55):
			_mountain(p, elevation, ground, weather)
		elif region.ground(p) == Region.BADLANDS:
			_sandstone(p, elevation, weather)
	_edges(region, land, weather)
	# Small ground shadows under foliage and the settlement buildings.
	for p in land:
		if region.ground(p) in [Region.FOREST, Region.SWAMP] and not region.trails.has(p):
			_stamp(p * TILE + Vector2i(7, 5), 4, _ink(2, 2))
			_stamp(p * TILE + Vector2i(5, 4), 2, _ink(2, 3))
	for town in region.towns:
		_stamp(town.pos * TILE + Vector2i(6, 4), 11, _ink(2, 4))
		_stamp(town.pos * TILE + Vector2i(6, 4), 9, _ink(2, 5))
		_stamp(town.pos * TILE + Vector2i(9, 6), 6, _ink(2, 6))
	var water := Waterways.new()
	water.paint(region, image, [_ink(1, 0), _ink(1, 1), _ink(1, 2)], elevation)
	for path in region.lanes:
		_trail(water.trail_points(path), elevation)
	for path in region.paths:
		_line(path, 2, _ink(1, 3))
	for path in region.paths:
		_line(path, 1, _ink(1, 4))
		_line(path, 0, _ink(1, 5))
	return image
