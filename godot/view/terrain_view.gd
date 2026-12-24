extends SubViewport

const Landscape = preload("res://view/landscape.gd")
const Region = preload("res://world/region.gd")
const Pitch = preload("res://view/pitch.gd")

var camera := Camera3D.new()
var landscape: Landscape
var scenery: Node3D
var traveler: Sprite3D
var keeps: Array[Sprite3D] = []
var traveler_limit := 56.0
var icons := {}
var bases := {}
var trees := {}
var batches := {}
var last_angle := -1

func _ready() -> void:
	own_world_3d = true
	render_target_update_mode = UPDATE_DISABLED
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.keep_aspect = Camera3D.KEEP_HEIGHT
	camera.environment = Environment.new()
	camera.environment.background_mode = Environment.BG_COLOR
	add_child(camera)
	camera.current = true

func build(map: Landscape, preview: bool) -> void:
	landscape = map
	icons = map.icons
	camera.environment.background_color = map.albedo.get_pixel(0, 0)
	last_angle = -1
	bases.clear()
	keeps.clear()
	batches.clear()
	if scenery:
		scenery.free()
	scenery = Node3D.new()
	add_child(scenery)
	var ground := MeshInstance3D.new()
	ground.mesh = map.mesh
	ground.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	scenery.add_child(ground)
	_plant_trees()
	for town in map.world.towns:
		var anchor := Vector2(town.pos)
		var flag: String = Region.FLAGS[town.realm]
		for offset in [Vector2(-1.32, 0.25), Vector2(1.32, 0.38), Vector2(-1.60, -0.90), Vector2(1.58, -0.96)]:
			var site: Vector2 = anchor + offset
			if map.world.ground(Vector2i(site.round())) == Region.PLAIN and not map.world.roads.has(Vector2i(site.round())):
				_sprite("house", site, 1.18)
		keeps.append(_sprite(flag, anchor, 2.70 if town.capital else 2.12))
	if not preview:
		traveler = _sprite("traveler", Vector2.ZERO, 2.0)
		traveler.alpha_cut = SpriteBase3D.ALPHA_CUT_DISABLED
		traveler.no_depth_test = true
		traveler.render_priority = 5

func _sprite(kind: String, at: Vector2, height: float) -> Sprite3D:
	var prop := Sprite3D.new()
	prop.texture = icons[kind]
	prop.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	prop.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	prop.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	prop.pixel_size = height / prop.texture.get_height()
	if kind != "traveler":
		bases[prop] = landscape.surface(at)
	prop.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	scenery.add_child(prop)
	return prop

func tree_placements() -> Dictionary:
	var groups := {"oak": [], "fir": [], "willow": [], "reeds": []}
	var rng := RandomNumberGenerator.new()
	var w := landscape.world
	rng.seed = w.settings.world_seed + 981
	for z in landscape.dims.y:
		for x in landscape.dims.x:
			var p := Vector2i(x, z)
			var ground := w.ground(p)
			if ground not in [Region.FOREST, Region.MARSH, Region.SWAMP] or w.roads.has(p) or w.trails.has(p):
				continue
			var kind := "oak" if w.height[w.index(p)] < 0.24 and rng.randf() < 0.78 else "fir"
			var anchor := Vector2(p) + Vector2(rng.randf_range(-0.27, 0.27), rng.randf_range(-0.26, 0.26))
			var height := rng.randf_range(1.38, 1.98) if kind == "fir" else rng.randf_range(1.05, 1.46)
			if ground == Region.SWAMP and rng.randf() < 0.55:
				kind = "willow"
				height = rng.randf_range(1.20, 1.66)
			elif ground != Region.FOREST:
				if rng.randf() > 0.35:
					continue
				kind = "reeds"
				height = rng.randf_range(0.48, 0.80)
			var north := p + Vector2i.UP
			if w.trails.has(north) or w.roads.has(north) or w.ground(north) == Region.RIVER:
				anchor.y = z + 0.30
				height *= 0.65
			var base := landscape.surface(anchor)
			groups[kind].append(Vector4(base.x, base.y, base.z, height))
	return groups

func _plant_trees() -> void:
	# A batch per palette keeps thousands of cutouts cheap on tablets.
	trees = tree_placements()
	for kind in trees:
		var batch := MultiMesh.new()
		batch.transform_format = MultiMesh.TRANSFORM_3D
		var quad := QuadMesh.new()
		var texture: Texture2D = icons[kind]
		quad.size = Vector2(float(texture.get_width()) / texture.get_height(), 1.0)
		var material := StandardMaterial3D.new()
		material.albedo_texture = icons[kind]
		material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
		material.cull_mode = BaseMaterial3D.CULL_DISABLED
		quad.material = material
		batch.mesh = quad
		batch.instance_count = trees[kind].size()
		batches[kind] = batch
		var forest := MultiMeshInstance3D.new()
		forest.multimesh = batch
		forest.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		scenery.add_child(forest)

# Reorient from fixed ground anchors only when pitch changes. This keeps
# the tree batches intact and avoids repeated region generation during drag.
func _orient(pitch: Pitch) -> void:
	last_angle = pitch.degrees
	camera.basis = pitch.basis
	var up := pitch.basis.y
	var front := pitch.basis.z
	for prop in bases:
		var height: float = prop.pixel_size * prop.texture.get_height()
		prop.position = bases[prop] + up * height * 0.5 + front * 0.1
	for kind in trees:
		var batch: MultiMesh = batches[kind]
		for i in batch.instance_count:
			var tree: Vector4 = trees[kind][i]
			var origin := Vector3(tree.x, tree.y, tree.z) + up * tree.w * 0.5 + front * 0.05
			var axes := pitch.basis.scaled_local(Vector3(tree.w, tree.w, 1))
			batch.set_instance_transform(i, Transform3D(axes, origin))

func traveler_height(pixels: float) -> float:
	return clampf(pixels * 1.6, 28, traveler_limit)

func frame(bounds: Vector2, center: Vector2, pixels: float, hero: Vector2, pitch: Pitch, render_scale := 1.0) -> void:
	if pixels <= 0:
		return
	var dimensions := Vector2i((bounds * render_scale).round()).max(Vector2i(2, 2))
	if size != dimensions:
		size = dimensions
	if last_angle != pitch.degrees:
		_orient(pitch)
	camera.size = bounds.y / pixels
	camera.position = Vector3(center.x, 0, center.y / pitch.rise) + pitch.basis.z * 180.0
	if is_instance_valid(traveler):
		var height := traveler_height(pixels) / pixels
		traveler.pixel_size = height / traveler.texture.get_height()
		traveler.position = landscape.surface(hero) + pitch.basis.y * height * 0.5
	render_target_update_mode = UPDATE_ONCE
