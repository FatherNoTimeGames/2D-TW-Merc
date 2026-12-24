extends RefCounted

const Region = preload("res://world/region.gd")
const Atlas = preload("res://ui/atlas.gd")
const TILT := deg_to_rad(52.0)
const RISE := sin(TILT)
const DEPTH := cos(TILT)
const CAMERA := Basis(Vector3.RIGHT, -TILT)
const MAX_HEIGHT := 5.5

var world: Region
var dims: Vector2i
var heights := PackedFloat32Array()
var mesh: ArrayMesh
var albedo: Image

func _init(region: Region) -> void:
	world = region
	dims = world.bounds.size
	_raise_land()
	albedo = Atlas.new().paint(world, heights)
	mesh = _build_mesh()

func _raise_land() -> void:
	heights.resize(world.bounds.get_area())
	for z in dims.y:
		for x in dims.x:
			var p := Vector2i(x, z)
			var i := world.index(p)
			var h := world.height[i]
			var value := 0.24 + clampf(h * 0.52, -0.14, 0.35)
			match world.ground(p):
				Region.SEA:
					value = 0.0
				Region.MOUNTAIN:
					value += clampf((h - 0.30) * 7.2, 0.45, MAX_HEIGHT - 0.59)
				Region.RIVER:
					value *= 0.65
			heights[i] = value

	# Broaden the foothills. Limit only the camera-facing projection's
	# back slopes to less than tan(tilt) so every location stays pickable.
	for z in dims.y:
		for x in range(1, dims.x - 1):
			var i := z * dims.x + x
			if heights[i] > 0:
				heights[i] = maxf(heights[i], maxf(heights[i-1], heights[i+1]) - 1.55)
	for z in range(dims.y - 2, -1, -1):
		for x in dims.x:
			var i := z * dims.x + x
			if heights[i] > 0:
				heights[i] = maxf(heights[i], heights[i + dims.x] - 1.03)
	for i in range(dims.x, heights.size()):
		heights[i] = minf(heights[i], heights[i - dims.x] + 1.03)

# The two triangles in every square meet on the NE–SW diagonal. Use the
# same interpolation for scenery, the traveler, route and hit testing.
func elevation(p: Vector2) -> float:
	if p.x < 0 or p.y < 0 or p.x >= dims.x - 1 or p.y >= dims.y - 1:
		return 0.0
	var top := Vector2i(p.floor())
	var uv := p - Vector2(top)
	var i := world.index(top)
	var ne := heights[i + 1]
	var sw := heights[i + dims.x]
	if uv.x + uv.y <= 1.0:
		return heights[i] * (1.0 - uv.x - uv.y) + ne * uv.x + sw * uv.y
	return heights[i + dims.x + 1] * (uv.x + uv.y - 1.0) + ne * (1.0 - uv.y) + sw * (1.0 - uv.x)

func surface(p: Vector2) -> Vector3:
	return Vector3(p.x, elevation(p), p.y)

func project(p: Vector2) -> Vector2:
	return Vector2(p.x, p.y * RISE - elevation(p) * DEPTH)

func pick(projected: Vector2) -> Vector2:
	# Orthographic rays have a fixed X. Search for their intersection
	# with the piecewise-linear surface in a bounded height interval.
	var low := projected.y / RISE
	var high := low + MAX_HEIGHT * DEPTH / RISE
	for i in 22:
		var mid := (low + high) * 0.5
		if project(Vector2(projected.x, mid)).y < projected.y:
			low = mid
		else:
			high = mid
	return Vector2(projected.x, (low + high) * 0.5)

func _build_mesh() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var sun := Vector3(-0.78, 0.68, -0.38).normalized()
	var corners := [Vector2i.ZERO, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.ONE]
	var faces := [[0, 1, 2], [3, 2, 1]]
	for z in dims.y - 1:
		for x in dims.x - 1:
			var vertices := PackedVector3Array()
			for offset in corners:
				var p: Vector2i = Vector2i(x, z) + offset
				vertices.append(Vector3(p.x, heights[world.index(p)], p.y))
			for face in faces:
				var a := vertices[face[0]]
				var normal := (vertices[face[2]] - a).cross(vertices[face[1]] - a).normalized()
				var lit := smoothstep(-0.75, 0.88, normal.dot(sun))
				var tint := Color("596780").lerp(Color("fff9d9"), lit)
				if normal.y > 0.9999:
					tint = Color.WHITE
				st.set_color(tint)
				for idx in face:
					var v := vertices[idx]
					st.set_uv((Vector2(v.x, v.z) + Vector2(0.5, 0.5)) / Vector2(dims))
					st.add_vertex(v)
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.vertex_color_use_as_albedo = true
	material.vertex_color_is_srgb = true
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	material.albedo_texture = ImageTexture.create_from_image(albedo)
	st.set_material(material)
	return st.commit()
