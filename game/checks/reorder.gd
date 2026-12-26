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
	await wait_sec(.83)
	await look(0,260)
	await key(KEY_E,.4)
	var it=g.held()
	await mark(Vector3(-4.96,.01,3.25))
	await face(Vector3(-6.03,.326,3.25))
	await key(KEY_H,.43)
	await shot("locked")
	g.command("buy",5)
	g.switch_to("play")
	for i in 4:
		await key(KEY_H,.46)
		logs.append("Case rule: "+str(g.stock.get("policies"))+" slot "+str(it.slot))
		await shot("policy"+str(i))
	await key(KEY_H,.41)
	var row=g.stock.rows[it.slot]
	await face(row.frame*Vector3(-.08,.136,.218))
	await key(KEY_E,.47)
	await key(KEY_H,.46)
	await shot("occupied")
	await key(KEY_L,.32)
	for k in [KEY_K,KEY_I,KEY_T]:
		var e=InputEventKey.new()
		e.keycode=k
		e.unicode=k
		e.pressed=true
		Input.parse_input_event(e)
		await wait_sec(.1)
		e=e.duplicate()
		e.pressed=false
		Input.parse_input_event(e)
	await key(KEY_ENTER,.23)
	await key(KEY_F5,.46)
	await shot("label")
	g.start_profile(0,"load")
	await wait_sec(.65)
	var a=g.stock.items[it.id]
	logs.append("Reload : "+str(g.stock.get("policies"))+" slot "+str(a.slot)+" title "+g.stock.rows[a.slot].title+" label "+g.stock.rows[a.slot].nick)
	await shot("reload")
	await key(KEY_E,.44)
	await shot("take")
	await key(KEY_H,.43)
	await shot("next")
	save_trace()
	await end_audio()
	quit()
