extends "closeup.gd"
func run():
	var args=arguments()
	out=args[0]+"/"
	tag=args[1]
	g=load("res://main.tscn").instantiate()
	g.review=true
	g.run_id=tag
	root.add_child(g)
	await wait_sec(.67)
	var s=g.stock
	var bench=s.fit.bench
	for kind in ["book","yarn"]:
		var part
		for item in s.items:
			if item.kind==kind and item.damaged:
				part=item
				break
		g.pick(part)
		var x=.40 if kind=="book" else -.405
		await mark(bench.transform*Vector3(x,.001,1.18))
		await face(bench.transform*Vector3(x,.84,.028))
		await key(KEY_R,.52)
		await key(KEY_F,.48)
		await shot(kind+"blocked")
		await key(KEY_R,.46)
		await shot(kind+"aim")
		await key(KEY_E,.44)
		await shot(kind+"work")
		await key(KEY_Q,.16)
		logs.append("Q during clamp, held "+str(s.hand)+" timer "+str(g.work_timer))
		await wait_sec(1.12)
		logs.append(str(part.title)+" damaged "+str(part.damaged)+" xp "+str(g.xp))
		await shot(kind+"done")
		await key(KEY_Q,.52)
	await key(KEY_J,.54)
	await shot("log")
	save_trace()
	await end_audio()
	quit()
