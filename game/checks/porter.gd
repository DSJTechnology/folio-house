extends "closeup.gd"
func run():
	var args=arguments()
	out=args[0]+"/"
	tag=args[1]
	g=load("res://main.tscn").instantiate()
	g.review=true
	g.run_id=tag
	root.add_child(g)
	g.start_profile(0,"new")
	await wait_sec(.84)
	var it=g.stock.items[324]
	var rb=g.stock.bodies[324]
	rb.position=Vector3(-6.42,.08,1.95)
	it.xf=rb.transform
	g.stock.art.pose(it,it.xf)
	await wait_sec(.22)
	logs.append("Simulated inaccessible die : "+str(g.survey.survey(g.stock)))
	await key(KEY_J,.4)
	for n in 4:await key(KEY_RIGHT,.25)
	await shot("plan")
	await key(KEY_ENTER,.5)
	await shot("service")
	logs.append("Sweep : "+g.ui.note+" position "+str(rb.position)+" credited "+str(g.restored))
	await key(KEY_J,.62)
	g.start_profile(0,"load")
	await wait_sec(.94)
	var item=g.stock.items[324]
	await key(KEY_C,.44)
	await face(item.xf.origin)
	await shot("floor")
	await key(KEY_E,.44)
	await shot("found")
	logs.append("Recovered "+str(g.stock.hand)+" survey "+str(g.survey.survey(g.stock)))
	print(logs)
	save_trace()
	await end_audio()
	quit()
