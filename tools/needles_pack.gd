extends SceneTree
## Run after python tools/needles_build.py with the imported project open.
## Godot --headless --path game --script ../tools/needles_pack.gd
const OUT="res://needles/"
const INPUT="res://../tools/needles_"
var metal_swatch:Texture2D
var linen:Texture2D

func finish(kind:String):
	var m:=StandardMaterial3D.new()
	m.vertex_color_use_as_albedo=true
	m.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	match kind:
		"alloy":
			m.roughness=.28
			m.metallic=.63
		"gold":
			m.roughness=.27
			m.metallic=.56
		"print":
			m.albedo_texture=metal_swatch
			m.roughness=.72
		"enamel":
			m.metallic=.11
			m.roughness=.21
			m.clearcoat_enabled=true
			m.clearcoat=.35
		"linen":
			m.albedo_texture=linen
			m.roughness=.89
			m.uv1_scale=Vector3(2.,2.,1.)
			m.cull_mode=BaseMaterial3D.CULL_DISABLED
		"cord":
			m.roughness=.83
		_:
			var base="walnut" if kind=="timber" else "hide"
			m.albedo_texture=load("res://house/"+base+".png")
			m.uv1_scale=Vector3(3.,5.,1.) if base=="hide" else Vector3(5.,1.39,1.)
			m.roughness=.47
			m.normal_enabled=true
			m.normal_texture=load("res://house/"+base+"_n.png")
			m.normal_scale=.22 if base=="hide" else .11
			m.cull_mode=BaseMaterial3D.CULL_DISABLED
	return m

func pigment(key:String)->Texture2D:
	var path := ProjectSettings.globalize_path(INPUT+key+".png")
	var img := Image.load_from_file(path)
	img.generate_mipmaps()
	var tex := ImageTexture.create_from_image(img)
	var result := OUT+key+".res"
	if ResourceSaver.save(tex,result,ResourceSaver.FLAG_COMPRESS)!=OK:push_error("Could not save "+key)
	return load(result)

func native_array(buf:PackedByteArray,n:int,tag:int):
	var bytes:=PackedInt32Array([tag,n]).to_byte_array()
	bytes.append_array(buf)
	return bytes_to_var(bytes)

func pack(key:String):
	var path:=INPUT+key+".bin"
	var f:=FileAccess.open(path,FileAccess.READ)
	var mesh:=ArrayMesh.new()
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
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,surface.commit_to_arrays())
		mesh.surface_set_material(i,finish(kind))
		mesh.surface_set_name(i,kind)
	f.close()
	var err:=ResourceSaver.save(mesh,OUT+key+".res",ResourceSaver.FLAG_COMPRESS)
	print(key," ",mesh.get_aabb()," status=",err)
	if err==OK:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	else:
		push_error("Failed to pack "+key)
		quit(1)

func _initialize():
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	metal_swatch=pigment("print")
	linen=pigment("linen")
	for key in ["0","1","2","3","4","5","roll"]:pack(key)
	quit()

