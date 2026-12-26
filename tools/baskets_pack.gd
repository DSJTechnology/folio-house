extends SceneTree
## Rebuild after tools/baskets_bake.py. All conversion happens outside gameplay.
const OUT = "res://baskets/"
const INPUT = "res://../art/baskets/"

var finishes := {}

func finish(kind:String):
	if finishes.has(kind):return finishes[kind]
	var mat:=StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo=true
	mat.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	if kind=="metal":
		mat.roughness=.33
		mat.metallic=.5
	else:
		var surface:="walnut" if kind=="wood" else "hide"
		mat.normal_enabled=true
		mat.normal_texture=load("res://house/"+surface+"_n.png")
		mat.normal_scale=.21 if kind=="wood" else .38
		mat.albedo_texture=load("res://house/"+surface+".png")
		mat.roughness=.51
		match kind:
			"wood":
				mat.uv1_scale=Vector3(1.6,2.1,1)
			"linen":
				var im:=Image.load_from_file(ProjectSettings.globalize_path(INPUT+"cambric.png"))
				im.generate_mipmaps()
				mat.roughness=.86
				mat.albedo_texture=ImageTexture.create_from_image(im)
				mat.cull_mode=BaseMaterial3D.CULL_DISABLED
			"hide":
				mat.roughness=.59
				mat.uv1_scale=Vector3(2.75,2.75,1)
			"velvet":
				mat.roughness=.94
				mat.uv1_scale=Vector3(6.4,5.6,1)
				mat.rim_enabled=true
				mat.rim=.22
				mat.rim_tint=.89
	finishes[kind]=mat
	return mat

func native_array(buf:PackedByteArray,n:int,tag:int):
	var bytes:=PackedInt32Array([tag,n]).to_byte_array()
	bytes.append_array(buf)
	return bytes_to_var(bytes)

func pack(key:String):
	var f:=FileAccess.open(INPUT+key+".bin",FileAccess.READ)
	var mesh:=ImporterMesh.new()
	var count:=f.get_32()
	for i in count:
		var tag:=f.get_32()
		var n:=f.get_32()
		var faces:=f.get_32()
		var kind:=f.get_buffer(tag).get_string_from_utf8()
		var arrays:=[]
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX]=native_array(f.get_buffer(12*n),n,TYPE_PACKED_VECTOR3_ARRAY)
		arrays[Mesh.ARRAY_NORMAL]=native_array(f.get_buffer(12*n),n,TYPE_PACKED_VECTOR3_ARRAY)
		arrays[Mesh.ARRAY_TEX_UV]=native_array(f.get_buffer(8*n),n,TYPE_PACKED_VECTOR2_ARRAY)
		arrays[Mesh.ARRAY_COLOR]=native_array(f.get_buffer(16*n),n,TYPE_PACKED_COLOR_ARRAY)
		arrays[Mesh.ARRAY_INDEX]=f.get_buffer(12*faces).to_int32_array()
		var surface:=SurfaceTool.new()
		surface.create_from_arrays(arrays)
		surface.generate_tangents()
		mesh.add_surface(Mesh.PRIMITIVE_TRIANGLES,surface.commit_to_arrays(),[],{},finish(kind),kind)
	mesh.generate_lods(25.,45.,[])
	for i in count:
		var levels:=[]
		for j in mesh.get_surface_lod_count(i):
			levels.append([mesh.get_surface_lod_size(i,j),mesh.get_surface_lod_indices(i,j).size()/3])
		print(key," ",mesh.get_surface_name(i)," ",levels)
	var err:=ResourceSaver.save(mesh.get_mesh(),OUT+key+".res",ResourceSaver.FLAG_COMPRESS)
	if err!=OK:
		push_error("Could not save ",key," ",err)
		quit(1)
func _initialize():
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	for key in ["willow","casket","lid"]:pack(key)
	quit()
