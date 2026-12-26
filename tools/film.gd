extends "closeup.gd"
## Render normal input replays via the Windows game and Godot MovieWriter.
## Record each take in its own run. Source projects and saves remain separate.
var start
func stamp(label):
	var sec=(Engine.get_process_frames()-start)/30.
	var message="%6.2f s (%d) %s : %s %s %s, hand %s, filed %s"%[sec,Engine.get_process_frames(),label,g.screen,g.body.position,g.target,g.stock.hand,g.stock.done]
	print(message)
	logs.append(message)
func mouse(deg,sec):
	var n=roundi(sec*30)
	for j in n:
		var proportion=smoothstep(0,1,(j+1.0)/n)-smoothstep(0,1,float(j)/n)
		var e=InputEventMouseMotion.new()
		e.relative=deg*proportion
		e.screen_relative=e.relative
		Input.parse_input_event(e)
		await process_frame
func move_to(y,p,t):
	await mouse(Vector2(wrapf(g.yaw-y,-PI,PI),g.pitch-p)/.00205,t)
func pan(p,t):
	var d=(p-g.cam.global_position).normalized()
	await move_to(atan2(-d.x,-d.z),asin(d.y),t)
func west(k,axis,goal):
	var e=InputEventKey.new()
	e.keycode=k
	e.physical_keycode=k
	e.pressed=true
	Input.parse_input_event(e)
	for f in 75:
		await process_frame
		if g.body.position[axis]<goal+.158:break
	e=e.duplicate()
	e.pressed=false
	Input.parse_input_event(e)
	await wait_sec(.255)
	stamp("walk")
func run():
	var args=OS.get_cmdline_user_args()
	out=args[0]+"/"
	tag=args[1]
	test=args[2] if args.size()>2 else "main"
	g=load("res://main.tscn").instantiate()
	g.review=true
	g.review_intro=test=="main"
	g.run_id=tag
	start=Engine.get_process_frames()
	root.add_child(g)
	if args.size()>3 and args[3]=="trailer":
		g.sound.score.volume_db=-80.
	match test:
		"main":await main_take()
		"small":await small_take()
		"craft":await craft_take()
		"visit":await visit()
		"detail":await detail()
		"paper":await paper_take()
		"tumble":await tumble()
		"last":await last_take()
		"weight":await load_take()
		"gallery":await passage_take()
		"still":await still_life()
		"roll":await rolling()
		"trestle":await staging_take()
		"pins":await needles_take()
		_:push_error("Unknown take")
	save_trace()
	await end_audio()
	quit()
func staging_take():
	g.start_profile(0,"free")
	await wait_sec(.65)
	await mark(Vector3(1.70,.01,8.38))
	await face(Vector3(1.70,.815,7.25))
	await key(KEY_4,.59)
	var top=g.stock.desk.top
	for v in [[329,334],[241,242,244],[12,24,10,11]]:
		for id in v:g.pick(g.stock.items[id])
	await wait_sec(1.38)
	stamp("begin sort")
	for j in 3:
		await pan(top.to_global(Vector3((j-1)*.383,.83,0)),.64)
		await wait_sec(.26)
		await key(KEY_B,.7)
	await pan(top.to_global(Vector3(0,.87,0)),.63)
	await wait_sec(.94)
	stamp("sorted")
	await shot("ready")
	await key(KEY_Z,.7)
	await pan(top.to_global(Vector3(-.25,.902,.04)),.96)
	await wait_sec(.65)
func needles_take():
	g.start_profile(0,"new")
	g.unlocked=2
	g.command("travel",2)
	await wait_sec(.81)
	var pins=g.needles
	await mark(Vector3(-.146,.01,7.628))
	await face(pins.tools[8].global_position)
	await key(KEY_E,.69)
	await mark(Vector3(1.181,.01,-2.451))
	await face(Vector3(2.4,.983,-5.6))
	await key(KEY_R,.56)
	stamp("needle detail")
	await mouse(Vector2(-104,31),.93)
	await wait_sec(.69)
	await key(KEY_R,.48)
	await mark(Vector3(2.4,.01,-4.507))
	await face(pins.roll.to_global(Vector3(1.5*.086,.087,.021)))
	await key(KEY_E,.68)
	await mark(Vector3(2.358,.01,-4.55))
	await face(pins.tools[9].global_position)
	await key(KEY_E,.56)
	await pan(pins.roll.to_global(Vector3(.08,.133,.03)),.83)
	await key(KEY_Z,.54)
	stamp("needle close")
	await pan(pins.roll.to_global(Vector3(1.5*.086,.087,.021)),.93)
	await wait_sec(.3)
	await key(KEY_E,.75)
	stamp("pair")
	await pan(pins.roll.to_global(Vector3(0,.201,.018)),.95)
	await wait_sec(1.15)
	await shot("pair")
func main_take():
	await wait_sec(2.14)
	stamp("begin")
	await key(KEY_ENTER,.57)
	await key(KEY_ENTER,1.56)
	stamp("house")
	await move_to(0,-.598,.94)
	await wait_sec(.54)
	stamp("pick")
	await key(KEY_E,.51)
	await move_to(0,-.075,.9)
	await wait_sec(.78)
	stamp("read")
	await key(KEY_R,.66)
	await mouse(Vector2(79,-11),.74)
	await mouse(Vector2(-102,21),.83)
	await wait_sec(.42)
	stamp("close")
	await key(KEY_R,.48)
	await move_to(PI*.5,-.15,1.48)
	await west(KEY_W,0,-3.05)
	await west(KEY_D,2,6.2)
	await west(KEY_W,0,-4.77)
	await west(KEY_D,2,3.25)
	await pan(Vector3(-6.025,1.473,3.25),.28)
	await wait_sec(.35)
	stamp("try")
	await key(KEY_E,1.18)
	await pan(Vector3(-6.025,.327,3.25),.91)
	await wait_sec(.41)
	stamp("place")
	await key(KEY_E,1.28)
	stamp("remove")
	await key(KEY_E,.84)
	stamp("refile")
	await key(KEY_E,1.04)
	stamp("journal")
	await key(KEY_J,1.14)
	await key(KEY_RIGHT,1.08)
	await key(KEY_RIGHT,.8)
	await key(KEY_RIGHT,1.12)
	await key(KEY_J,.48)
	await move_to(.15,.028,1.49)
	await wait_sec(.88)
	stamp("out")
func small_take():
	await wait_sec(.78)
	var s=g.stock
	var die
	for it in s.items:
		if it.kind=="die" and it.xf.origin.y>.776 and it.xf.origin.z< -5.3 and it.rank==5:
			die=it
			break
	if not die:
		for it in s.items:
			if it.kind=="die" and it.xf.origin.y>.776 and it.xf.origin.z< -5.3:
				die=it
				break
	await mark(Vector3(2.4,.01,-4.72))
	await face(die.xf.origin)
	await wait_sec(.4)
	stamp("die")
	await key(KEY_Z,.83)
	await key(KEY_E,.33)
	await key(KEY_Z,.56)
	await key(KEY_R,.59)
	await mouse(Vector2(164,-96),1.57)
	await key(KEY_R,.46)
	if not g.held():return
	var row=s.rows[g.held().slot]
	s.fit.ladder.position.z=-5.9
	await mark(row.frame*Vector3(0,-row.frame.origin.y+.01,1.19))
	await face(row.frame*Vector3(.01,.14,.21))
	await wait_sec(.54)
	stamp("open")
	await key(KEY_E,.66)
	await pan(row.frame*Vector3((g.held().rank-3)*.149,.151,.319),.58)
	stamp("seat")
	await key(KEY_E,.89)
	await key(KEY_F,.76)
	stamp("close")
func craft_take():
	await wait_sec(.64)
	var s=g.stock
	for kind in ["book","yarn"]:
		var found
		for it in s.items:
			if it.kind==kind and it.damaged:
				found=it
				break
		g.pick(found)
		var x=.37 if kind=="book" else -.39
		await mark(s.fit.bench.transform*Vector3(x,.005,1.1))
		await face(s.fit.bench.transform*Vector3(x,.96,.012))
		await wait_sec(.74)
		stamp("inspect "+kind)
		await key(KEY_R,.68)
		await mouse(Vector2(38,-21),.7)
		await key(KEY_R,.57)
		stamp("press "+kind)
		await key(KEY_E,2.19)
		stamp("treated "+kind)
		await key(KEY_Q,.79)
func load_final(near_end):
	var other=g.Deeds.new()
	other.prefix="user://tests/mechanics/"
	var snap=other.read("penultimate.sav" if near_end else "folio0.sav")
	if snap.is_empty():return false
	g.deeds.write("folio0.sav",snap)
	g.start_profile(0,"load")
	await wait_sec(.42)
	return true
func last_take():
	if not await load_final(true):return
	var it=g.held()
	if not it:return
	var row=g.stock.rows[it.slot]
	print("FINAL PIECE ",it.title," ",it.kind," ",row.code)
	await mark(row.frame*Vector3(0,(3.21 if row.frame.origin.y>3.1 else .01)-row.frame.origin.y,1.24))
	await face(row.frame*Vector3(.02,.154,.218))
	await wait_sec(.72)
	stamp("keystone")
	await shot("last")
	await key(KEY_E,1.69)
	stamp("ending")
	await shot("ending")
	await wait_sec(1.64)
	await key(KEY_ENTER,.63)
	await shot("revisit")
	stamp("stay")
	await key(KEY_J,.62)
	await key(KEY_RIGHT,.41)
	await key(KEY_RIGHT,.41)
	await key(KEY_RIGHT,.41)
	await key(KEY_RIGHT,.41)
	await shot("totals")
	await key(KEY_RIGHT,.58)
	await shot("spread")
	await key(KEY_J,.48)
func visit():
	if not await load_final(false):return
	for r in [0,1,2,3,4,5,6,7]:
		g.command("travel",r)
		await mark(Vector3(-.8,.01,7.7))
		await move_to(.1,-.175,.15)
		if g.show_hud:await key(KEY_P,.12)
		await wait_sec(.27)
		stamp("visit "+str(r))
		await move_to(-.11,.113,2.72)
		await wait_sec(.46)
func load_take():
	g.start_profile(0,"free")
	await wait_sec(2.4)
	await move_to(0,-.617,.57)
	stamp("gather")
	await key(KEY_G,1.15)
	await shot("tray")
	await key(KEY_TAB,.71)
	await shot("second")
	await key(KEY_R,.74)
	await shot("book")
	await key(KEY_R,.66)
	await key(KEY_Q,1.1)
	await shot("release")
	stamp("after")
func passage_take():
	if not await load_final(false):return
	g.command("travel",0)
	await mark(Vector3(-.55,.01,7.85))
	await face(g.house.door)
	await wait_sec(.43)
	stamp("door")
	await key(KEY_E,.75)
	await shot("doors")
	await key(KEY_W,.31,1.5)
	stamp("link")
	await move_to(-1.49,.055,1.04)
	await key(KEY_W,.46,.64)
	stamp("observatory")
	await key(KEY_E,1.02)
	stamp("alternate")
	await move_to(.16,-.118,.46)
	await wait_sec(.42)
func still_life():
	g.start_profile(0,"new")
	await wait_sec(.75)
	await key(KEY_C,.35)
	var s=g.stock
	for k in ["basket","case"]:
		var h=s.caddies.shells[k]
		var p=h.position+Vector3(0,.01,.73 if k=="basket" else .52)
		await mark(p)
		var ids=[241,242,243] if k=="basket" else [324,325,326,327,328,329,330]
		await face(h.position+Vector3(0,.104 if k=="basket" else .033,0))
		for id in ids:
			g.pick(s.items[id])
			await wait_sec(.31)
			await key(KEY_E,.22)
		stamp(k+" packed")
		if k=="case":
			await key(KEY_T,.77)
			await key(KEY_T,.86)
		await key(KEY_F,.55)
		await key(KEY_D,.34,.375)
		await key(KEY_E,.52)
		stamp(k+" returned")
func rolling():
	g.start_profile(0,"new")
	await wait_sec(.79)
	var cart=g.stock.fit.cart
	await mark(cart.transform*Vector3(-1.04,.01,0))
	await face(cart.transform*Vector3(-.42,.86,0))
	await key(KEY_F,.38)
	stamp("start to roll")
	await key(KEY_W,.42,1.18)
	stamp("blocked")
	await key(KEY_S,.25,.84)
	await key(KEY_E,.54)
	stamp("stop")
	await mark(Vector3(-4.55,.01,-4.55))
	await face(g.stock.fit.ladder.position+Vector3(.4,1.56,0))
	await key(KEY_F,.23)
	await key(KEY_A,.29,1.53)
	await key(KEY_E,.42)
	stamp("rail")
	await key(KEY_E,.8)
	await move_to(PI*.5,-.25,.55)
	await key(KEY_SPACE,.78)
	stamp("down")
func detail():
	if not await load_final(false):return
	for r in [2,3,7]:
		g.command("travel",r)
		await wait_sec(.2)
		var row=g.stock.rows[[20,20,14][[2,3,7].find(r)]]
		var pos=row.frame*Vector3(.44,.01-row.frame.origin.y,1.605 if r==2 else 1.15)
		await mark(pos)
		await face(row.frame*Vector3(-.49,.075,.186))
		if g.show_hud:await key(KEY_P,.12)
		await wait_sec(.26)
		stamp("detail "+str(r))
		await shot("detail"+str(r))
		await pan(row.frame*Vector3(.22,.14,.17),2.06)
		if r==3:
			if not row.open:await key(KEY_F,.5)
			await face(row.frame*Vector3(.12,.155,.35))
			await key(KEY_Z,.38)
		elif r==2:await key(KEY_Z,.42)
		await shot("close"+str(r))
		await pan(row.frame*Vector3(-.13,.155,.27 if r==3 else .182),1.43)
		await wait_sec(.4)
		if g.zoom:await key(KEY_Z,.33)

func tumble():
	g.start_profile(0,"new")
	await wait_sec(.7)
	await key(KEY_C,.31)
	await move_to(.015,-.311,.53)
	await wait_sec(.24)
	stamp("shift")
	await shot("pre")
	await key(KEY_V,.13)
	await key(KEY_E,.09)
	await key(KEY_V,.08)
	await key(KEY_E,.14)
	await shot("during")
	await wait_sec(1.11)
	await shot("post")
	stamp("balance")
	await wait_sec(1.46)

func paper_take():
	g.start_profile(0,"new")
	await wait_sec(.63)
	await key(KEY_J,.49)
	await shot("projects")
	await key(KEY_LEFT,.48)
	await shot("leaves")
	await key(KEY_J,.3)
	await move_to(0,-.598,.34)
	await key(KEY_E,.45)
	await key(KEY_R,.45)
	stamp("inspect atlas")
	await key(KEY_R,.28)
	await key(KEY_F5,.4)
	await key(KEY_J,.49)
	await key(KEY_LEFT,.48)
	await shot("paper")
	await key(KEY_J,.33)
	g.start_profile(0,"load")
	await wait_sec(.5)
	await key(KEY_J,.45)
	await key(KEY_LEFT,.46)
	await shot("remember")
	await key(KEY_J,.33)
	if not await load_final(false):return
	g.cfg.large_text=true
	g.apply()
	await key(KEY_J,.46)
	await key(KEY_LEFT,.45)
	for j in 8:
		await shot("slip"+str(g.ui._room))
		if j<7:await key(KEY_DOWN,.35)
	await key(KEY_J,.25)
