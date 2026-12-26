extends "route.gd"
# Input and save resilience, never uses a keeper's real profile.
func click(px,py):
	var pt=g.ui.surface.position+Vector2(px,py)*g.ui.scale_factor
	var e=InputEventMouseMotion.new()
	e.position=pt
	Input.parse_input_event(e)
	await wait_sec(.08)
	for value in [true,false]:
		var ev=InputEventMouseButton.new()
		ev.button_index=MOUSE_BUTTON_LEFT
		ev.position=pt
		ev.pressed=value
		Input.parse_input_event(ev)
		await wait_sec(.11)
func state(v):
	var message=v+" "+g.screen+" "+str(g.cfg)+" hand "+str(g.stock.hand)
	logs.append(message)
	print(message)
func run():
	var args=arguments()
	out=args[0]+"/"
	tag=args[1]
	g=load("res://main.tscn").instantiate()
	g.review=true
	g.review_intro=true
	g.run_id=tag
	root.add_child(g)
	await wait_sec(.86)
	await key(KEY_ENTER,.4)
	await key(KEY_ENTER,.89)
	await key(KEY_ESCAPE,.6)
	await click(347,611)
	await wait_sec(.44)
	await shot("settings")
	for p in [Vector2(670,279),Vector2(670,338),Vector2(557,397),Vector2(603,574),Vector2(1146,397),Vector2(1210,525),Vector2(1210,586),Vector2(1210,647)]:
		await click(p.x,p.y)
	await shot("changed")
	await click(325,662)
	await wait_sec(.44)
	await click(603,364)
	await key(KEY_W,.37)
	await shot("reserved")
	await key(KEY_U,.58)
	await shot("bound")
	await key(KEY_ESCAPE,.35)
	await key(KEY_ESCAPE,.3)
	await key(KEY_ESCAPE,.4)
	await look(0,260./g.cfg.sensitivity)
	await key(KEY_U,.48)
	await key(KEY_R,.47)
	await shot("large")
	await key(KEY_ESCAPE,.37)
	await key(KEY_F5,.32)
	await key(KEY_F5,.32)
	state("before")
	var f=FileAccess.open(g.deeds.prefix+"folio0.sav",FileAccess.WRITE)
	f.store_8(0)
	f.close()
	g.start_profile(0,"load")
	await wait_sec(.82)
	state("after using previous")
	await shot("recovered")
	await key(KEY_Q,.75)
	await key(KEY_J,.54)
	await key(KEY_RIGHT,.34)
	await key(KEY_F,.12)
	for k in "Tidal Atlas":
		var x=InputEventKey.new()
		x.keycode=k.to_upper().unicode_at(0)
		x.unicode=k.unicode_at(0)
		x.pressed=true
		Input.parse_input_event(x)
		await process_frame
		x=x.duplicate()
		x.pressed=false
		Input.parse_input_event(x)
		await process_frame
	await key(KEY_ENTER,.49)
	await shot("search")
	await key(KEY_J,.54)
	await key(KEY_ESCAPE,.52)
	await click(328,691)
	await wait_sec(.74)
	await key(KEY_DOWN)
	await key(KEY_ENTER,.36)
	await key(KEY_ENTER,.52)
	await shot("confirm")
	await key(KEY_ENTER,.49)
	await shot("kept")
	save_trace()
	await end_audio()
	quit()
