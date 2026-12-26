extends "closeup.gd"
func run():
	var args=arguments()
	out=args[0]+"/"
	tag=args[1]
	g=load("res://main.tscn").instantiate()
	g.review=true
	g.run_id=tag
	root.add_child(g)
	g.cfg.assist=false
	await wait_sec(.84)
	var item=g.stock.items[329]
	var row=g.stock.rows[item.slot]
	g.pick(item)
	await mark(row.frame*Vector3(0,.007-row.frame.origin.y,1.24))
	await face(row.frame*Vector3(0,.158,.21))
	await key(KEY_E,.6)
	await key(KEY_C,.46)
	await face(row.frame*Vector3(-.298,.147,.319))
	await shot("wrong")
	await key(KEY_E,.43)
	await shot("block")
	await face(row.frame*Vector3(.298,.15,.319))
	await shot("right")
	await key(KEY_E,.64)
	await shot("seated")
	await face(row.frame*Vector3(-.298,.15,.319))
	await key(KEY_E,.56)
	await shot("empty")
	await face(row.frame*Vector3(.298,.15,.319))
	await key(KEY_E,.55)
	await shot("take")
	save_trace()
	await end_audio()
	quit()
