extends "closeup.gd"
func run():
	var args=OS.get_cmdline_user_args()
	out=args[0]+"/"
	tag=args[1]
	g=load("res://main.tscn").instantiate()
	g.review=true
	g.run_id=tag
	root.add_child(g)
	await wait_sec(.86)
	await look(0,260)
	await key(KEY_E,.36)
	await look(0,-260)
	var light
	for child in g.scene.get_children():
		if child is DirectionalLight3D:light=child
	var n=0
	for rot in [Vector3(-35,-139,0),Vector3(-19,169,0),Vector3(-16,162,0),Vector3(-15,171,0),Vector3(-12,165,0),Vector3(-18,177,0)]:
		light.rotation_degrees=rot
		light.light_energy=5.7 if n==0 else 4.5
		await wait_sec(.38)
		await shot("sun"+str(n))
		await look(-487,106)
		await wait_sec(.28)
		await shot("west"+str(n))
		await look(487,-106)
		n+=1
	await end_audio()
	quit()
