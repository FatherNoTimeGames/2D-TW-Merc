extends SceneTree

const Art = preload("res://view/map_art.gd")
const Settings = preload("res://world/settings.gd")
const Generator = preload("res://world/generator.gd")
const Region = preload("res://world/region.gd")
const Landscape = preload("res://view/landscape.gd")
const Chart = preload("res://ui/chart.gd")

var failures := 0

func check(ok: bool, caption: String) -> void:
	if not ok:
		push_error(caption)
		failures += 1

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var defaults := Art.new()
	for key in Art.ASSETS:
		var file := "res://art/%s.png" % key
		check(FileAccess.file_exists(file), "Missing template " + file)
		var img := defaults.pixels(key)
		check(not img.is_empty() and not img.is_invisible(), "Readable " + key)
	var test := Art.new()
	var wide := Image.create_empty(30, 15, false, Image.FORMAT_RGBA8)
	wide.fill(Color("0077cc"))
	test.oak = ImageTexture.create_from_image(wide)
	test.traveler = test.oak
	test.grass = test.oak
	var flag := Image.create_empty(2, 1, false, Image.FORMAT_RGBA8)
	flag.set_pixel(0, 0, Color.MAGENTA)
	flag.set_pixel(1, 0, Color.WHITE)
	test.keep = ImageTexture.create_from_image(flag)

	var w := Generator.new().generate(Settings.new())
	var map := Landscape.new(w, test)
	for key in Region.FLAGS:
		var town: Image = map.icons[key].get_image()
		check(town.get_pixel(0, 0).to_html(false) == key and town.get_pixel(1, 0) == Color.WHITE, "Flag replacement")
	check(map.albedo.get_pixel(45 * 8 + 4, 32 * 8 + 4).to_html(false) == "0077cc", "Grass replacement")
	var chart := Chart.new()
	root.add_child(chart)
	chart.display(w, map)
	var oak := chart.scene.batches.oak as MultiMesh
	check(oak.mesh.size == Vector2(2, 1), "Tree aspect ratio")
	check(map.icons.traveler.get_size() == Vector2(30, 15), "Custom traveler size")
	check(test.oak.get_size() == Vector2(30, 15), "Tiling leaves override intact")
	print("Map art checks • %d failures" % failures)
	quit(int(failures > 0))
