extends RefCounted

const Region = preload("res://world/region.gd")
const Atlas = preload("res://ui/atlas.gd")
const Art = preload("res://view/map_art.gd")
const Landforms = preload("res://view/landforms.gd")
const MAX_HEIGHT := Landforms.MAX_HEIGHT

var world: Region
var dims: Vector2i
var detail: int
var samples: Vector2i
var relief := PackedFloat32Array()
var icons: Dictionary
var mesh: ArrayMesh
var albedo: Image

func _init(region: Region, art: Art = Art.new(), subdivisions := 2) -> void:
	world = region
	dims = world.bounds.size
	detail = clampi(subdivisions, 1, 2)
	samples = (dims - Vector2i.ONE) * detail + Vector2i.ONE
	relief = Landforms.new().build(world, detail)
	icons = art.sprites(Region.FLAGS)
	albedo = Atlas.new().paint(world, elevation, art)
	mesh = _build_mesh()

# Geometry and sampling share the same NE–SW diagonal.
func elevation(p: Vector2) -> float:
	if p.x < 0 or p.y < 0 or p.x >= dims.x - 1 or p.y >= dims.y - 1:
		return 0.0
	var scaled := p * detail
	var top := Vector2i(scaled.floor())
	var uv := scaled - Vector2(top)
	var i := top.y * samples.x + top.x
	var ne := relief[i + 1]
	var sw := relief[i + samples.x]
	if uv.x + uv.y <= 1.0:
		return relief[i] * (1.0 - uv.x - uv.y) + ne * uv.x + sw * uv.y
	return relief[i + samples.x + 1] * (uv.x + uv.y - 1.0) + ne * (1.0 - uv.y) + sw * (1.0 - uv.x)

func surface(p: Vector2) -> Vector3:
	return Vector3(p.x, elevation(p), p.y)

func _build_mesh() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var sun := Vector3(-0.78, 0.68, -0.38).normalized()
	var corners := [Vector2i.ZERO, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.ONE]
	var faces := [[0, 1, 2], [3, 2, 1]]
	for z in samples.y - 1:
		for x in samples.x - 1:
			var vertices := PackedVector3Array()
			for offset in corners:
				var p: Vector2i = Vector2i(x, z) + offset
				vertices.append(Vector3(float(p.x) / detail, relief[p.x + p.y * samples.x], float(p.y) / detail))
			for face in faces:
				var a := vertices[face[0]]
				var normal := (vertices[face[2]] - a).cross(vertices[face[1]] - a).normalized()
				var lit := smoothstep(-0.75, 0.88, normal.dot(sun))
				var tint := Color("596780").lerp(Color("fff9d9"), lit)
				if a.y == 0 and normal.y > 0.9999:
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
