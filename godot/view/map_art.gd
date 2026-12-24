extends Resource

# Empty Inspector slots use the matching PNG in res://art. An override
# lets an artist compare a different sheet without touching the originals.
@export_group("Scenery")
@export var traveler: Texture2D
@export var keep: Texture2D
@export var house: Texture2D
@export var fir: Texture2D
@export var oak: Texture2D
@export var willow: Texture2D
@export var reeds: Texture2D

@export_group("Surfaces")
@export var ocean: Texture2D
@export var grass: Texture2D
@export var forest: Texture2D
@export var rock: Texture2D
@export var snow: Texture2D
@export var desert: Texture2D
@export var badlands: Texture2D
@export var marsh: Texture2D
@export var details: Texture2D

const ASSETS := ["traveler", "keep", "house", "fir", "oak", "ocean", "grass", "forest", "rock", "snow",
	"details", "desert", "badlands", "marsh", "reeds", "willow"]

func pixels(key: String) -> Image:
	assert(key in ASSETS)
	var override: Texture2D = get(key)
	var path := "res://art/%s.png" % key
	var image: Image
	if override:
		image = override.get_image().duplicate()
	elif FileAccess.file_exists(path):
		# Read the source in development, including before the first import.
		image = Image.new()
		if image.load_png_from_buffer(FileAccess.get_file_as_bytes(path)) != OK:
			image = null
	elif ResourceLoader.exists(path):
		var texture := load(path) as Texture2D
		if texture:
			image = texture.get_image().duplicate()
	if not image or image.is_empty():
		push_warning("Missing or unreadable map art at " + path)
		image = Image.create_empty(8, 8, false, Image.FORMAT_RGBA8)
		image.fill(Color("e94065"))
	if image.is_compressed():
		image.decompress()
	image.convert(Image.FORMAT_RGBA8)
	return image

func sprites(colors: Array) -> Dictionary:
	var icons := {}
	for key in ["traveler", "house", "oak", "fir", "reeds", "willow"]:
		icons[key] = ImageTexture.create_from_image(pixels(key))
	var base := pixels("keep")
	var flag := PackedVector2Array()
	for y in base.get_height():
		for x in base.get_width():
			if base.get_pixel(x, y) == Color.MAGENTA:
				flag.append(Vector2(x, y))
	for color in colors:
		var town := base.duplicate() as Image
		for p in flag:
			town.set_pixelv(Vector2i(p), Color(color))
		icons[color] = ImageTexture.create_from_image(town)
	return icons
