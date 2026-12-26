extends SceneTree
## Offline packaging of original paintings, architectural fittings and plants.
const OUT = "res://house/dressing"
const INPUT = "res://../tools/dressing_work/"
var finishes := {}
var atlas:Texture2D
var damask:Texture2D

func finish(kind:String):
	if finishes.has(kind): return finishes[kind]
	var mat:=StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo=true
	mat.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	mat.roughness=.71
	match kind:
		"metal":
			mat.roughness=.38
			mat.metallic=.46
		"wood","cloth":
			var surface:="walnut" if kind=="wood" else "hide"
			mat.normal_enabled=true
			mat.normal_texture=load("res://house/"+surface+"_n.png")
			mat.normal_scale=.21 if kind=="wood" else .38
			mat.albedo_texture=load("res://house/"+surface+".png")
			mat.roughness=.51 if kind=="wood" else .86
			if kind=="cloth":
				mat.cull_mode=BaseMaterial3D.CULL_DISABLED
				mat.uv1_scale=Vector3(2.1,2.15,1)
		"leaf":
			mat.cull_mode=BaseMaterial3D.CULL_DISABLED
		"glass":
			mat.cull_mode=BaseMaterial3D.CULL_DISABLED
			mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
			mat.albedo_color=Color(1.457,1.457,1.457)
		"print":
			mat.cull_mode=BaseMaterial3D.CULL_DISABLED
			mat.albedo_texture=atlas
		"woven":
			mat.cull_mode=BaseMaterial3D.CULL_DISABLED
			mat.albedo_texture=damask
			mat.roughness=.78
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
	print(key," ",count," surfaces")
	var err:=ResourceSaver.save(mesh.get_mesh(),OUT+"_"+key+".res",ResourceSaver.FLAG_COMPRESS)
	if err!=OK:
		push_error("Could not save ",key," ",err)
		quit(1)
func sheet(stem:String,target:String,update:bool)->Texture2D:
	var path:=OUT+"_"+target+".res"
	if not update and ResourceLoader.exists(path):
		return load(path)
	var im:=Image.load_from_file(ProjectSettings.globalize_path(INPUT+stem+".png"))
	im.generate_mipmaps()
	im.compress(Image.COMPRESS_S3TC)
	var tex:=ImageTexture.create_from_image(im)
	ResourceSaver.save(tex,path,ResourceSaver.FLAG_COMPRESS)
	return load(path)
func _initialize():
	var keys=OS.get_cmdline_user_args()
	atlas=sheet("atlas","prints",keys.is_empty())
	if keys.is_empty():keys=["0","1","2","3","4","5","6","7"]
	if "2" in keys or "3" in keys:
		damask=sheet("craft","woven",true)
	for k in keys:pack("kit"+k)
	quit()

