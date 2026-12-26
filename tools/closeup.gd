extends "route.gd"
func face(pos):
	var d=(pos-g.cam.global_position).normalized()
	var y=atan2(-d.x,-d.z)
	var pitch=asin(d.y)
	var k=.00205*(.37 if g.zoom else 1)
	await look(wrapf(g.yaw-y,-PI,PI)/k,(g.pitch-pitch)/k)
func mark(p):
	g.body.position=p
	g.body.velocity=Vector3.ZERO
	await wait_sec(.13)
func run():
	var args=OS.get_cmdline_user_args()
	out=args[0]+"/"
	tag=args[1]
	g=load("res://main.tscn").instantiate()
	g.review=true
	g.run_id=tag
	root.add_child(g)
	g.start_profile(0,"new")
	await wait_sec(1.)
	var s=g.stock
	await mark(Vector3(2.44,.01,-4.72))
	var die
	for it in s.items:
		if it.kind=="die" and it.xf.origin.y>.776 and it.xf.origin.z< -5.3 and it.rank!=3:
			die=it
			break
	print("GOAL ",die.title," ",die.xf.origin)
	await face(die.xf.origin)
	await key(KEY_Z,.41)
	await shot("small")
	await key(KEY_E,.52)
	await key(KEY_Z,.3)
	await shot("carry")
	if not g.held():
		print("MISS")
		await end_audio()
		quit()
		return
	await key(KEY_R,.43)
	await shot("inspect")
	await key(KEY_R,.4)
	var row=s.rows[g.held().slot]
	await mark(row.frame*Vector3(0,-row.frame.origin.y+.015,1.21))
	await face(row.frame*Vector3(.01,.14,.21))
	await key(KEY_E,.4)
	await shot("drawer")
	await key(KEY_E,.58)
	await shot("placed")
	await key(KEY_F,.4)
	await key(KEY_F,.4)
	await shot("reopen")
	await key(KEY_E,.46)
	await key(KEY_Q,1.36)
	await shot("loose")
	print("Die position ",die.xf.origin)
	await key(KEY_C,.38)
	await face(die.xf.origin)
	await shot("crouch")
	await key(KEY_E,.53)
	await shot("again")
	g.save_now(true)
	save_trace()
	await end_audio()
	quit()

