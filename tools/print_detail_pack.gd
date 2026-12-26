extends SceneTree
## Build the two shared book textures as binary resources with their own mip chains.
func _initialize():
	for key in ["blocks","finishes"]:
		var im=Image.load_from_file(ProjectSettings.globalize_path("res://../review/prints/"+key+".png"))
		assert(im!=null)
		im.convert(Image.FORMAT_RGB8)
		assert(im.generate_mipmaps()==OK)
		var tex=ImageTexture.create_from_image(im)
		var path="res://collection/binding_"+key+".res"
		assert(ResourceSaver.save(tex,path,ResourceSaver.FLAG_COMPRESS)==OK)
		print(key," ",im.get_size()," ",FileAccess.get_file_as_bytes(path).size())
	quit()
