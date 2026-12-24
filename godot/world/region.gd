extends RefCounted

const Settings = preload("res://world/settings.gd")
enum { SEA, PLAIN, FOREST, MOUNTAIN, RIVER, HILL, PASS, MARSH, SWAMP, DESERT, BADLANDS }
const TERRAIN := ["Sea", "Plains", "Forest", "Mountain", "River", "Hills", "Mountain pass",
	"Marsh", "Swamp", "Desert", "Badlands"]
const FLAGS := ["e4623f", "eca92b", "488bd3", "ae74ca", "4bb999", "db7192"]
const TILE := 8

var settings: Settings
var bounds: Rect2i
var height := PackedFloat32Array()
var terrain := PackedByteArray()
var summits: Array[Vector2i] = []
var axes := {}
var spine := PackedFloat32Array()
var roads := {}
var trails := {}
var rivers: Array[Array] = []
var paths: Array[Array] = []
var lanes: Array[Array] = []
var towns: Array[Dictionary] = []

func _init(options: Settings) -> void:
	settings = options
	bounds = Rect2i(Vector2i.ZERO, Settings.SIZES[options.size_id])
	height.resize(bounds.get_area())
	terrain.resize(bounds.get_area())
	spine.resize(bounds.get_area())

func index(p: Vector2i) -> int:
	return p.x + p.y * bounds.size.x

func ground(p: Vector2i) -> int:
	return terrain[index(p)] if bounds.has_point(p) else SEA

func describe(p: Vector2i) -> String:
	if roads.has(p):
		if ground(p) == PASS:
			return "Pass road"
		return "Bridge" if ground(p) == RIVER else "Road"
	if trails.has(p):
		return TERRAIN[ground(p)] + " trail"
	return "Ford" if ground(p) == RIVER else TERRAIN[ground(p)]

func grid() -> AStarGrid2D:
	var graph := AStarGrid2D.new()
	graph.region = bounds
	graph.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	graph.default_compute_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	graph.default_estimate_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	graph.update()
	for y in bounds.size.y:
		for x in bounds.size.x:
			var p := Vector2i(x, y)
			if ground(p) == SEA:
				graph.set_point_solid(p)
	return graph
