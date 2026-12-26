extends "replay.gd"
## Reopen a test volume from a previous release, set a shelf slip, and resume.
func run():
	var args=arguments()
	out=args[0]+"/"
	tag=args[1]
	var prior=args[2] if args.size()>2 else "check100"
	g=load("res://main.tscn").instantiate()
	g.review=true
	g.run_id=tag
	root.add_child(g)
	var old=g.Deeds.new()
	old.prefix="user://tests/"+prior+"/"
	var state=old.read("folio0.sav")
	if state.is_empty():push_error("No previous test volume")
	g.deeds.write("folio0.sav",state)
	g.start_profile(0,"load")
	await wait_sec(.86)
	await shot("old")
	await key(KEY_1,.57)
	await shot("list")
	await key(KEY_SPACE,.34)
	await shot("second")
	await key(KEY_2,.27)
	await key(KEY_J,.41)
	await shot("active")
	await key(KEY_E,.36)
	await shot("hand")
	await key(KEY_F5,.38)
	g.start_profile(0,"load")
	await wait_sec(.44)
	await shot("kept")
	print("PIN ",g.clip," in hand ",g.stock.hand," count ",g.stock.done)
	await key(KEY_J,.5)
	await key(KEY_RIGHT,.42)
	await shot("index")
	await click(604,212)
	await click(394,265)
	await shot("filter")
	await click(958,313)
	await shot("open")
	await key(KEY_J,.24)
	await key(KEY_E,.42)
	await shot("return")
	await key(KEY_1,.42)
	await click(424,263)
	g.ui.cfg.large_text=true
	await wait_sec(.38)
	await shot("empty")
	print("LIST reload ",g.clip," done ",g.stock.done," entries ",g.ui.shelf_list.rows.size())
	save_trace()
	await end_audio()
	quit()
