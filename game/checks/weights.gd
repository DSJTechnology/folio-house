extends "closeup.gd"
func record(which):
	var q=PhysicsShapeQueryParameters3D.new()
	q.shape=BoxShape3D.new()
	q.shape.size=Vector3(.20,.52,.20)
	q.collision_mask=2
	q.transform=Transform3D(Basis.IDENTITY,g.body.position+Vector3.UP*.60)
	var hits=g.get_world_3d().direct_space_state.intersect_shape(q,100).size()
	var msg="%s contacts=%d body=%s hand @ %s"%[which,hits,g.body.position,g.grip.global_position]
	print(msg)
	logs.append(msg)
	await shot(which)
func run():
	var args=arguments()
	out=args[0]+"/"
	tag=args[1]
	g=load("res://main.tscn").instantiate()
	g.review=true
	g.run_id=tag
	root.add_child(g)
	await wait_sec(.67)
	await look(0,260)
	await key(KEY_E,.43)
	await key(KEY_W,.38,.45)
	await record("tower")
	await key(KEY_S,.32,.42)
	await record("reverse")
	await mark(Vector3(-4.66,.01,3.25))
	await face(Vector3(-6.05,1.5,3.25))
	await key(KEY_W,.46,.8)
	await record("close")
	await key(KEY_S,.35,.33)
	await record("away")
	await key(KEY_R,.44)
	await shot("read")
	await key(KEY_R,.4)
	await face(Vector3(-6.08,.327,3.25))
	await key(KEY_E,.4)
	await record("file")
	save_trace()
	await end_audio()
	quit()
