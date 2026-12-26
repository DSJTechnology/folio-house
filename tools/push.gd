extends "closeup.gd"
func trail(t):
	var c=g.stock.fit.cart
	var p=PhysicsShapeQueryParameters3D.new()
	p.shape=BoxShape3D.new()
	p.shape.size=Vector3(.96,.88,.45)
	p.transform=c.transform.translated_local(Vector3(0,.49,0))
	p.collision_mask=2
	var hits=g.get_world_3d().direct_space_state.intersect_shape(p,100).size()
	logs.append("%s : %s trolley %s / %s objects through tiers, ladder z %.2f "%[t,g.moving,c.position,hits,g.stock.fit.ladder.position.z])
	print(logs.back())
	await shot(t)
func run():
	var args=OS.get_cmdline_user_args()
	out=args[0]+"/"
	tag=args[1]
	g=load("res://main.tscn").instantiate()
	g.review=true
	g.run_id=tag
	root.add_child(g)
	await wait_sec(.91)
	var c=g.stock.fit.cart
	await mark(c.transform*Vector3(-1.04,.01,0))
	await face(c.transform*Vector3(-.42,.86,0))
	await trail("handle")
	await key(KEY_F,.44)
	await trail("brake")
	await key(KEY_W,.23,1.55)
	await trail("push")
	await key(KEY_S,.21,.58)
	await key(KEY_E,.27)
	await trail("park")
	var l=g.stock.fit.ladder
	await mark(Vector3(-4.62,.015,l.position.z+.86))
	await face(l.position+Vector3(.34,1.02,0))
	await trail("rail")
	await key(KEY_F,.35)
	await trail("roll")
	await key(KEY_A,.31,1.15)
	await key(KEY_E,.3)
	await trail("release")
	await face(l.position+Vector3(.34,1.33,0))
	await key(KEY_E,.8)
	await trail("climb")
	await key(KEY_SPACE,.54)
	await trail("step")
	save_trace()
	await end_audio()
	quit()
