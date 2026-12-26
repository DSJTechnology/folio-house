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
	await wait_sec(.65)
	await key(KEY_C,.41)
	for mode in ["basket","case"]:
		var p=Vector3(-1.85,.0,6.87) if mode=="basket" else Vector3(.76,.0,6.8)
		await mark(p+Vector3(0,.01,.68))
		await face(p+Vector3(0,.095 if mode=="basket" else .04,0))
		await shot(mode+"view")
		if g.target.get("tag","")!=mode:continue
		var ids=[241,242,243] if mode=="basket" else [324,325,326,327,328,329,330]
		for uid in ids:
			g.pick(g.stock.items[uid])
			await key(KEY_E,.09)
		await wait_sec(.32)
		await shot(mode+"packed")
		if mode=="case":
			await key(KEY_T,.59)
			await shot(mode+"lid")
		await key(KEY_F,.49)
		await shot(mode+"lift")
		await key(KEY_D,.34,.375)
		await key(KEY_E,.46)
		await shot(mode+"park")
		await key(KEY_F5,.25)
		g.start_profile(0,"load")
		await wait_sec(.81)
		if mode=="case":await key(KEY_T,.55)
		await shot(mode+"saved")
		await key(KEY_E,.48)
		await shot(mode+"retake")
		await key(KEY_E,.24)
		logs.append(mode+" restored "+str(g.stock.caddies.state()))
	save_trace()
	await end_audio()
	quit()
