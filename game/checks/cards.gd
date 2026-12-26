extends "route.gd"
func press(k,down):
	var e=InputEventKey.new()
	e.pressed=down
	e.keycode=k
	e.physical_keycode=k
	Input.parse_input_event(e)
	await wait_sec(.08)
func show():
	await press(KEY_TAB,true)
	await wait_sec(.36)
func run():
	var args=arguments()
	out=args[0]+"/"
	tag=args[1]
	g=load("res://main.tscn").instantiate()
	g.review=true
	g.run_id=tag
	root.add_child(g)
	g.start_profile(0,"free")
	await wait_sec(.52)
	for id in [329,244,22,11,241,299,325,12,0]:
		g.pick(g.stock.items[id])
	await wait_sec(.6)
	await shot("grip")
	var prev=g.stock.hand.duplicate()
	await show()
	await shot("cards")
	await key(KEY_9,.26)
	await press(KEY_TAB,false)
	await shot("die")
	if g.held().id!=329:push_error("Hand position 9")
	await key(KEY_R,.36)
	await key(KEY_TAB,.38)
	await shot("read")
	if g.held().id!=0 or not g.examining:push_error("Tap in inspection")
	await key(KEY_R,.3)
	g.cfg.large_text=true
	g.apply()
	g.ui.cfg.large_text=true
	await show()
	var e=InputEventMouseButton.new()
	e.pressed=true
	e.button_index=MOUSE_BUTTON_WHEEL_DOWN
	Input.parse_input_event(e)
	await wait_sec(.36)
	await shot("choose")
	await press(KEY_TAB,false)
	await wait_sec(.45)
	if g.held().id!=12:push_error("Wheel was ignored")
	await show()
	await key(KEY_ESCAPE)
	await press(KEY_TAB,false)
	if g.held().id!=12 or g.screen!="play":push_error("Escape failed")
	await shot("cancel")
	await key(KEY_F5)
	g.start_profile(0,"load")
	await wait_sec(.56)
	await shot("resumed")
	if g.held().id!=12 or g.stock.hand.size()!=9:push_error("Hand order did not save")
	print("HAND order ",prev," restored ",g.stock.hand)
	save_trace()
	await end_audio()
	quit()
