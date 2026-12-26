extends SceneTree
func _initialize():
	var content="FOLIO HOUSE    /    ENGINE NOTICES\n\nGodot "+Engine.get_version_info().string+"\nhttps://godotengine.org/license/\n\n"
	content+=Engine.get_license_text()+"\n\n"
	for entry in Engine.get_copyright_info():
		content+="\n\n"+entry.name+"\n"
		for part in entry.parts:
			for owner in part.copyright:content+="  © "+owner+"\n"
			content+="  "+part.license+"\n"
	content+="\n\nTHIRD PARTY LICENSES\n"
	var licenses=Engine.get_license_info()
	for n in licenses:content+="\n\n"+n+"\n"+licenses[n]
	FileAccess.open(OS.get_cmdline_user_args()[0],FileAccess.WRITE).store_string(content)
	quit()
