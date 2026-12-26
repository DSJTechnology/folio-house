extends SceneTree
func _initialize():
	var src=GLTFDocument.new()
	var state=GLTFState.new()
	var x=src.append_from_file(ProjectSettings.globalize_path("res://../art/journal_craft.glb"),state)
	if x!=OK:
		push_error("GLB failure "+str(x))
		quit(2)
		return
	var ry=src.generate_scene(state)
	var packed=PackedScene.new()
	var resource_names={}
	for child in ry.get_children():
		if child is MeshInstance3D:
			var mesh = child.mesh
			print(child.name," ",mesh.get_aabb())
			for i in mesh.get_surface_count():
				var mat=mesh.surface_get_material(i)
				var key=mat.resource_name
				if not resource_names.has(key):
					resource_names[key]=mat
					if key in ["Elm","Ebony","Oak","Hide","Red"]:
						var path = "hide" if key in ["Hide","Red"] else "walnut"
						mat.albedo_texture=load("res://house/"+path+".png")
						mat.normal_enabled=true
						mat.normal_texture=load("res://house/"+path+"_n.png")
						mat.normal_scale=.34
						mat.uv1_scale=Vector3(.7,.7,1)
					if key=="Glass":
						mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
						mat.albedo_color.a=.14
				else:
					mesh.surface_set_material(i,resource_names[key])
	print("finishes ",resource_names.keys())
	x=packed.pack(ry)
	if x==OK: x=ResourceSaver.save(packed,"res://journal/craft.scn",ResourceSaver.FLAG_COMPRESS)
	if x!=OK: push_error("Pack failure "+str(x))
	ry.free()
	quit(int(x))
