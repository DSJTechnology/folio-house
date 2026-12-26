extends "closeup.gd"
var failed=0
func verify(ok,label):
	logs.append(("PASS " if ok else "FAIL ")+label)
	if not ok:
		failed+=1
		push_error(label)
func run():
	var args=OS.get_cmdline_user_args()
	out=args[0]+"/"
	tag=args[1]
	g=load("res://main.tscn").instantiate()
	g.run_id=tag
	g.review=true
	root.add_child(g)
	g.start_profile(0,"new")
	await wait_sec(.64)
	if args.size()>2:g.sound.score.volume_db=-80
	await key(KEY_J,.62)
	await shot("journal")
	await key(KEY_5,.56)
	await shot("first")
	var box=g.ui.postbox
	verify(box.visible and box.choice==0 and box.cards.size()==3,"3 letters")
	await key(KEY_DOWN,.61)
	verify(box.choice==1,"second")
	await shot("second")
	await key(KEY_DOWN,.6)
	await shot("set")
	await key(KEY_TAB,.3)
	await key(KEY_ENTER,.43)
	await shot("record")
	verify(g.ui._page==1 and g.ui._focus==box.cards[2].ids[1],"lookup")
	await key(KEY_5,.24)
	await key(KEY_DOWN,.25)
	await key(KEY_2,.4)
	verify(box.watched==0,"watch")
	await key(KEY_J,.43)
	await shot("pinned")
	await key(KEY_F5,.25)
	g.start_profile(0,"load")
	await wait_sec(.51)
	verify(g.values.get(g.Postbox.where(0),-1)==0,"persist")
	var s=g.stock
	for id in box.cards[0].ids:
		var piece=s.items[id]
		g.pick(piece)
		if piece.damaged:
			await mark(s.fit.bench.position+Vector3(0,.02,1.15))
			await face(s.fit.bench.position+Vector3(0,.81,0))
			await key(KEY_E,1.85)
		var row=s.rows[piece.slot]
		await mark(row.frame*Vector3(.485,.02-row.frame.origin.y,1.28) +Vector3.UP*(3.2 if row.frame.origin.y>3.2 else 0.0))
		await face(row.frame*Vector3(.485,.126,.221))
		if row.kind=="die":await key(KEY_F,.5)
		await key(KEY_E,.6)
		verify(piece.place=="shelf","File "+str(id))
	await shot("answer")
	await key(KEY_5,.45)
	await shot("reply")
	verify(box.showing_reply and g.ui.info.post.replies==1,"First reply")
	await key(KEY_SPACE,.33)
	verify(not box.showing_reply,"Original")
	await key(KEY_J)
	await key(KEY_E,.4)
	verify(g.held()!=null,"Remove last entry")
	await key(KEY_F5,.26)
	g.start_profile(0,"load")
	await wait_sec(.42)
	await key(KEY_5,.42)
	verify(box.showing_reply and g.ui.info.post.replies==1 and box.cards[0].done==box.cards[0].ids.size()-1,"Reply kept")
	await shot("unfile")
	await key(KEY_J)
	await key(KEY_2,.34)
	verify(g.clip>=0 and not g.values.has(g.Postbox.where(0)),"Shelf pin replaces letter pin")
	if g.held()==null:
		quit()
		return
	await mark(g.stock.rows[g.held().slot].frame*Vector3(.485,-g.stock.rows[g.held().slot].frame.origin.y+.02,3.05))
	await face(shelf_point())
	await shot("reach")
	await mark(g.stock.rows[g.held().slot].frame*Vector3(.485,-g.stock.rows[g.held().slot].frame.origin.y+.02,1.36))
	await face(shelf_point())
	await shot("close")
	print("POST errors ",failed)
	save_trace()
	await end_audio()
	quit()
func shelf_point():
	var r=g.stock.rows[g.held().slot]
	return r.frame*Vector3(.485,.125,.224)
