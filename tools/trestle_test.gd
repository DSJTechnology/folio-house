extends "closeup.gd"
func aim(j):
	await face(g.stock.desk.top.to_global(Vector3((j-1)*.383,.831,0)))
	await wait_sec(.12)
func run():
	var args=OS.get_cmdline_user_args()
	out=args[0]+"/"
	tag=args[1]
	g=load("res://main.tscn").instantiate()
	g.review=true
	g.run_id=tag
	root.add_child(g)
	g.start_profile(0,"free")
	await wait_sec(.6)
	await mark(Vector3(1.70,.01,8.38))
	await face(Vector3(1.70,.815,7.25))
	await shot("before")
	await key(KEY_4,.5)
	if not g.stock.desk.top:
		await shot("blocked")
		push_error("no trestle on open floor")
		quit()
		return
	await shot("empty")
	for v in [[329,334],[241,242,244],[12,24,10,11]]:
		for id in v:g.pick(g.stock.items[id])
	await wait_sec(.35)
	for j in 3:
		await aim(j)
		await key(KEY_B,.43)
		await shot("pad"+str(j))
	await aim(1)
	await key(KEY_4,.3)
	await shot("blocked")
	if not g.stock.desk.top:push_error("folded with items")
	await key(KEY_F5)
	g.start_profile(0,"load")
	await wait_sec(.66)
	await aim(1)
	await shot("loaded")
	if not g.stock.desk.top or g.stock.desk.stacks.map(func(x):return x.size())!=[4,3,2]:push_error("failed restore")
	for j in [2,1,0]:
		await aim(j)
		for k in 4-j:
			await key(KEY_F,.13)
		await shot("take"+str(j))
	if g.stock.hand.size()!=9:push_error("not all returned")
	await aim(1)
	await key(KEY_4)
	await shot("packed")
	if g.stock.desk.top:push_error("did not fold")
	await mark(Vector3(0,.01,7.85))
	await face(Vector3(.76,.56,6.8))
	await key(KEY_4)
	if g.stock.desk.top:push_error("deployed over case")
	await shot("case")
	await mark(Vector3(4.42,.01,4.68))
	await face(Vector3(4.42,.735,3.55))
	await key(KEY_4,.3)
	if g.stock.desk.top:push_error("deployed on stair")
	await shot("stair")
	await mark(Vector3(-.8,.01,8.78))
	await face(Vector3(-.8,.815,7.65))
	await key(KEY_4,.3)
	if g.stock.desk.top:push_error("blocked return")
	await shot("arrival")
	save_trace()
	await end_audio()
	quit()
