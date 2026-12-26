extends SceneTree
## The Link Gallery. Run with --path game --headless --script ../tools/passage_pack.gd after passage_bake.py.
## Adapted from our house_pack.gd to keep the gallery resource independent.

var materials := {}

func finish(kind:String) -> Material:
	if materials.has(kind):
		return materials[kind]
	if kind=="stamp":
		var m := ShaderMaterial.new()
		m.shader=Shader.new()
		m.shader.code="""
shader_type spatial;
uniform sampler2D gilding : filter_linear_mipmap_anisotropic;
void fragment(){
	float mask = texture(gilding,UV).r;
	ALBEDO = COLOR.rgb;
	ROUGHNESS = .48;
	METALLIC = .33;
	EMISSION = COLOR.rgb*.15;
	ALPHA = mask;
}
"""
		m.set_shader_parameter("gilding",load("res://collection/relief.png"))
		materials[kind]=m
		return m
	var mat := StandardMaterial3D.new()
	materials[kind] = mat
	mat.vertex_color_use_as_albedo = true
	mat.roughness = .45
	mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	var mapping := {
		"wood":["walnut",.58,.15],"floor":["walnut",.47,.14],
		"stone":["limewash",.86,.45],"hide":["hide",.49,.24],"board":["hide",.92,.135],
		"matte":["limewash",.65,.32],"rug":["carpet",.98,.68]}
	if mapping.has(kind):
		var map = mapping[kind]
		mat.albedo_texture = load("res://house/"+map[0]+".png")
		mat.roughness = map[1]
		mat.normal_enabled = true
		mat.normal_texture = load("res://house/"+("hide" if kind == "rug" else map[0])+"_n.png")
		mat.normal_scale = map[2]
	match kind:
		"board":
			mat.metallic_specular=.055
		"metal":
			mat.metallic = .68
			mat.roughness = .27
		"garden":
			mat.albedo_texture = load("res://house/glass_garden.png")
			mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			mat.albedo_color = Color(1.27,1.24,1.21)
		"enamel":
			mat.emission_enabled=true
			mat.emission=Color(.6,.33,.085)
			mat.emission_energy_multiplier=.82
		"light":
			mat.emission_enabled = true
			mat.emission = Color("ffc47b")
			mat.emission_energy_multiplier = 2.6
		"leaf":
			mat.cull_mode = BaseMaterial3D.CULL_DISABLED
			mat.roughness = .48
	return mat

func vec(a:Array) -> Vector3:
	return Vector3(a[0],a[1],a[2])

func bake():
	var f := FileAccess.open("res://../tools/passage.bin",FileAccess.READ)
	var hall := StaticBody3D.new()
	hall.name = "Gallery"
	var chunk := f.get_32()
	var groups := f.get_32()
	var meta = JSON.parse_string(f.get_buffer(chunk).get_string_from_utf8())
	for group in groups:
		var tag := f.get_32()
		var n := f.get_32()
		var faces := f.get_32()
		var key := f.get_buffer(tag).get_string_from_utf8()
		var kind := key.split("_")[-1]
		var mesh := ArrayMesh.new()
		var arrays := []
		arrays.resize(Mesh.ARRAY_MAX)
		# Native packed types without per-vertex script calls
		arrays[Mesh.ARRAY_VERTEX] = native_array(f.get_buffer(12*n),n,TYPE_PACKED_VECTOR3_ARRAY)
		arrays[Mesh.ARRAY_NORMAL] = native_array(f.get_buffer(12*n),n,TYPE_PACKED_VECTOR3_ARRAY)
		arrays[Mesh.ARRAY_TANGENT] = f.get_buffer(16*n).to_float32_array()
		arrays[Mesh.ARRAY_TEX_UV] = native_array(f.get_buffer(8*n),n,TYPE_PACKED_VECTOR2_ARRAY)
		arrays[Mesh.ARRAY_COLOR] = native_array(f.get_buffer(16*n),n,TYPE_PACKED_COLOR_ARRAY)
		arrays[Mesh.ARRAY_INDEX] = f.get_buffer(12*faces).to_int32_array()
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
		mesh.surface_set_material(0,finish(kind))
		var piece := MeshInstance3D.new()
		piece.name = key
		piece.mesh = mesh
		if kind in ["garden","light","stamp","leaf"]:
			piece.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		hall.add_child(piece)
		piece.owner = hall
	f.close()
	hall.set_meta("lights",meta.lights)
	hall.collision_layer=1
	for b in meta.colliders:
		var child := CollisionShape3D.new()
		child.shape = BoxShape3D.new()
		child.shape.size = vec(b[1])
		child.position = vec(b[0])
		child.basis = Basis(vec(b[2][0]),vec(b[2][1]),vec(b[2][2])).transposed()
		hall.add_child(child)
		child.owner = hall
	var packed := PackedScene.new()
	packed.pack(hall)
	var err = ResourceSaver.save(packed,"res://passage/cloister.res",ResourceSaver.FLAG_COMPRESS)
	print("Packed cloister, ",groups," batches, ",meta.colliders.size()," colliders, status ",err)
	hall.free()
	if err==OK:
		DirAccess.remove_absolute(ProjectSettings.globalize_path("res://../tools/passage.bin"))
	else:
		push_error("The Link Gallery resource was not written.")

func native_array(buf:PackedByteArray,n:int,tag:int):
	var bytes := PackedInt32Array([tag,n]).to_byte_array()
	bytes.append_array(buf)
	return bytes_to_var(bytes)

func _initialize():
	bake()
	quit()



