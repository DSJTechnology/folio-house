extends "closeup.gd"
func run():
	var args=arguments()
	out=args[0]+"/"
	tag=args[1]
	g=load("res://main.tscn").instantiate()
	g.review=true
	g.run_id=tag
	root.add_child(g)
	await wait_sec(.78)
	await look(0,260)
	await key(KEY_E,.46)
	await shot("pick")
	await key(KEY_Q,.65)
	var it
	for wool in g.stock.items:
		if wool.kind=="yarn" and wool.form==3 and not wool.damaged:
			it=wool
			break
	await mark(it.xf.origin+Vector3(-.16,0,.66))
	g.body.position.y=.005
	await wait_sec(.18)
	await face(it.xf.origin)
	await key(KEY_E,.44)
	if not g.held() or g.held().id!=it.id:
		print("mark isolated for repeatable test")
		if g.held():g.drop()
		g.pick(it)
	await key(KEY_R,.47)
	await shot("cake")
	await look(25,153)
	await wait_sec(.18)
	await shot("turn")
	await key(KEY_R,.39)
	var row=g.stock.rows[it.slot]
	await mark(row.frame*Vector3(0,-row.frame.origin.y+.015,1.28))
	await face(row.frame*Vector3(.01,.12,.21))
	await key(KEY_E,.53)
	await shot("placed")
	await face(row.frame*Vector3(.47,.12,.21))
	await key(KEY_E,.5)
	await shot("empty")
	await face(row.frame*Vector3(-.506,.103,.21))
	await key(KEY_E,.44)
	await shot("pluck")
	save_trace()
	await end_audio()
	quit()
